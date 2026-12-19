from pathlib import Path
import subprocess as sp,sys,os,time,secrets,re,datetime,json
root=Path(__file__).resolve().parents[2]
os.chdir(root)
here=Path('scripts/demo')
logs=Path('docs/demo/logs')
logs.mkdir(parents=True,exist_ok=True)
local=Path('.retail-local/demo')
local.mkdir(exist_ok=True,parents=True)
project='retailcore-demo'
container=project+'-sql-1'
base='MultiBranchRetailCore_Test'
demo='RetailCore_WebSmoke_DemoDT02'
def call(cmd,**kw):
 p=sp.run(cmd,stdout=sp.PIPE,stderr=sp.PIPE,**kw)
 if p.returncode:raise RuntimeError('Command failed: '+cmd[0]+' '+cmd[1]+' (exit '+str(p.returncode)+')')
 return p.stdout.decode('utf-8-sig')
def compose(*args):
 return call(['docker','compose','--env-file',str(local/'sql.env'),'-p',project,'-f','docker-compose.yml','-f',str(here/'override.yml'),*args])
def read(p):return Path(p).read_text(encoding='utf-8-sig')
def log(n,s):
 (logs/(n+'.txt')).write_text(s.strip()+'\n',encoding='utf8')
 print(s[:1600],flush=True)
def sql(q,db=demo):
 if db not in (base,'master',demo) and not re.fullmatch(demo+'_R[0-9]{14}',db):raise ValueError('Invalid demo catalog')
 info=json.loads(call(['docker','inspect',container]))[0]
 if info['Config']['Labels']['com.docker.compose.project']!=project or not any(x.get('Name')==project+'_core-data' and x['Destination']=='/var/opt/mssql' for x in info['Mounts']): raise RuntimeError('Wrong demo volume')
 cmd=['docker','exec','-i',container,'bash','-c','export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"; exec /opt/mssql-tools18/bin/sqlcmd -S localhost -C -U sa -I -b -W -s "|" -h -1 -w 6000 -d '+db]
 p=sp.run(cmd,input=('SET NOCOUNT ON; SET XACT_ABORT ON;\nGO\n'+q+'\nGO\n').encode(),stdout=sp.PIPE,stderr=sp.STDOUT)
 s=p.stdout.decode('utf8','replace').strip()
 if p.returncode:raise RuntimeError(s[:800] if 'MatKhauHash' not in q else 'Seed rejected. '+s.splitlines()[0][:90])
 return s
def prepare():
 if not (local/'accounts.env').exists():
  with (local/'accounts.env').open('x') as a:
   for k in 'VT01 VT02 VT03 VT04 VT05 VT03_CN02 VT04_CN02 VT05_CN02'.split():a.write('RETAIL_ACCEPTANCE_'+k+'=Dt2!'+secrets.token_hex(12)+'\n')
 if not (local/'sql.env').exists():
  with (local/'sql.env').open('x') as f:
   for key in ['ADMIN','RUNTIME']:f.write('RETAIL_SQL_'+key+'_PASSWORD=A9z!'+secrets.token_hex(20)+'\n')
   f.write('RETAIL_WEB_PORT=5116\nRETAIL_ACCOUNTS_FILE=./.retail-local/demo/accounts.env\n')
 compose('up','-d','--no-build','--wait','sql')
 if sql("select count(*) from sys.databases where name='"+demo+"'",'master')!='0':raise RuntimeError('Demo exists. Use start or restore.')
 compose('run','--rm','--no-deps','provision')
 s=sql("select name from WebComposeMigration order by name",base)
 if '020_web_ui_read_models.sql' not in s or sql('select count(*) from HOA_DON',base)!='0':raise RuntimeError('Invalid bootstrap')
 log('migrations',s)
 backup(base,'bootstrap')
 restore('bootstrap',demo)
