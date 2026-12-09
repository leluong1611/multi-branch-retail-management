param(
    [Parameter(Mandatory)][string]$PgBin,
    [Parameter(Mandatory)][string]$BackupRoot,
    [Parameter(Mandatory)][string]$ClusterId,
    [string]$User = 'retail_test_bootstrap'
)
$ErrorActionPreference = 'Stop'
$db = 'multi_branch_retail_security_test'
$conn = @('-h','127.0.0.1','-p','55440','-U',$User)
if ($ClusterId -notmatch '^\d+$' -or $ClusterId -eq '7717262694115868860') { throw 'Invalid source cluster ID.' }
$root = (Get-Item -LiteralPath $BackupRoot).FullName
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path.TrimEnd('\')
if ($root -eq $repo -or $root.StartsWith("$repo\",[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Backup root must be outside the repository.'
}
function Confirm-Source {
    $sql = @"
BEGIN READ ONLY;
SELECT system_identifier::text='$ClusterId' AND current_database()='$db'
 AND inet_server_addr()='127.0.0.1' AND inet_server_port()=55440
 AND current_setting('server_version_num')::int BETWEEN 170000 AND 179999
 AND current_setting('default_transaction_read_only')='on'
 AND (SELECT array_agg(version ORDER BY version)=ARRAY(SELECT generate_series(1,13)) FROM retail_migration.schema_version)
 AND NOT EXISTS (SELECT FROM pg_stat_activity WHERE backend_type='client backend' AND pid<>pg_backend_pid())
 AND NOT EXISTS (SELECT FROM pg_prepared_xacts)
FROM pg_control_system();
COMMIT;
"@
    $check = & "$PgBin/psql.exe" -X -qAt @conn -d $db -v ON_ERROR_STOP=1 -c $sql
    if ($LASTEXITCODE -or $check -ne 't') { throw 'Source identity, migration or quiescence check failed.' }
}
Confirm-Source
$folder = Join-Path $root ("backup-"+[DateTime]::UtcNow.ToString('yyyyMMddTHHmmssZ')+'-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $folder | Out-Null
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
& icacls.exe $folder /grant:r "*${sid}:(OI)(CI)F" '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F'
if ($LASTEXITCODE) { throw 'Could not set the backup directory ACL.' }
& icacls.exe $folder /inheritance:r
if ($LASTEXITCODE) { throw 'Could not remove inherited ACLs.' }
$dump = Join-Path $folder 'retail.dump'
$globals = Join-Path $folder 'retail.globals.sql'
$toc = Join-Path $folder 'retail.toc.txt'
$watch = [Diagnostics.Stopwatch]::StartNew()
& "$PgBin/pg_dump.exe" @conn -Fc --lock-wait-timeout=10s -d $db -f $dump
if ($LASTEXITCODE) { throw 'pg_dump failed.' }
"pg_dump seconds: $($watch.Elapsed.TotalSeconds)"
Confirm-Source
$watch.Restart()
& "$PgBin/pg_dumpall.exe" @conn -l postgres --globals-only --no-role-passwords -f $globals
if ($LASTEXITCODE) { throw 'pg_dumpall failed.' }
"pg_dumpall seconds: $($watch.Elapsed.TotalSeconds)"
$watch.Restart()
& "$PgBin/pg_restore.exe" --list --file $toc $dump
if ($LASTEXITCODE) { throw 'Archive listing failed.' }
"pg_restore --list seconds: $($watch.Elapsed.TotalSeconds)"
Confirm-Source
foreach ($file in @($dump,$globals,$toc)) {
    $item = Get-Item -LiteralPath $file
    [pscustomobject]@{ Path=$item.FullName; Bytes=$item.Length; SHA256=(Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }
}
