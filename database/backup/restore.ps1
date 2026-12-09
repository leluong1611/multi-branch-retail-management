param(
    [Parameter(Mandatory)][string]$PgBin,
    [Parameter(Mandatory)][string]$Bundle,
    [Parameter(Mandatory)][string]$ClusterId,
    [Parameter(Mandatory)][string]$DumpSha256,
    [Parameter(Mandatory)][string]$GlobalsSha256,
    [Parameter(Mandatory)][string]$TocSha256,
    [string]$User = 'retail_restore_bootstrap',
    [ValidateSet('multi_branch_retail_restore_test','multi_branch_retail_restore_drill','multi_branch_retail_restore_replay')]
    [string]$Database = 'multi_branch_retail_restore_test',
    [switch]$RolesPrepared
)
$ErrorActionPreference = 'Stop'
$conn = @('-h','127.0.0.1','-p','55441','-U',$User)
function Invoke-Sql {
    param([string]$Db,[string]$Sql)
    $Sql | & "$PgBin/psql.exe" -X -qAt @conn -d $Db -v ON_ERROR_STOP=1
    if ($LASTEXITCODE) { throw "SQL failed on $Db." }
}
foreach ($file in @{
    'retail.dump' = $DumpSha256
    'retail.globals.sql' = $GlobalsSha256
    'retail.toc.txt' = $TocSha256
}.GetEnumerator()) {
    if ((Get-FileHash -LiteralPath (Join-Path $Bundle $file.Key) -Algorithm SHA256).Hash -ne $file.Value) {
        throw "SHA-256 mismatch: $($file.Key)"
    }
    "SHA-256 OK $($file.Key)"
}
if ($ClusterId -notmatch '^\d+$' -or $ClusterId -eq '7717259076993190928') { throw 'Invalid destination cluster ID.' }
$check = Invoke-Sql postgres "SELECT system_identifier::text='$ClusterId' AND inet_server_port()=55441 AND inet_server_addr()='127.0.0.1' AND current_setting('server_version_num')::int BETWEEN 170000 AND 179999 AND NOT EXISTS (SELECT FROM pg_database WHERE datname='$Database') FROM pg_control_system();"
if ($check -ne 't') { throw 'Destination identity or absence check failed.' }
if (-not $RolesPrepared) {
    # Preserve the source owner name as NOLOGIN. Never recreate the source superuser's capabilities.
    $globals = Join-Path $Bundle 'retail.globals.sql'
    $roles = Get-Content -LiteralPath $globals -Encoding UTF8
    if ($roles -match '^(?!ALTER ROLE retail_test_bootstrap\b).*\b(SUPERUSER|CREATEROLE|CREATEDB|BYPASSRLS|REPLICATION)\b' -or
        $roles -match 'PASSWORD\s+''|^CREATE TABLESPACE|^ALTER SYSTEM|^\\connect') {
        throw 'Unexpected privileged or unsupported globals. Review before applying.'
    }
    $roleSql = ($roles | Where-Object { $_ -notmatch '^ALTER ROLE retail_test_bootstrap\b' } |
        ForEach-Object { $_ -replace '^((?:GRANT ).+) GRANTED BY retail_test_bootstrap;$','$1;' }) -join "`n"
    Invoke-Sql postgres ("BEGIN;`n" + $roleSql + "`nCOMMIT;")
}
$ready = Invoke-Sql postgres "SELECT count(*)=6 FROM pg_roles WHERE rolname IN ('db_admin','db_app','db_readonly','retail_read_exec','retail_write_exec','retail_test_bootstrap') AND NOT rolcanlogin AND NOT rolsuper AND NOT rolcreaterole AND NOT rolcreatedb AND NOT rolbypassrls AND NOT rolreplication;"
if ($ready -ne 't') { throw 'Required owner or group roles missing or overprivileged.' }
& "$PgBin/createdb.exe" @conn -T template0 -E UTF8 --locale=C $Database
if ($LASTEXITCODE) { throw 'Could not create the empty restore database.' }
Invoke-Sql postgres "REVOKE CONNECT,TEMPORARY ON DATABASE $Database FROM PUBLIC; GRANT CONNECT,CREATE,TEMPORARY ON DATABASE $Database TO db_admin;"
$watch = [Diagnostics.Stopwatch]::StartNew()
& "$PgBin/pg_restore.exe" @conn --exit-on-error --single-transaction -d $Database (Join-Path $Bundle 'retail.dump')
if ($LASTEXITCODE) { throw 'Restore failed. Keep the database for inspection and use a fresh name for retry.' }
"Restore $Database in $($watch.Elapsed.TotalSeconds) seconds"
Invoke-Sql $Database @'
BEGIN;
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM retail_security.login_binding b
        LEFT JOIN pg_roles r ON r.rolname=b.login_name
        WHERE r.oid IS NULL OR NOT r.rolcanlogin
    ) THEN RAISE EXCEPTION 'Missing eligible LOGIN for mapping'; END IF;
END $$;
UPDATE retail_security.login_binding b SET login_oid=r.oid
FROM pg_roles r WHERE r.rolname=b.login_name AND b.login_oid<>r.oid;
COMMIT;
'@
Invoke-Sql postgres "GRANT CONNECT ON DATABASE $Database TO db_app,db_readonly;"
