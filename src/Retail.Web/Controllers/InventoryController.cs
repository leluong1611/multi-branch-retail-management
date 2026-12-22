using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize(Roles = "VT02,VT03,VT04")]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class InventoryController(RetailDbContext db) : Controller
{
    private const int PageSize = 25;
    private static readonly TimeSpan Vietnam = TimeSpan.FromHours(7);
    private static readonly CultureInfo Culture = CultureInfo.GetCultureInfo("vi-VN");
    private string Employee => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    public async Task<IActionResult> Movements(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        var query = db.Database.SqlQuery<MovementRow>($"SELECT * FROM dbo.fn_WebBienDong({Employee})");
        var range = DateRange(from, to);
        if (range is null)
            return Table("Lịch sử kho", ["Kho", "Hàng", "Loại", "Số lượng", "Thời gian", "Chứng từ"], [], search, page, from, to, "Mã kho hoặc mã hàng");

        query = query.Where(row => row.ThoiGianBienDong >= range.Value.Start && row.ThoiGianBienDong < range.Value.End);
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(row => row.MaKho == search || row.MaHangHoa == search || row.MaChungTu == search);
        var rows = await query.OrderByDescending(row => row.ThoiGianBienDong).ThenByDescending(row => row.MaBienDong)
            .Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct);
        return Table("Lịch sử kho", ["Kho", "Hàng", "Loại", "Số lượng", "Thời gian", "Chứng từ"],
            rows.Select(row => new[] { row.MaKho, row.MaHangHoa, RetailUi.Status(row.LoaiBienDong), row.SoLuongBienDong.ToString(Culture),
                row.ThoiGianBienDong.ToOffset(Vietnam).ToString("dd/MM/yyyy HH:mm", Culture), row.MaChungTu ?? "" }).ToList(),
            search, page, from, to, "Mã kho, mã hàng hoặc mã chứng từ");
    }

    [HttpGet, Authorize(Roles = "VT02,VT03")]
    public async Task<IActionResult> Balance(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        string[] columns = ["Chi nhánh", "Kho", "Mã hàng", "Hàng hóa", "Đầu kỳ", "Nhập", "Xuất", "Cuối kỳ"];
        var range = DateRange(from, to);
        if (range is null)
            return Table("Nhập xuất tồn", columns, [], search, page, from, to, "Mã kho");
        search = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
        var rows = await db.Database.SqlQuery<InventoryBalanceRow>(
                $"SELECT * FROM dbo.fn_WebNhapXuatTon({Employee}, {range.Value.Start}, {range.Value.End}, {search})")
            .OrderBy(row => row.MaKho).ThenBy(row => row.MaHangHoa).Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct);
        return Table("Nhập xuất tồn", columns, rows.Select(row => new[] { row.MaChiNhanh, row.MaKho, row.MaHangHoa,
            row.TenHangHoa, row.DauKy.ToString("N0", Culture), row.Nhap.ToString("N0", Culture),
            row.Xuat.ToString("N0", Culture), row.CuoiKy.ToString("N0", Culture) }).ToList(),
            search, page, from, to, "Mã kho");
    }

    [HttpGet, Authorize(Roles = "VT02,VT03")]
    public async Task<IActionResult> TopSellers(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        string[] columns = ["Mã hàng", "Hàng hóa", "Số lượng đã bán", "Doanh thu (₫)"];
        var range = DateRange(from, to);
        if (range is null)
            return Table("Hàng bán chạy", columns, [], search, page, from, to, "Mã chi nhánh");
        search = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
        var rows = await db.Database.SqlQuery<TopSellerRow>(
                $"SELECT * FROM dbo.fn_WebHangBanChay({Employee}, {range.Value.Start}, {range.Value.End}, {search})")
            .OrderByDescending(row => row.SoLuong).ThenBy(row => row.MaHangHoa)
            .Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct);
        return Table("Hàng bán chạy", columns, rows.Select(row => new[] {row.MaHangHoa, row.TenHangHoa,
            row.SoLuong.ToString("N0", Culture), row.DoanhThu.ToString("N0", Culture) }).ToList(),
            search, page, from, to, "Mã chi nhánh");
    }

    [HttpGet]
    public async Task<IActionResult> Documents(string? search, int page, CancellationToken ct)
    {
        var query = Documents();
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(row => row.MaPhieu.Contains(search) || row.MaKho == search);
        return View(await query.OrderByDescending(row => row.ThoiGianLap).ThenBy(row => row.Loai).ThenBy(row => row.MaPhieu)
            .Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct));
    }

    [HttpGet, Authorize(Roles = "VT02,VT03")]
    public async Task<IActionResult> Loyalty(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        string[] columns = ["Chi nhánh", "Thành viên mua hàng", "Hóa đơn thành viên", "Điểm đã tích"];
        var range = DateRange(from, to);
        if (range is null)
            return Table("Báo cáo điểm thành viên", columns, [], search, page, from, to, "Mã chi nhánh");
        var query = db.Database.SqlQuery<LoyaltyReportRow>(
            $"SELECT * FROM dbo.fn_WebBaoCaoDiem({Employee}, {range.Value.Start}, {range.Value.End})");
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(row => row.MaChiNhanh == search.Trim());
        var rows = await query.OrderBy(row => row.MaChiNhanh).Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct);
        return Table("Báo cáo điểm thành viên", columns, rows.Select(row => new[]
        {
            row.MaChiNhanh, row.ThanhVien.ToString("N0", Culture), row.HoaDonThanhVien.ToString("N0", Culture),
            row.DiemDaTich.ToString("N0", Culture)
        }).ToList(), search, page, from, to, "Mã chi nhánh");
    }

    [HttpGet, Authorize(Roles = "VT02,VT03")]
    public async Task<IActionResult> InTransit(string? search, int page, CancellationToken ct)
    {
        var query = db.Database.SqlQuery<InTransitRow>($"SELECT * FROM dbo.fn_WebHangDangChuyen({Employee})");
        search = search?.Trim();
        if (!string.IsNullOrEmpty(search))
            query = query.Where(row => row.MaKhoNguon == search || row.MaKhoDich == search || row.MaHangHoa == search);
        var rows = await query.OrderBy(row => row.MaKhoNguon).ThenBy(row => row.MaKhoDich).ThenBy(row => row.MaHangHoa)
            .Skip(Offset(page)).Take(PageSize + 1).ToListAsync(ct);
        page = Math.Clamp(page, 1, 10000);
        return View("~/Views/Reports/Table.cshtml", new ReportPage("Hàng đang chuyển",
            ["Kho gửi", "Kho nhận", "Mã hàng", "Hàng hóa", "Số lượng đã gửi", "Số phiếu"],
            rows.Take(PageSize).Select(row => new[] { row.MaKhoNguon, row.MaKhoDich, row.MaHangHoa, row.TenHangHoa,
                row.SoLuong.ToString("N0", Culture), row.SoPhieu.ToString("N0", Culture) }),
            search, page, rows.Count > PageSize && page < 10000) { FilterLabel = "Mã kho hoặc mã hàng" });
    }

    [HttpGet]
    public async Task<IActionResult> Document(string kind, string id, CancellationToken ct)
    {
        if (kind is not ("nhap" or "xuat") || id is not { Length: > 0 and <= 32 })
            return NotFound();
        var document = await Documents().SingleOrDefaultAsync(row => row.Loai == kind && row.MaPhieu == id, ct);
        if (document is null)
            return NotFound();
        var lines = await db.Database.SqlQuery<WarehouseRecordLine>(
            $"SELECT * FROM dbo.fn_WebDongPhieuKho({Employee}, {kind}, {id})").OrderBy(row => row.MaHangHoa).ToListAsync(ct);
        return View(new WarehouseRecordDetail(document, lines));
    }

    private IQueryable<WarehouseRecord> Documents() =>
        db.Database.SqlQuery<WarehouseRecord>($"SELECT * FROM dbo.fn_WebPhieuKho({Employee})");

    private static int Offset(int page) => (Math.Clamp(page, 1, 10000) - 1) * PageSize;

    private IActionResult Table(string title, string[] columns, IReadOnlyList<string[]> rows,
        string? search, int page, DateOnly? from, DateOnly? to, string filter)
    {
        page = Math.Clamp(page, 1, 10000);
        var today = DateOnly.FromDateTime(DateTimeOffset.UtcNow.ToOffset(Vietnam).DateTime);
        return View("~/Views/Reports/Table.cshtml", new ReportPage(title, columns, rows.Take(PageSize),
            search, page, rows.Count > PageSize && page < 10000)
        {
            From = from ?? (to ?? today).AddDays(-Math.Min(29, (to ?? today).DayNumber)),
            To = to ?? today,
            FilterLabel = filter
        });
    }

    private (DateTimeOffset Start, DateTimeOffset End)? DateRange(DateOnly? from, DateOnly? to)
    {
        var today = DateOnly.FromDateTime(DateTimeOffset.UtcNow.ToOffset(Vietnam).DateTime);
        var end = to ?? today;
        var start = from ?? end.AddDays(-Math.Min(29, end.DayNumber));
        if (!ModelState.IsValid || start > end || start.Year < 1900 || end >= DateOnly.MaxValue)
        {
            ModelState.AddModelError("", "Khoảng ngày không hợp lệ.");
            return null;
        }
        return (new DateTimeOffset(start.ToDateTime(TimeOnly.MinValue), Vietnam),
            new DateTimeOffset(end.AddDays(1).ToDateTime(TimeOnly.MinValue), Vietnam));
    }
}
