using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class ReportsController(RetailDbContext database) : Controller
{
    private const int PageSize = 25;
    private const int MaxPage = 10_000;
    private const string OperationalRoles = "VT02,VT03,VT04,VT05";
    private const string ManagementRoles = "VT02,VT03";
    private static readonly CultureInfo Vietnamese = CultureInfo.GetCultureInfo("vi-VN");

    [HttpGet, Authorize(Roles = OperationalRoles)]
    public async Task<IActionResult> Catalog(string? search, int page, CancellationToken ct)
    {
        page = NormalizePage(page);
        var rows = await CatalogQuery(search).OrderBy(row => row.MaHangHoa)
            .Skip((page - 1) * PageSize).Take(PageSize + 1).ToListAsync(ct);

        return View("Table", new ReportPage("Danh mục hàng hóa",
            ["Mã hàng", "Tên hàng", "Danh mục", "Đơn vị", "Giá bán (₫)"],
            rows.Take(PageSize).Select(row => new[]
            {
                row.MaHangHoa, row.TenHangHoa, row.TenDanhMuc, row.DonViTinh, Money(row.GiaBan)
            }), search, page, HasNext(page, rows.Count)));
    }

    [HttpGet("/api/catalog"), Authorize(Roles = OperationalRoles)]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> CatalogApi(string? search, int page, CancellationToken ct)
    {
        page = NormalizePage(page);
        var rows = await CatalogQuery(search).OrderBy(row => row.MaHangHoa)
            .Skip((page - 1) * PageSize).Take(PageSize + 1)
            .Select(row => new { row.MaHangHoa, row.TenHangHoa, row.TenDanhMuc, row.DonViTinh, row.GiaBan })
            .ToListAsync(ct);
        return Ok(new { page, hasNext = HasNext(page, rows.Count), items = rows.Take(PageSize) });
    }

    [HttpGet, Authorize(Roles = OperationalRoles)]
    public async Task<IActionResult> Stock(string? search, int page, CancellationToken ct)
    {
        var branch = User.FindFirstValue("MaChiNhanh");
        var global = User.IsInRole("VT02");
        if (!global && string.IsNullOrWhiteSpace(branch))
            return Forbid();

        page = NormalizePage(page);
        search = NormalizeSearch(search);
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var query = database.vw_TonKhos
            .FromSqlInterpolated($"SELECT * FROM dbo.fn_WebTonKho({employee})").AsNoTracking();
        if (search is not null)
            query = query.Where(row => row.MaHangHoa.Contains(search) || row.TenHangHoa.Contains(search) ||
                row.MaKho == search || row.MaChiNhanh == search);

        var rows = await query.OrderBy(row => row.MaKho).ThenBy(row => row.MaHangHoa)
            .Skip((page - 1) * PageSize).Take(PageSize + 1).ToListAsync(ct);
        return View("Table", new ReportPage("Tồn kho",
            ["Chi nhánh", "Kho", "Mã hàng", "Tên hàng", "Số lượng tồn"],
            rows.Take(PageSize).Select(row => new[]
            {
                row.MaChiNhanh, row.MaKho, row.MaHangHoa, row.TenHangHoa, row.SoLuongTon.ToString(Vietnamese)
            }), search, page, HasNext(page, rows.Count)) { FilterLabel = "Mã kho, chi nhánh hoặc hàng hóa" });
    }

    [HttpGet, Authorize(Roles = ManagementRoles)]
    public async Task<IActionResult> Revenue(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        var branch = User.FindFirstValue("MaChiNhanh");
        var global = User.IsInRole("VT02");
        if (!global && string.IsNullOrWhiteSpace(branch))
            return Forbid();

        page = NormalizePage(page);
        search = NormalizeSearch(search);
        var today = DateOnly.FromDateTime(DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(7)).DateTime);
        to ??= today;
        from ??= to.Value.AddDays(-Math.Min(29, to.Value.DayNumber));
        string[] columns = ["Ngày", "Chi nhánh", "Hóa đơn hoàn tất", "Doanh thu (₫)"];
        if (!ModelState.IsValid || from > to || from.Value.Year < 1900)
        {
            ModelState.AddModelError("", "Khoảng ngày không hợp lệ.");
            return View("Table", new ReportPage("Doanh thu theo ngày", columns, [], search, page, false)
                { From = from, To = to, FilterLabel = "Mã chi nhánh" });
        }
        var query = database.vw_DoanhThuNgays.AsNoTracking();
        query = query.Where(row => row.Ngay >= from && row.Ngay <= to);
        if (!global)
            query = query.Where(row => row.MaChiNhanh == branch);
        if (search is not null)
            query = query.Where(row => row.MaChiNhanh.Contains(search));

        var rows = await query.OrderByDescending(row => row.Ngay).ThenBy(row => row.MaChiNhanh)
            .Skip((page - 1) * PageSize).Take(PageSize + 1).ToListAsync(ct);
        return View("Table", new ReportPage("Doanh thu theo ngày", columns,
            rows.Take(PageSize).Select(row => new[]
            {
                row.Ngay?.ToString("dd/MM/yyyy", Vietnamese) ?? "—", row.MaChiNhanh,
                row.SoHoaDon?.ToString("N0", Vietnamese) ?? "—", Money(row.DoanhThu)
            }), search, page, HasNext(page, rows.Count))
            { From = from, To = to, FilterLabel = "Mã chi nhánh" });
    }

    [HttpGet, Authorize(Roles = "VT02")]
    public async Task<IActionResult> PriceHistory(string? product, DateTime? localTime, CancellationToken ct)
    {
        decimal? price = null;
        if (product is not null && localTime.HasValue && ModelState.IsValid)
        {
            product = product.Trim();
            if (product.Length is < 1 or > 32 || localTime.Value.Year < 1900)
            {
                ModelState.AddModelError(string.Empty, "Mã hàng hoặc thời điểm không hợp lệ.");
            }
            else
            {
                var local = DateTime.SpecifyKind(localTime.Value, DateTimeKind.Unspecified);
                var utc = new DateTimeOffset(local, TimeSpan.FromHours(7)).UtcDateTime;
                price = await database.Database.SqlQuery<decimal>(
                    $"SELECT GiaBan AS Value FROM dbo.fn_GiaTaiThoiDiem({product}, {utc})")
                    .Select(value => (decimal?)value).SingleOrDefaultAsync(ct);
                var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
                var versions = await database.Database.SqlQuery<PriceVersion>(
                    $"SELECT * FROM dbo.fn_WebGiaGanNhat({employee}, {product})")
                    .OrderByDescending(version => version.FromUtc).Take(12).ToListAsync(ct);
                ViewData["PricePoints"] = versions.AsEnumerable().Reverse().Select(version =>
                    new DashboardPoint(version.FromUtc.AddHours(7).ToString("dd/MM/yy HH:mm"), version.Price)).ToArray();
            }
        }
        ViewData["Price"] = price.HasValue ? Money(price) : null;
        return View((product, localTime));
    }

    private IQueryable<Models.Entities.vw_DanhMucCongKhai> CatalogQuery(string? search)
    {
        search = NormalizeSearch(search);
        var query = database.vw_DanhMucCongKhais.AsNoTracking();
        return search is null ? query : query.Where(row => row.MaHangHoa.Contains(search) ||
            row.TenHangHoa.Contains(search) || row.TenDanhMuc.Contains(search));
    }

    private static string? NormalizeSearch(string? search) =>
        string.IsNullOrWhiteSpace(search) ? null : search.Trim()[..Math.Min(search.Trim().Length, 100)];

    private static int NormalizePage(int page) => Math.Clamp(page, 1, MaxPage);

    private static bool HasNext(int page, int count) => page < MaxPage && count > PageSize;

    private static string Money(decimal? amount) => amount?.ToString("N0", Vietnamese) ?? "—";
}

