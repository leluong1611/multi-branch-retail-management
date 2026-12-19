using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Retail.Web.Models;
using Retail.Web.Data;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Services;

namespace Retail.Web.Controllers;

[Authorize]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class AccountController(AuthService authService, ILogger<AccountController> logger) : Controller
{
    [HttpGet]
    public async Task<IActionResult> Index([FromServices] RetailDbContext retailContext, CancellationToken ct)
    {
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        int? catalogCount = null;
        int? accounts = null;
        int? transfers = null;
        int? sales = null;
        var branch = User.FindFirstValue("MaChiNhanh");
        var calendar = DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(7));
        var start = new DateTimeOffset(calendar.Date, calendar.Offset);
        var weekStart = start.AddDays(-6);
        string? branchName = null;
        long? stock = null;
        decimal? revenue = null;
        string chartTitle;
        IReadOnlyList<DashboardPoint> points;
        if (User.IsInRole("VT02") || User.IsInRole("VT03") || User.IsInRole("VT04") || User.IsInRole("VT05"))
            catalogCount = await retailContext.vw_DanhMucCongKhais.CountAsync(ct);
        if (User.IsInRole("VT01"))
            accounts = await retailContext.Database.SqlQuery<int>(
                $"SELECT COUNT(*) AS Value FROM dbo.fn_WebDanhSach({employee}, 'accounts') WHERE Active=1").SingleAsync(ct);
        if (User.IsInRole("VT02") || User.IsInRole("VT03") || User.IsInRole("VT04"))
            transfers = await retailContext.Database.SqlQuery<int>(
                $"SELECT COUNT(*) AS Value FROM dbo.fn_WebChuyenKho({employee}) WHERE TrangThai IN ('DANG_CHUYEN','CHO_XU_LY')")
                .SingleAsync(ct);
        if (User.IsInRole("VT02") || User.IsInRole("VT03") || User.IsInRole("VT05"))
        {
            sales = await retailContext.Database.SqlQuery<int>(
                $"SELECT COUNT(*) AS Value FROM dbo.fn_WebHoaDon({employee}) WHERE TrangThai='HOAN_TAT' AND ThoiGianLap>={start}")
                .SingleAsync(ct);
        }
        if (branch is not null)
            branchName = await retailContext.Database.SqlQuery<UiOption>($"SELECT * FROM dbo.fn_WebUiOptions({employee}, 'branches', NULL)")
                .Where(option => option.Code == branch).Select(option => option.Name).SingleOrDefaultAsync(ct);
        if (User.IsInRole("VT01"))
        {
            chartTitle = "Tài khoản hoạt động theo vai trò";
            var roles = await retailContext.Database.SqlQuery<MasterRow>(
                    $"SELECT * FROM dbo.fn_WebDanhSach({employee}, 'accounts')")
                .Where(row => row.Active == true).GroupBy(row => row.SecondField)
                .Select(group => new { Role = group.Key, Count = group.Count() }).OrderBy(row => row.Role).ToListAsync(ct);
            points = roles.Select(row => new DashboardPoint(RetailUi.Role(row.Role), row.Count)).ToArray();
        }
        else if (User.IsInRole("VT04"))
        {
            chartTitle = "Biến động kho theo nghiệp vụ · 7 ngày";
            stock = await retailContext.vw_TonKhos.FromSqlInterpolated($"SELECT * FROM dbo.fn_WebTonKho({employee})")
                .SumAsync(row => (long)row.SoLuongTon, ct);
            var groups = await retailContext.Database.SqlQuery<MovementRow>($"SELECT * FROM dbo.fn_WebBienDong({employee})")
                .Where(row => row.ThoiGianBienDong >= weekStart).GroupBy(row => row.LoaiBienDong)
                .Select(group => new { Code = group.Key, Count = group.Count() }).OrderByDescending(row => row.Count).ToListAsync(ct);
            points = groups.Select(row => new DashboardPoint(RetailUi.Status(row.Code), row.Count)).ToArray();
        }
        else if (User.IsInRole("VT05"))
        {
            chartTitle = "Hóa đơn hoàn tất theo phương thức · hôm nay";
            var methods = await retailContext.Database.SqlQuery<InvoiceRow>($"SELECT * FROM dbo.fn_WebHoaDon({employee})")
                .Where(row => row.TrangThai == "HOAN_TAT" && row.ThoiGianLap >= start)
                .GroupBy(row => row.PhuongThucThanhToan)
                .Select(group => new { Code = group.Key, Count = group.Count(), Total = group.Sum(row => row.SoTienThanhToan ?? 0) })
                .ToListAsync(ct);
            revenue = methods.Sum(row => row.Total);
            points = methods.Select(row => new DashboardPoint(RetailUi.Status(row.Code), row.Count)).ToArray();
        }
        else
        {
            chartTitle = "Doanh thu theo ngày · 7 ngày (₫)";
            var from = DateOnly.FromDateTime(weekStart.Date);
            var today = DateOnly.FromDateTime(start.Date);
            var daily = retailContext.vw_DoanhThuNgays.AsNoTracking().Where(row => row.Ngay >= from && row.Ngay <= today);
            if (!User.IsInRole("VT02"))
                daily = daily.Where(row => row.MaChiNhanh == branch);
            var totals = await daily.GroupBy(row => row.Ngay).Select(group => new { Day = group.Key, Total = group.Sum(row => row.DoanhThu ?? 0) })
                .OrderBy(row => row.Day).ToListAsync(ct);
            revenue = totals.Where(row => row.Day == today).Sum(row => row.Total);
            points = totals.Select(row => new DashboardPoint(row.Day?.ToString("dd/MM") ?? "—", row.Total)).ToArray();
        }
        return View(new DashboardView(catalogCount, accounts, transfers, sales)
        {
            BranchName = branchName, StockUnits = stock, RevenueToday = revenue, ChartTitle = chartTitle, Points = points
        });
    }

    [HttpGet]
    public IActionResult Profile() => View();

    [HttpGet]
    public IActionResult ChangePassword() => View();

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> ChangePassword(ChangePasswordInput input, CancellationToken ct)
    {
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var stamp = User.FindFirstValue("CredentialStamp");
        var username = User.Identity?.Name;
        if (employee is null || stamp is null || username is null)
            return Challenge();

        if (!AuthService.MeetsPasswordPolicy(input.NewPassword))
            ModelState.AddModelError(nameof(input.NewPassword), AuthService.PasswordPolicyMessage);
        else if (input.NewPassword == input.CurrentPassword)
            ModelState.AddModelError(nameof(input.NewPassword), "Chọn mật khẩu khác mật khẩu hiện tại.");
        if (!ModelState.IsValid)
            return View();

        try
        {
            if (!await authService.ChangePasswordAsync(username, employee, stamp, input.CurrentPassword, input.NewPassword, ct))
            {
                ModelState.AddModelError(string.Empty, "Mật khẩu hiện tại không đúng hoặc phiên đã thay đổi.");
                return View();
            }
        }
        catch (SqlException error)
        {
            logger.LogWarning("Password change failed. SQL number: {Number}", error.Number);
            ModelState.AddModelError(string.Empty, "Chưa thể đổi mật khẩu. Vui lòng thử lại.");
            return View();
        }

        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        TempData["CredentialUpdated"] = "Đã đổi mật khẩu. Hãy đăng nhập lại bằng mật khẩu mới.";
        return RedirectToAction(nameof(Login));
    }

    [AllowAnonymous, HttpGet]
    public IActionResult Login(string? returnUrl = null)
    {
        if (User.Identity?.IsAuthenticated == true) return RedirectToAction(nameof(Index));
        ViewData["ReturnUrl"] = Url.IsLocalUrl(returnUrl) ? returnUrl : null;
        return View(new LoginViewModel());
    }

    [AllowAnonymous, HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Login(LoginViewModel model, string? returnUrl, CancellationToken ct)
    {
        ViewData["ReturnUrl"] = Url.IsLocalUrl(returnUrl) ? returnUrl : null;
        if (!ModelState.IsValid) return View(model);
        LoginAccount? account;
        try
        {
            account = await authService.AuthenticateAsync(model.TenDangNhap, model.MatKhau, ct);
        }
        catch (Exception ex) when (ex is SqlException or InvalidOperationException)
        {
            logger.LogError("Login database/configuration failure. Type: {ErrorType}; SQL number: {SqlNumber}",
                ex.GetType().Name, (ex as SqlException)?.Number);
            ModelState.AddModelError(string.Empty, "Không thể kết nối dịch vụ đăng nhập. Vui lòng kiểm tra cấu hình SQL Server.");
            model.MatKhau = string.Empty;
            ModelState.Remove(nameof(model.MatKhau));
            return View(model);
        }
        if (account is null)
        {
            ModelState.AddModelError(string.Empty, "Tên đăng nhập hoặc mật khẩu không đúng, hoặc tài khoản không được phép đăng nhập.");
            model.MatKhau = string.Empty;
            ModelState.Remove(nameof(model.MatKhau));
            return View(model);
        }
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, account.MaNhanVien),
            new(ClaimTypes.Name, account.TenDangNhap),
            new(ClaimTypes.Role, account.MaVaiTro),
            new("FullName", account.HoTen),
            new("CredentialStamp", account.CredentialStamp)
        };
        if (account.MaChiNhanh is not null) claims.Add(new Claim("MaChiNhanh", account.MaChiNhanh));
        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(identity), new AuthenticationProperties { IsPersistent = false });
        return Url.IsLocalUrl(returnUrl) ? LocalRedirect(returnUrl!) : RedirectToAction(nameof(Index));
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToAction(nameof(Login));
    }

    [AllowAnonymous, HttpGet]
    public IActionResult AccessDenied()
    {
        Response.StatusCode = StatusCodes.Status403Forbidden;
        return View();
    }
}

