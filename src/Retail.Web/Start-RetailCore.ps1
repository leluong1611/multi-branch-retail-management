param(
    [ValidateRange(1024, 65535)]
    [int] $Port = 5114,
    [switch] $ReleaseCheck,
    [switch] $GitHubCheck
)

$ErrorActionPreference = 'Stop'
if ($GitHubCheck -and $ReleaseCheck) { throw 'Choose one test project.' }
$project = if ($GitHubCheck) { 'retailcore-github-check' } elseif ($ReleaseCheck) { 'retailcore-release-check' } else { 'retailcore-final' }
if ($ReleaseCheck) {
    if ($PSBoundParameters.ContainsKey('Port') -and $Port -ne 5120) { throw 'Release check uses 5120 only.' }
    $Port = 5120
}
$root = Join-Path $PSScriptRoot '.retail-local'
if ($ReleaseCheck) { $root = Join-Path $root 'release-check' }
if ($GitHubCheck) {
    if ($PSBoundParameters.ContainsKey('Port') -and $Port -ne 5121) { throw 'GitHub check uses 5121 only.' }
    $Port = 5121
    $root = Join-Path $root 'github-check'
}
$sqlEnv = Join-Path $root 'sql.env'
$accountsEnv = Join-Path $root 'accounts.env'

function New-LocalPassword {
    $bytes = New-Object byte[] 24
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return 'Aa9!' + [Convert]::ToBase64String($bytes).Replace('+', '-').Replace('/', '_')
}

Push-Location $PSScriptRoot
try {
    $engine = docker info --format '{{.OSType}}'
    if ($LASTEXITCODE -or $engine -ne 'linux') { throw 'Docker Desktop must be running Linux containers.' }
    if (!(Test-Path -LiteralPath $root -PathType Container)) {
        New-Item -ItemType Directory -Path $root | Out-Null
        $owner = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
        icacls.exe $root /inheritance:r /grant:r "*${owner}:(OI)(CI)F" | Out-Null
        if ($LASTEXITCODE) { throw 'Could not restrict permissions for the local credentials directory.' }
    }
    $hasSql = Test-Path -LiteralPath $sqlEnv -PathType Leaf
    $hasAccounts = Test-Path -LiteralPath $accountsEnv -PathType Leaf
    if ($hasSql -ne $hasAccounts) { throw 'Local credential files are incomplete. Restore the missing file before startup.' }
    if (!$hasSql) {
        if (docker volume ls -q --filter "name=^${project}_core-data$") {
            throw 'The existing SQL volume requires its original locally saved credentials.'
        }
        @(
            "RETAIL_SQL_ADMIN_PASSWORD=$(New-LocalPassword)"
            "RETAIL_SQL_RUNTIME_PASSWORD=$(New-LocalPassword)"
        ) | Set-Content -LiteralPath $sqlEnv -Encoding Ascii
        @('VT01','VT02','VT03','VT04','VT05','VT03_CN02','VT04_CN02','VT05_CN02') | ForEach-Object {
            "RETAIL_ACCEPTANCE_$_=$(New-LocalPassword)"
        } | Set-Content -LiteralPath $accountsEnv -Encoding Ascii
    }

    $env:RETAIL_ACCOUNTS_FILE = $accountsEnv
    $env:RETAIL_WEB_PORT = [string]$Port
    docker compose --env-file $sqlEnv -p $project config --quiet
    if ($LASTEXITCODE) { throw 'Docker Compose configuration is invalid.' }
    docker compose --env-file $sqlEnv -p $project up -d --build --wait --wait-timeout 420
    if ($LASTEXITCODE) { throw 'Docker Compose could not start the Core stack.' }
    Write-Output "Retail Core is ready at http://127.0.0.1:$Port"
    Write-Output "Acceptance passwords are saved locally in $accountsEnv"
} finally {
    Pop-Location
}
