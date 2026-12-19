from pathlib import Path as P
import subprocess as sp,uuid,time,sys
root=next(x for x in P(__file__).resolve().parents if (x/'database/sqlserver/migrations').is_dir())
D=P(__file__).parent
db='RetailCore_K75_'+uuid.uuid4().hex[:10]
cmd=['sqlcmd','-S',sys.argv[1],'-E','-C','-b','-W','-h','-1','-f','65001','-l','6','-t','45']
def run(c):
 z=sp.run(cmd+c,stdout=sp.PIPE,stderr=sp.STDOUT)
 print(z.stdout.decode('utf8','replace').strip(),flush=True)
 z.check_returncode()
print(db,flush=True)
run(['-d','master','-Q','CREATE DATABASE ['+db+']'])
cmd+=['-d',db]
files=sorted(f for f in (root/'database/sqlserver/migrations').glob('*.sql') if f.name[:3] not in ('011',) and 'benchmark' not in f.name and 'business_queries' not in f.name)+sorted((root/'src/Retail.Web/Data/Sql').glob('*.sql'))
assert len(files)==18
for f in files:
 print(f.name,flush=True);run(['-i',str(f)])
nv="SET NOCOUNT ON; DECLARE @nv varchar(32)=(SELECT MIN(MaNhanVien) FROM dbo.TAI_KHOAN WHERE MaChiNhanh='CN01' AND MaVaiTro='VT04' AND TrangThai=1);"
run(['-Q',nv+"""
DECLARE @ncc varchar(32)=(SELECT MIN(MaNhaCungCap) FROM dbo.NHA_CUNG_CAP);
EXEC dbo.sp_TaoPhieuNhap 'PN1','KH01',@nv,@ncc;
EXEC dbo.sp_ThemChiTietPhieuNhap 'PN1',@nv,'HH001',1,1000;
EXEC dbo.sp_XacNhanPhieuNhap 'PN1',@nv;
EXEC dbo.sp_TaoPhieuXuat 'PX1','KH01',@nv,N'Test A';
EXEC dbo.sp_TaoPhieuXuat 'PX2','KH01',@nv,N'Test B';
EXEC dbo.sp_ThemChiTietPhieuXuat 'PX1',@nv,'HH001',1;
EXEC dbo.sp_ThemChiTietPhieuXuat 'PX2',@nv,'HH001',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TON_KHO WHERE MaKho='KH01' AND MaHangHoa='HH001' AND SoLuongTon=1) THROW 53000,'Invalid setup',1;
PRINT 'Initial stock 1';"""])
a=sp.Popen(cmd+['-Q',nv+"""BEGIN TRAN; EXEC dbo.sp_XacNhanPhieuXuat 'PX1',@nv; SELECT 'A holds',@@SPID,SYSDATETIME(); WAITFOR DELAY '00:00:05'; COMMIT; SELECT 'A commit',SYSDATETIME();"""],stdout=sp.PIPE,stderr=sp.STDOUT)
time.sleep(1)
run(['-Q',nv+"""SELECT 'B start',@@SPID,SYSDATETIME(); BEGIN TRY EXEC dbo.sp_XacNhanPhieuXuat 'PX2',@nv; THROW 53001,'Both accepted',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>51005 THROW; SELECT 'B rejected',ERROR_NUMBER(),SYSDATETIME(); END CATCH"""])
print(a.communicate()[0].decode());assert a.returncode==0
run(['-Q',"""SET NOCOUNT ON; SELECT MaPhieuXuat,TrangThai FROM dbo.PHIEU_XUAT;
SELECT SoLuongTon FROM dbo.TON_KHO WHERE MaKho='KH01' AND MaHangHoa='HH001';
IF NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho='KH01' AND MaHangHoa='HH001' AND SoLuongTon=0) OR (SELECT COUNT(*) FROM dbo.PHIEU_XUAT WHERE TrangThai='XAC_NHAN')<>1 OR (SELECT COUNT(*) FROM dbo.BIEN_DONG_KHO WHERE MaChiTietXuat IS NOT NULL AND SoLuongBienDong=-1)<>1 THROW 53002,'Invalid ledger',1;
PRINT 'PASS DT02 outbound';"""])
