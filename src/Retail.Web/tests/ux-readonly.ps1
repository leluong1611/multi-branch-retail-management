param([int]$Port = 5114)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$baseUri = "http://127.0.0.1:$Port"
$credentials = @{}
foreach ($line in Get-Content -LiteralPath .retail-local/accounts.env) {
    if ($line -match '^RETAIL_ACCEPTANCE_([^=]+)=(.+)$') { $credentials[$Matches[1]] = $Matches[2] }
}

function SignIn([string]$username, [string]$role) {
    $form = Invoke-WebRequest "$baseUri/Account/Login" -UseBasicParsing -SessionVariable session
    $token = [regex]::Match($form.Content, 'name="__RequestVerificationToken"[^>]*value="([^"]+)"').Groups[1].Value
    Invoke-WebRequest "$baseUri/Account/Login" -UseBasicParsing -Method Post -WebSession $session -Body @{
        __RequestVerificationToken = $token; TenDangNhap = $username; MatKhau = $credentials[$role]
    } | Out-Null
    if (!($session.Cookies.GetCookies([Uri]$baseUri) | Where-Object Name -Like 'RetailCore.Auth*')) {
        throw "Could not sign in the $role fixture."
    }
    return $session
}

function Visit($session, [string]$route) {
    Invoke-WebRequest "$baseUri$route" -UseBasicParsing -WebSession $session
}

function VerifyStatus([int]$expected, [scriptblock]$request) {
    try { $actual = (& $request).StatusCode }
    catch [System.Net.WebException] { $actual = [int]$_.Exception.Response.StatusCode }
    if ($actual -ne $expected) { throw "Expected HTTP $expected, got $actual." }
}

$sessions = @{}
$roles = [ordered]@{VT01='admin';VT02='quanlychuoi';VT03='nv003';VT04='nv008';VT05='nv018'}
foreach ($role in $roles.Keys) {
    $session = SignIn $roles[$role] $role
    $sessions[$role] = $session
    $page = Visit $session '/'
    if ($page.Content -notmatch 'retail-dashboard-banner' -or $page.Content -notmatch 'retail-chart') {
        throw "Role $role dashboard is missing."
    }
    $nav = [regex]::Match($page.Content, '(?s)<aside[^>]*id="retail-sidebar".*?</aside>').Value
    $links = [regex]::Matches($nav,'href="([^"]+)"')
    if (!$links.Count) { throw "Role $role menu is empty." }
    foreach ($link in $links) {
        $path = [Net.WebUtility]::HtmlDecode($link.Groups[1].Value)
        if ($path.StartsWith('/') -and !$path.StartsWith('//')) { Visit $session $path | Out-Null }
    }
    "$role dashboard and menu PASS"
}
VerifyStatus 401 { Invoke-WebRequest "$baseUri/api/ui/options/pos" -UseBasicParsing }
VerifyStatus 403 { Visit $sessions.VT01 '/api/ui/options/customers' }
VerifyStatus 403 { Visit $sessions.VT04 '/api/ui/options/pos' }
VerifyStatus 403 { Visit $sessions.VT05 '/Inventory/Movements' }
$otherWarehouse = (Visit $sessions.VT04 '/api/ui/options/products?search=HH001&warehouse=KH02').Content
if ($otherWarehouse.Trim() -ne '[]') { throw 'Warehouse lookup exposed stock from a different branch.' }
$available = (Visit $sessions.VT05 '/api/ui/options/pos?search=HH001').Content | ConvertFrom-Json
$pos = $available | Where-Object code -eq 'HH001' | Select-Object -First 1
if (!$pos -or $pos.stock -ne 45 -or $pos.price -ne 5000) {
    throw 'POS did not report the confirmed price and stock for the correct branch.'
}
$companyRevenue = Visit $sessions.VT02 '/Reports/Revenue?from=2026-12-13&to=2026-12-13'
$branchRevenue = Visit $sessions.VT03 '/Reports/Revenue?from=2026-12-13&to=2026-12-13&search=CN02'
if ($companyRevenue.Content -notmatch '125\.000' -or $companyRevenue.Content -notmatch '20\.000' -or
    $branchRevenue.Content -match '<td>CN02</td>') {
    throw 'Revenue no longer matches the acceptance data or branch access boundaries.'
}
$priceHistory = Visit $sessions.VT02 '/Reports/PriceHistory?product=HH001&localTime=2026-12-13T23%3A59'
if ($priceHistory.Content -notmatch '4\.500' -or $priceHistory.Content -notmatch '5\.000') {
    throw 'Price versions are missing from the retail chart.'
}
'Lookup policies, branch scope, POS read model, revenue and historical price versions PASS'
