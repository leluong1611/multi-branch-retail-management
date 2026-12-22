$ErrorActionPreference='Stop'
Set-Location (Resolve-Path "$PSScriptRoot/../..")
$qa='.retail-local/demo'
$source=Get-Content tests/ux-readonly.ps1 -Raw -Encoding UTF8
$source=$source.Replace('Set-Location (Split-Path -Parent $PSScriptRoot)','Set-Location (Resolve-Path "$PSScriptRoot/../..")').Replace('.retail-local/accounts.env','.retail-local/demo/accounts.env').Replace('stock -ne 45','stock -ne 62').Replace('125\.000','538\.000').Replace('20\.000','624\.500').Replace('2026-12-13T23%3A59','2026-12-14T16%3A48')
$source+="`n"+(Get-Content scripts/demo/pages.ps1 -Raw -Encoding UTF8)
$source | Set-Content "$qa/check.ps1" -Encoding UTF8
foreach($port in 5118,5116) {
 & "$qa/check.ps1" -Port $port | Tee-Object -FilePath "docs/demo/logs/ui-$port.txt"
}