def backup(db,key):
 path='/var/opt/mssql/data/'+key+'.bak'
 if not re.fullmatch(r'bootstrap|demo[0-9]{14}',key): raise ValueError(key)
 result=sql(f"BACKUP DATABASE [{db}] TO DISK=N'{path}' WITH COPY_ONLY,CHECKSUM,INIT; RESTORE VERIFYONLY FROM DISK=N'{path}' WITH CHECKSUM;",'master')
 log('backup-'+key,result)
def restore(key,target):
 if not re.fullmatch(r'bootstrap|demo[0-9]{14}',key) or not re.fullmatch(demo+'(_R[0-9]{14})?',target):raise ValueError('Demo only')
 source=base if key=='bootstrap' else demo
 files=sql('select name from sys.database_files order by file_id',source).splitlines()
 if len(files)!=2 or not all(re.fullmatch(r'[A-Za-z0-9_]+',f) for f in files):raise ValueError('File layout')
 p='/var/opt/mssql/data/'
 log('restore-'+target,sql(f"""IF DB_ID('{target}') IS NOT NULL THROW 55510,'Existing database protected',1;
 RESTORE DATABASE [{target}] FROM DISK=N'{p}{key}.bak' WITH CHECKSUM,RECOVERY,MOVE '{files[0]}' TO '{p}{target}.mdf',MOVE '{files[1]}' TO '{p}{target}.ldf';""",'master'))
def start(db):
 if not re.fullmatch(demo+'(_R[0-9]{14})?',db):raise ValueError('Demo only')
 os.environ['DEMO_DB']=db
 compose('up','-d','--no-build','--no-deps','--wait','web')
 (local/'active.txt').write_text(db)
def stamp():return datetime.datetime.now().strftime('%Y%m%d%H%M%S')
if __name__=='__main__':
 op=sys.argv[1]
 active=read(local/'active.txt') if (local/'active.txt').exists() else demo
 if not re.fullmatch(demo+'(_R[0-9]{14})?',active):raise ValueError('Demo only')
 if op=='init':prepare()
 elif op in ('seed','rebuild'):
  target=demo
  if op=='rebuild':
   target=demo+'_R'+stamp()
   restore('bootstrap',target)
  sys.path.insert(0,str(local/'deps'))
  import bcrypt
  if sql('select count(*) from HOA_DON',target)!='0':raise RuntimeError('Demo contains sales')
  names=sql('select TenDangNhap from TAI_KHOAN where TrangThai=0 order by TenDangNhap',target).splitlines()
  if not all(re.fullmatch('nv[0-9]{3}',n) for n in names):raise RuntimeError('Unexpected account')
  path=local/'staff.env'
  if not path.exists():
   with path.open('x') as f:
    for n in names:f.write(n+'=D2t!'+secrets.token_hex(12)+'\n')
  staff=dict(l.split('=',1) for l in read(path).splitlines())
  changes=[]
  for n in names:
   hashed=bcrypt.hashpw(staff[n].encode(),bcrypt.gensalt(11)).decode()
   changes.append(f"UPDATE TAI_KHOAN SET TrangThai=1,MatKhauHash=N'{hashed}' WHERE TenDangNhap='{n}' AND TrangThai=0;")
  script=read(here/'seed.sql').replace('-- STAFF','\n'.join(changes)).replace("'"+demo+"'","'"+target+"'")
  log('seed' if target==demo else 'seed-'+target,sql(script,target))
  if op=='rebuild':
   log('validation-'+target,sql(read(here/'validate.sql'),target))
   start(target)
 elif op=='inventory':log('inventory',sql(read(here/'inventory.sql'),active))
 elif op=='validate':log('validation',sql(read(here/'validate.sql'),active))
 elif op=='backup':
  key='demo'+stamp()
  backup(active,key)
  (local/'baseline.txt').write_text(key)
 elif op=='restore':
  db=demo+'_R'+stamp()
  compose('up','-d','--no-build','--wait','sql')
  restore(read(local/'baseline.txt'),db)
  log('validation-'+db,sql(read(here/'validate.sql'),db))
  start(db)
 elif op=='start':
  compose('up','-d','--no-build','--wait','sql')
  start(active)
 else:raise ValueError(op)
