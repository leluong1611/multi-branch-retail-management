param(
    [ValidatePattern('^RetailCore_WebSmoke_[a-zA-Z0-9_]+$')]
    [string] $Database,
    [int] $Port,
    [string] $Assembly = 'obj/verification/Retail.Web.dll',
    [switch] $Compose,
    [switch] $AccountsOnly,
    [ValidateSet('retailcore-final','retailcore-audit-clean','retailcore-release-check','retailcore-github-check')]
    [string] $ComposeProject = 'retailcore-final'
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if ($ComposeProject -eq 'retailcore-release-check') {
    if (!$Compose -or ($Port -and $Port -ne 5120)) { throw 'Release check requires Compose on port 5120.' }
    $Port = 5120
}
if ($ComposeProject -eq 'retailcore-github-check') {
    if (!$Compose -or ($Port -and $Port -ne 5121)) { throw 'GitHub check requires Compose on port 5121.' }
    $Port = 5121
}
if (!$Port) { $Port = if ($ComposeProject -eq 'retailcore-audit-clean') { 5115 } elseif ($Compose) { 5114 } else { 5112 } }
if ($ComposeProject -eq 'retailcore-audit-clean' -and (!$Compose -or $Port -ne 5115)) {
    throw 'The independent Compose audit must run on port 5115.'
}
$composeSecrets = if ($ComposeProject -eq 'retailcore-github-check') { '.retail-local/github-check' } elseif ($ComposeProject -eq 'retailcore-release-check') { '.retail-local/release-check' } elseif ($ComposeProject -eq 'retailcore-audit-clean') { '.retail-local/clean-audit' } else { '.retail-local' }
$baseUrl = "http://127.0.0.1:$Port"
$server = 'localhost\MSSQLSERVER01'
$serverProcess = $null
$acceptance = @{}

if ($Compose) {
    if ($Database) { throw 'Compose mode uses the container database only.' }
    foreach ($line in Get-Content -LiteralPath (Join-Path $composeSecrets 'accounts.env')) {
        $key, $value = $line.Split('=', 2)
        $acceptance[$key] = $value
    }
} else {
    if (!$Database -or !$env:RETAIL_LEGACY_SMOKE_PASSWORD) { throw 'An isolated database and a local smoke password are required.' }
    if (Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue) { throw 'The test port is in use.' }
    $userSecretsId = (Select-Xml -Path Retail.Web.csproj -XPath '//UserSecretsId').Node.InnerText
    $secretFile = Join-Path $env:APPDATA "Microsoft/UserSecrets/$userSecretsId/secrets.json"
    $secretConfig = Get-Content -Raw -LiteralPath $secretFile | ConvertFrom-Json
    $runtime = $null
    foreach ($entry in $secretConfig.PSObject.Properties | Where-Object Name -Like 'ConnectionStrings:*') {
        $candidate = [System.Data.SqlClient.SqlConnectionStringBuilder]::new([string]$entry.Value)
        if ($candidate.UserID -eq 'retail_app' -and $candidate.InitialCatalog -eq 'MultiBranchRetailCore_Test') {
            $runtime = $candidate
            break
        }
    }
    if (!$runtime) { throw 'Existing retail_app configuration not found.' }
    $runtime['Initial Catalog'] = $Database
    $env:ConnectionStrings__IsolatedSmoke = $runtime.ConnectionString
    $env:IsolatedDatabase = $Database
    $env:ASPNETCORE_ENVIRONMENT = 'Development'
    $env:ASPNETCORE_URLS = $baseUrl
    $env:UseEphemeralSessionKeys = 'true'
    $env:Logging__EventLog__LogLevel__Default = 'None'
    $assemblyPath = (Resolve-Path -LiteralPath $Assembly).Path
    $serverProcess = Start-Process dotnet -ArgumentList ('"' + $assemblyPath + '"') -WorkingDirectory (Get-Location) -WindowStyle Hidden -PassThru
}

function SqlScalar([string] $sql) {
    if ($Compose) {
        $env:RETAIL_ACCOUNTS_FILE = (Resolve-Path -LiteralPath (Join-Path $composeSecrets 'accounts.env')).Path
        $env:RETAIL_WEB_PORT = [string]$Port
        $result = "SET NOCOUNT ON; $sql" | docker compose --env-file (Join-Path $composeSecrets 'sql.env') -p $ComposeProject exec -T sql bash -c 'SQLCMDPASSWORD=$MSSQL_SA_PASSWORD /opt/mssql-tools18/bin/sqlcmd -S localhost -d MultiBranchRetailCore_Test -U sa -C -b -I -W -h -1'
    } else {
        $result = sqlcmd -S $server -E -C -b -d $Database -W -h -1 -Q "SET NOCOUNT ON; $sql"
    }
    if ($LASTEXITCODE) { throw 'Fixture query failed.' }
    return ($result | Select-Object -First 1).Trim()
}

function Field($response, [string] $name) {
    return [regex]::Match($response.Content, 'name="' + [regex]::Escape($name) + '"[^>]*value="([^"]+)"').Groups[1].Value
}

function Login([string] $name, [string] $password) {
    $login = Invoke-WebRequest "$baseUrl/Account/Login" -UseBasicParsing -SessionVariable session
    Invoke-WebRequest "$baseUrl/Account/Login" -UseBasicParsing -WebSession $session -Method Post -Body @{
        __RequestVerificationToken = (Field $login '__RequestVerificationToken')
        TenDangNhap = $name
        MatKhau = $password
    } | Out-Null
    if (!($session.Cookies.GetCookies([uri]$baseUrl) | Where-Object Name -Like 'RetailCore.Auth*')) {
        throw 'Login failed for a smoke fixture.'
    }
    return $session
}

function Request($session, [string] $path) {
    return Invoke-WebRequest "$baseUrl$path" -UseBasicParsing -WebSession $session
}

function Post($session, [string] $path, $form, [hashtable] $values) {
    $values['__RequestVerificationToken'] = Field $form '__RequestVerificationToken'
    return Invoke-WebRequest "$baseUrl$path" -UseBasicParsing -WebSession $session -Method Post -Body $values
}

function Password([string] $role) {
    if (!$Compose) { return $env:RETAIL_LEGACY_SMOKE_PASSWORD }
    return $acceptance["RETAIL_ACCEPTANCE_$role"]
}

function ExpectStatus([int] $status, [scriptblock] $request) {
    try { $actual = (& $request).StatusCode }
    catch [System.Net.WebException] { $actual = [int]$_.Exception.Response.StatusCode }
    if ($actual -ne $status) { throw "Expected HTTP $status but received $actual." }
}

try {
    $ready = $false
    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        try {
            $ready = (Invoke-WebRequest "$baseUrl/health/ready" -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200
            if ($ready) { break }
        } catch { Start-Sleep -Milliseconds 250 }
    }
    if (!$ready) { throw 'Smoke website did not become healthy.' }

    if ($Compose -and (SqlScalar "SELECT IIF(OBJECT_ID(N'dbo.WebComposeMigration') IS NULL,0,1);") -ne '1') {
        throw 'Compose audit refused to run against an unmanaged database.'
    }
    $admin = Login 'admin' (Password 'VT01')
    $manager = Login 'quanlychuoi' (Password 'VT02')
    $branchLead = Login 'nv003' (Password 'VT03')
    $source = Login 'nv008' (Password 'VT04')
    $branchSeller = Login 'nv018' (Password 'VT05')
    'CORE-01 authentication for all five roles PASS'

    foreach ($user in @($admin,$manager,$branchLead,$source,$branchSeller)) {
        $dashboard = Request $user '/'
        $menu = [regex]::Match($dashboard.Content, '(?s)<aside.*?</aside>').Value
        $links = [regex]::Matches($menu, 'href="([^"]+)"')
        if (!$links.Count) { throw 'Authenticated menu is missing.' }
        foreach ($link in $links) {
            $path = [Net.WebUtility]::HtmlDecode($link.Groups[1].Value)
            if ($path.StartsWith('/') -and !$path.StartsWith('//')) { Request $user $path | Out-Null }
        }
    }
    ExpectStatus 403 { Request $admin '/Reports/Stock' }
    ExpectStatus 403 { Request $manager '/MasterData?section=accounts' }
    ExpectStatus 403 { Request $branchLead '/MasterData/Edit?section=customers' }
    ExpectStatus 403 { Request $source '/Sales/Create' }
    ExpectStatus 403 { Request $branchSeller '/Inventory/Movements' }
    ExpectStatus 400 { Invoke-WebRequest "$baseUrl/Account/Login" -UseBasicParsing -Method Post -Body @{} }
    'Five role menus, server authorization and missing CSRF PASS'

    $foreign = (SqlScalar @'
SELECT TOP(1) CONCAT(k.MaKho,'|',t.TenDangNhap,'|',m.TenDangNhap,'|',s.TenDangNhap)
FROM dbo.TAI_KHOAN src JOIN dbo.KHO_HANG k ON k.MaChiNhanh<>src.MaChiNhanh
JOIN dbo.TAI_KHOAN t ON t.MaChiNhanh=k.MaChiNhanh AND t.MaVaiTro='VT04'
JOIN dbo.TAI_KHOAN m ON m.MaChiNhanh=k.MaChiNhanh AND m.MaVaiTro='VT03'
JOIN dbo.TAI_KHOAN s ON s.MaChiNhanh=k.MaChiNhanh AND s.MaVaiTro='VT05'
WHERE src.TenDangNhap='nv008' ORDER BY k.MaKho,t.MaNhanVien,m.MaNhanVien,s.MaNhanVien;
'@).Split('|')
    $destination = Login $foreign[1] (Password 'VT04_CN02')
    $reviewer = Login $foreign[2] (Password 'VT03_CN02')
    $seller = Login $foreign[3] (Password 'VT05_CN02')
    $sourceWarehouse = SqlScalar "SELECT k.MaKho FROM dbo.KHO_HANG k JOIN dbo.TAI_KHOAN a ON a.MaChiNhanh=k.MaChiNhanh WHERE a.TenDangNhap='nv008';"
    $supplier = SqlScalar 'SELECT TOP(1) MaNhaCungCap FROM dbo.NHA_CUNG_CAP ORDER BY MaNhaCungCap;'
    $customer = SqlScalar 'SELECT TOP(1) MaKhachHang FROM dbo.KHACH_HANG ORDER BY MaKhachHang;'
    $category = SqlScalar 'SELECT TOP(1) MaDanhMuc FROM dbo.DANH_MUC ORDER BY MaDanhMuc;'
    $product = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    $branch = SqlScalar "SELECT MaChiNhanh FROM dbo.TAI_KHOAN WHERE TenDangNhap='nv008';"

    function CreateMaster($session, [string] $section, [hashtable] $fields) {
        $url = "/MasterData/Edit?section=$section"
        $form = Request $session $url
        $saved = Post $session $url $form $fields
        if ($saved.BaseResponse.ResponseUri.AbsolutePath -ne '/MasterData') {
            if ($saved.BaseResponse.ResponseUri.AbsolutePath -ne '/MasterData/Index') {
                $validation = [regex]::Match($saved.Content, 'validation-summary-errors[\s\S]{0,800}</ul>').Value
                throw "Master data did not redirect after saving $section. $validation"
            }
        }
    }

    $userId = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    $temporaryPassword = [Guid]::NewGuid().ToString('N')
    CreateMaster $admin 'accounts' @{
        'Input.Id'=$userId; 'Input.Name'='Smoke Account'; 'Input.First'=$userId
        'Input.Second'='VT05'; 'Input.Third'=$branch; 'Input.Password'=$temporaryPassword; 'Input.Active'='true'
    }
    $temporaryLogin = Login $userId $temporaryPassword
    $lockUrl = "/MasterData/Edit/${userId}?section=accounts"
    $accountForm = Request $admin $lockUrl
    $replacementPassword = [Guid]::NewGuid().ToString('N')
    Post $admin $lockUrl $accountForm @{
        'Input.Id'=$userId; 'Input.Name'='Smoke Account'; 'Input.First'=$userId
        'Input.Second'='VT05'; 'Input.Third'=$branch; 'Input.Active'='true'; 'Input.Password'=$replacementPassword
    } | Out-Null
    $revoked = Request $temporaryLogin '/Account/Profile'
    if ($revoked.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login') { throw 'Password change did not revoke the previous session.' }
    $temporaryLogin = Login $userId $replacementPassword
    $secondSession = Login $userId $replacementPassword
    $changeForm = Request $temporaryLogin '/Account/ChangePassword'
    $personalPassword = [Guid]::NewGuid().ToString('N')
    $failure = Post $temporaryLogin '/Account/ChangePassword' $changeForm @{
        CurrentPassword=[Guid]::NewGuid().ToString('N'); NewPassword=$personalPassword; ConfirmPassword=$personalPassword
    }
    if ($failure.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/ChangePassword' -or
        $failure.Content.Contains($personalPassword) -or $failure.Content -notmatch 'validation-summary-errors') {
        throw 'Incorrect current password or secret reflection regression.'
    }
    ExpectStatus 400 {
        Invoke-WebRequest "$baseUrl/Account/ChangePassword" -UseBasicParsing -Method Post -WebSession $temporaryLogin -Body @{}
    }
    $changed = Post $temporaryLogin '/Account/ChangePassword' $changeForm @{
        CurrentPassword=$replacementPassword; NewPassword=$personalPassword; ConfirmPassword=$personalPassword
    }
    if ($changed.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login' -or $changed.Content.Contains($personalPassword)) {
        throw 'Personal password change did not securely end the session.'
    }
    $secondRevoked = Request $secondSession '/Account/Profile'
    if ($secondRevoked.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login') { throw 'Another old session remained active.' }
    $temporaryLogin = Login $userId $personalPassword
    if ((SqlScalar "SELECT IIF(LEN(MatKhauHash)=60 AND LEFT(MatKhauHash,4) LIKE CHAR(36)+'2[aby]'+CHAR(36),1,0) FROM dbo.TAI_KHOAN WHERE MaNhanVien='$userId';") -ne '1') {
        throw 'Password storage was not BCrypt.'
    }
    $accountForm = Request $admin $lockUrl
    Post $admin $lockUrl $accountForm @{
        'Input.Id'=$userId; 'Input.Name'='Smoke Account'; 'Input.First'=$userId
        'Input.Second'='VT05'; 'Input.Third'=$branch; 'Input.Active'='false'
    } | Out-Null
    $locked = Request $temporaryLogin '/Account/Profile'
    if ($locked.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login') { throw 'Locked session was not revoked.' }
    $accountForm = Request $admin $lockUrl
    Post $admin $lockUrl $accountForm @{
        'Input.Id'=$userId; 'Input.Name'='Smoke Account'; 'Input.First'=$userId
        'Input.Second'='VT05'; 'Input.Third'=$branch; 'Input.Active'='true'
    } | Out-Null
    Login $userId $personalPassword | Out-Null
    'CORE-03 user creation, branch and role, administrator reset, self-change, BCrypt, CSRF, lock and unlock PASS'

    if ($AccountsOnly) {
        $registration = Invoke-WebRequest "$baseUrl/Account/Register" -UseBasicParsing
        if ($registration.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login') { throw 'Anonymous registration was accessible.' }
        ExpectStatus 404 { Request $admin '/Account/Register' }
        $temporaryAdminId = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
        $temporaryAdminPassword = [Guid]::NewGuid().ToString('N')
        CreateMaster $admin 'accounts' @{
            'Input.Id'=$temporaryAdminId; 'Input.Name'='Smoke Administrator'; 'Input.First'=$temporaryAdminId
            'Input.Second'='VT01'; 'Input.Password'=$temporaryAdminPassword; 'Input.Active'='true'
        }
        $temporaryAdmin = Login $temporaryAdminId $temporaryAdminPassword
        $adminEdit = "/MasterData/Edit/${temporaryAdminId}?section=accounts"
        $adminForm = Request $temporaryAdmin $adminEdit
        $newAdminName = 'renamed-' + $temporaryAdminId
        $newAdminPassword = [Guid]::NewGuid().ToString('N')
        $adminChanged = Post $temporaryAdmin $adminEdit $adminForm @{
            'Input.Id'=$temporaryAdminId; 'Input.Name'='Smoke Administrator'; 'Input.First'=$newAdminName
            'Input.Second'='VT01'; 'Input.Password'=$newAdminPassword; 'Input.Active'='true'
        }
        if ($adminChanged.BaseResponse.ResponseUri.AbsolutePath -ne '/Account/Login') { throw 'Admin credential setup kept the old session.' }
        Login $newAdminName $newAdminPassword | Out-Null
        foreach ($fixture in @(
            @{Url=$adminEdit; Id=$temporaryAdminId; Name='Smoke Administrator'; Username=$newAdminName; Role='VT01'; Branch=''},
            @{Url=$lockUrl; Id=$userId; Name='Smoke Account'; Username=$userId; Role='VT05'; Branch=$branch}
        )) {
            $fixtureForm = Request $admin $fixture.Url
            Post $admin $fixture.Url $fixtureForm @{
                'Input.Id'=$fixture.Id; 'Input.Name'=$fixture.Name; 'Input.First'=$fixture.Username
                'Input.Second'=$fixture.Role; 'Input.Third'=$fixture.Branch; 'Input.Active'='false'
            } | Out-Null
        }
        'CORE-03 no anonymous registration, user-chosen administrator credentials and new login PASS'
        return
    }

    $branchId = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    $newWarehouse = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    CreateMaster $manager 'branches' @{
        'Input.Id'=$branchId; 'Input.Name'='Smoke Branch'; 'Input.First'='Smoke address'
        'Input.Second'=('09' + (Get-Random -Minimum 10000000 -Maximum 99999999)); 'Input.Third'=$newWarehouse; 'Input.Active'='true'
    }
    if ((SqlScalar "SELECT COUNT(*) FROM dbo.KHO_HANG WHERE MaChiNhanh='$branchId' AND MaKho='$newWarehouse';") -ne '1') {
        throw 'Branch does not have its warehouse.'
    }
    'CORE-04 branch and warehouse creation PASS'

    $newCategory = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    CreateMaster $manager 'categories' @{
        'Input.Id'=$newCategory; 'Input.Name'='Smoke Category'; 'Input.First'=$category; 'Input.Second'='Description'
    }
    'CORE-05 category creation PASS'

    $supplier = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    CreateMaster $reviewer 'suppliers' @{
        'Input.Id'=$supplier; 'Input.Name'='Smoke Supplier'; 'Input.First'='Smoke address'
        'Input.Second'=('09' + (Get-Random -Minimum 10000000 -Maximum 99999999))
    }
    'CORE-07 supplier creation by branch manager PASS'

    CreateMaster $manager 'products' @{
        'Input.Id'=$product; 'Input.Name'='Smoke Product'; 'Input.First'=$newCategory
        'Input.Second'='Unit'; 'Input.Amount'='20000'; 'Input.Active'='true'
    }
    'CORE-06 product creation PASS'

    $inbound = Request $source '/Warehouse/Receive'
    $inboundId = (Field $inbound 'DocumentId').Replace('-','')
    $draft = Post $source '/Warehouse/Receive' $inbound @{
        DocumentId=(Field $inbound 'DocumentId'); Warehouse=$sourceWarehouse; Supplier=$supplier; saveDraft='true'
        'Lines[0].Product'=$product; 'Lines[0].Quantity'=5; 'Lines[0].UnitCost'=1000
    }
    $editedDraft = Post $source "/Warehouse/EditLine/${inboundId}?kind=nhap" $draft @{
        product=$product; quantity=4; cost=1000
    }
    Post $source "/Warehouse/Confirm/${inboundId}?kind=nhap" $editedDraft @{} | Out-Null
    if ((SqlScalar "SELECT TrangThai FROM dbo.PHIEU_NHAP WHERE MaPhieuNhap='$inboundId';") -ne 'XAC_NHAN') {
        throw 'Receipt did not complete.'
    }
    if ((SqlScalar "SELECT SoLuongNhap FROM dbo.CHI_TIET_PHIEU_NHAP WHERE MaPhieuNhap='$inboundId';") -ne '4') {
        throw 'Edited draft amount was not applied.'
    }
    'CORE-09 draft and confirmation PASS'

    $outbound = Request $source '/Warehouse/Dispatch'
    $outboundId = (Field $outbound 'DocumentId').Replace('-','')
    $draftOut = Post $source '/Warehouse/Dispatch' $outbound @{
        DocumentId=(Field $outbound 'DocumentId'); Warehouse=$sourceWarehouse; Reason='Smoke dispatch'; saveDraft='true'
        'Lines[0].Product'=$product; 'Lines[0].Quantity'=1
    }
    Post $source "/Warehouse/Confirm/${outboundId}?kind=xuat" $draftOut @{} | Out-Null
    if ((SqlScalar "SELECT TrangThai FROM dbo.PHIEU_XUAT WHERE MaPhieuXuat='$outboundId';") -ne 'XAC_NHAN') {
        throw 'Dispatch did not complete.'
    }
    'CORE-10 draft and confirmation PASS'

    $transferForm = Request $source '/Transfers/Create'
    $transferId = (Field $transferForm 'Id').Replace('-','')
    $transfer = Post $source '/Transfers/Create' $transferForm @{
        Id=(Field $transferForm 'Id'); Source=$sourceWarehouse; Destination=$foreign[0]
        'Lines[0].Product'=$product; 'Lines[0].Quantity'=2
    }
    $receiverView = Request $destination "/Transfers/Details/$transferId"
    ExpectStatus 403 { Post $destination "/Transfers/Send/$transferId" $receiverView @{} }
    $editedTransfer = Post $source "/Transfers/EditLine/$transferId" $transfer @{ Product=$product; Quantity=3 }
    Post $source "/Transfers/Send/$transferId" $editedTransfer @{} | Out-Null
    $transit = Request $manager "/Inventory/InTransit?search=$product"
    if ($transit.Content -notmatch $product) { throw 'In-transit report did not contain the transferred product.' }
    $count = Request $destination "/Transfers/Details/$transferId"
    $line = Field $count 'counts[0].Id'
    Post $destination "/Transfers/Count/$transferId" $count @{ 'counts[0].Id'=$line; 'counts[0].Quantity'=2 } | Out-Null
    $resolve = Request $reviewer "/Transfers/Details/$transferId"
    Post $reviewer "/Transfers/Resolve/$transferId" $resolve @{ line=$line; actual=2; reason='Smoke shortage' } | Out-Null
    $receive = Request $destination "/Transfers/Details/$transferId"
    Post $destination "/Transfers/Receive/$transferId" $receive @{} | Out-Null
    $transferApi = (Request $destination "/api/transfers/$transferId").Content | ConvertFrom-Json
    if ($transferApi.document.trangThai -ne 'HOAN_TAT' -or $transferApi.lines[0].soLuongThatThoat -ne 1) {
        throw 'Transfer did not reconcile.'
    }
    'CORE-11/12/13 transfer lifecycle, shortage and API PASS'

    $customer = 'SMK' + [Guid]::NewGuid().ToString('N').Substring(0, 20)
    CreateMaster $seller 'customers' @{
        'Input.Id'=$customer; 'Input.Name'='Smoke Member'; 'Input.First'=('09' + (Get-Random -Minimum 10000000 -Maximum 99999999))
    }
    $sale = Request $seller '/Sales/Create'
    $saleId = (Field $sale 'Id').Replace('-','')
    $cart = @{ Id=(Field $sale 'Id'); Customer=$customer; Payment='CHUYEN_KHOAN'; Total=0
        'Lines[0].Product'=$product; 'Lines[0].Quantity'=1 }
    $quoted = (Post $seller '/api/sales/quote' $sale $cart).Content | ConvertFrom-Json
    $incompleteQuote = $cart.Clone()
    $incompleteQuote.Remove('Lines[0].Quantity')
    ExpectStatus 400 { Post $seller '/api/sales/quote' $sale $incompleteQuote }
    $cart['Total'] = $quoted.total
    $saleResult = Post $seller '/Sales/Create' $sale $cart
    if ($saleResult.BaseResponse.ResponseUri.AbsolutePath -notlike '/Sales/Details/*') {
        $validation = [regex]::Match($saleResult.Content, 'validation-summary-errors[\s\S]{0,1200}</ul>').Value
        throw "Checkout did not redirect to invoice details. $validation"
    }
    $invoice = (Request $seller "/api/invoices/$saleId").Content | ConvertFrom-Json
    ExpectStatus 404 { Request $branchSeller "/api/invoices/$saleId" }
    if ($invoice.document.soDiemThayDoi -ne 2 -or $invoice.document.soTienThanhToan -ne 20000) {
        throw 'Invoice did not complete with correct payment and points.'
    }
    Request $seller "/MasterData/Loyalty/$customer" | Out-Null
    'CORE-14/15/16 quote, checkout, invoice and loyalty browser endpoints PASS'
    $loyaltyReport = Request $reviewer '/Inventory/Loyalty'
    if ($loyaltyReport.Content -notmatch $invoice.document.maChiNhanh) { throw 'Member report did not include the permitted branch.' }
    'CORE-17/18 loyalty and transit report PASS'

    $sourceMovements = Request $source "/Inventory/Movements?search=$product"
    if ($sourceMovements.Content -notmatch $inboundId -or $sourceMovements.Content -match $saleId) {
        throw 'Warehouse ledger did not respect branch scope.'
    }
    'CORE-08 warehouse ledger branch scope PASS'
    foreach ($route in '/Inventory/Movements','/Inventory/Balance','/Inventory/TopSellers','/Reports/Revenue','/Inventory/Documents') {
        Request $manager $route | Out-Null
        "GET $route PASS"
    }
    $openApi = (Invoke-WebRequest "$baseUrl/swagger/v1/swagger.json" -UseBasicParsing).Content | ConvertFrom-Json
    if (!$openApi.paths.'/api/invoices/{id}' -or !$openApi.paths.'/api/sales/quote') { throw 'OpenAPI operations missing.' }
    'Swagger operations PASS'
    $profilePage = Request $admin '/Account/Profile'
    Post $admin '/Account/Logout' $profilePage @{} | Out-Null
    if ($admin.Cookies.GetCookies([uri]$baseUrl) | Where-Object Name -Like 'RetailCore.Auth*') { throw 'Logout kept an authentication cookie.' }
    'CORE-02 logout and cookie removal PASS'
} finally {
    if ($serverProcess -and !$serverProcess.HasExited) { Stop-Process -Id $serverProcess.Id }
    if (!$Compose) { Remove-Item Env:ConnectionStrings__IsolatedSmoke -ErrorAction SilentlyContinue }
}
