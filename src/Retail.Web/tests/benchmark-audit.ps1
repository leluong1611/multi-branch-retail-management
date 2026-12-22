$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$server = 'localhost\MSSQLSERVER01'
$catalog = 'RetailCore_AuditPerf_' + [Guid]::NewGuid().ToString('N').Substring(0, 8)
$output = New-Item -ItemType Directory -Force docs/benchmark-audit
$migrations = '../../database/sqlserver/migrations'

sqlcmd -S $server -E -C -b -I -Q "CREATE DATABASE [$catalog];" | Out-Null
if ($LASTEXITCODE) { throw 'Benchmark database could not be created.' }
function Apply([string] $file) {
    sqlcmd -S $server -E -C -b -I -f 65001 -d $catalog -i $file | Out-Null
    if ($LASTEXITCODE) { throw "Benchmark migration failed: $file" }
}

foreach ($name in '001_foundation','002_seed_master_data','003_inbound','004_outbound','005_transfer','006_sales','007_triggers','008_views_functions') {
    Apply "$migrations/$name.sql"
}
$fixtureFile = Join-Path ([IO.Path]::GetTempPath()) "$catalog.sql"
try {
    (Get-Content -Raw -Encoding UTF8 "$migrations/011_large_dataset.sql").Replace(
        "'MultiBranchRetailCore_Perf'", "'$catalog'") | Set-Content -LiteralPath $fixtureFile -Encoding utf8
    Apply $fixtureFile
} finally {
    Remove-Item -LiteralPath $fixtureFile -ErrorAction SilentlyContinue
}

$queries = @(
    @{Name='01-invoices'; Sql="SELECT MaHoaDon,ThoiGianHoanTat FROM dbo.HOA_DON WHERE MaChiNhanh='CN01' AND ThoiGianHoanTat>='2026-01-01T00:00:00+07:00' AND TrangThai='HOAN_TAT' OPTION(RECOMPILE);"}
    @{Name='02-lines'; Sql="SELECT MaHoaDon,SoLuongBan,DonGiaBan FROM dbo.CHI_TIET_HOA_DON WHERE MaHangHoa='HH001' OPTION(RECOMPILE);"}
    @{Name='03-movements'; Sql="SELECT LoaiBienDong,SoLuongBienDong,ThoiGianBienDong FROM dbo.BIEN_DONG_KHO WHERE MaKho='KH01' AND MaHangHoa='HH001' ORDER BY ThoiGianBienDong OPTION(RECOMPILE);"}
)

$options = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
$options['Data Source'] = $server
$options['Initial Catalog'] = $catalog
$options['Integrated Security'] = $true
$options['TrustServerCertificate'] = $true
$database = [System.Data.SqlClient.SqlConnection]::new($options.ConnectionString)
try {
    $database.Open()
    $summary = @()
    foreach ($phase in 'before','after') {
        if ($phase -eq 'after') { Apply "$migrations/009_indexes.sql" }
        foreach ($query in $queries) {
            $messages = New-Object System.Collections.Generic.List[string]
            $handler = [System.Data.SqlClient.SqlInfoMessageEventHandler]{
                param($sender, $eventArgs)
                $messages.Add($eventArgs.Message)
            }
            $database.add_InfoMessage($handler)
            $command = $database.CreateCommand()
            $command.CommandTimeout = 90
            $command.CommandText = 'SET STATISTICS TIME ON; SET STATISTICS IO ON; SET STATISTICS XML ON; ' +
                $query.Sql + ' SET STATISTICS XML OFF; SET STATISTICS IO OFF; SET STATISTICS TIME OFF;'
            $plan = $null
            $result = $null
            try {
                $result = $command.ExecuteReader()
                do {
                    if ($result.FieldCount -eq 1 -and $result.GetName(0) -eq 'Microsoft SQL Server 2005 XML Showplan') {
                        if ($result.Read()) { $plan = [string]$result.GetValue(0) }
                    } else {
                        while ($result.Read()) { }
                    }
                } while ($result.NextResult())
            } finally {
                if ($result) { $result.Dispose() }
                $database.remove_InfoMessage($handler)
                $command.Dispose()
            }
            if (!$plan -or $plan -notmatch '<ShowPlanXML') { throw 'Actual execution plan not returned.' }
            $plan | Set-Content -LiteralPath (Join-Path $output.FullName "$phase-$($query.Name).sqlplan") -Encoding utf8
            $stats = $messages -join [Environment]::NewLine
            $stats | Set-Content -LiteralPath (Join-Path $output.FullName "$phase-$($query.Name).txt") -Encoding utf8
            $reads = [regex]::Matches($stats, '(?i)(?<!lob )logical reads (\d+)') |
                ForEach-Object { [long]$_.Groups[1].Value } | Measure-Object -Sum
            $times = [regex]::Matches($stats, '(?i)SQL Server Execution Times:\s*CPU time = (\d+) ms,\s*elapsed time = (\d+) ms')
            if (!$times.Count -or !$reads.Count) { throw 'SQL Server timing or IO statistics missing.' }
            $elapsed = ($times | ForEach-Object { [long]$_.Groups[2].Value } | Measure-Object -Maximum).Maximum
            $summary += [pscustomobject]@{ Phase=$phase; Query=$query.Name; LogicalReads=$reads.Sum; ElapsedMs=$elapsed }
        }
    }
    $summary | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $output.FullName 'summary.csv') -Encoding utf8
    "Isolated benchmark database: $catalog; 10,000 invoices, 100,000 invoice lines, 100,500 stock movements."
    $summary | Format-Table -AutoSize
} finally {
    $database.Dispose()
}
