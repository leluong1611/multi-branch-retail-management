using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize(Roles = "VT02,VT03,VT05")]
[AutoValidateAntiforgeryToken]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class SalesController(RetailDbContext db, ILogger<SalesController> logger) : Controller
{
    private string Employee => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    public async Task<IActionResult> Index(string? search, DateOnly? from, DateOnly? to, int page, CancellationToken ct)
    {
        var query = Invoices();
        var zone = TimeSpan.FromHours(7);
        if (!ModelState.IsValid || from is { Year: < 1900 } || to is { Year: < 1900 } || from > to || to == DateOnly.MaxValue)
        {
            ModelState.AddModelError("", "Khoảng ngày không hợp lệ.");
            return View(Array.Empty<InvoiceRow>());
        }
        if (from.HasValue)
        {
            var start = new DateTimeOffset(from.Value.ToDateTime(TimeOnly.MinValue), zone);
            query = query.Where(row => row.ThoiGianLap >= start);
        }
        if (to.HasValue)
        {
            var end = new DateTimeOffset(to.Value.AddDays(1).ToDateTime(TimeOnly.MinValue), zone);
            query = query.Where(row => row.ThoiGianLap < end);
        }
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(row => row.MaHoaDon.Contains(search) || row.MaKhachHang == search);
        return View(await query.OrderByDescending(row => row.ThoiGianLap).ThenBy(row => row.MaHoaDon)
            .Skip((Math.Clamp(page, 1, 10000) - 1) * 25).Take(25 + 1).ToListAsync(ct));
    }

    [HttpGet, Authorize(Roles = "VT05")]
    public IActionResult Create() => View(new SaleInput { Id = Guid.NewGuid() });

    [HttpPost("/api/sales/quote"), Authorize(Roles = "VT05")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Quote([FromForm] SaleInput input, CancellationToken ct)
    {
        if (!ModelState.IsValid || input.Lines.Count is < 1 or > 50)
            return BadRequest();

        decimal total = 0;
        var quantities = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
        foreach (var line in input.Lines)
        {
            var product = line.Product.Trim();
            if (!quantities.TryAdd(product, line.Quantity))
                return BadRequest();
        }

        var codes = quantities.Keys.ToArray();
        var prices = await db.vw_DanhMucCongKhais
            .Where(row => codes.Contains(row.MaHangHoa))
            .Select(row => new { row.MaHangHoa, Price = (decimal?)row.GiaBan })
            .ToListAsync(ct);
        if (prices.Count != quantities.Count)
            return BadRequest();
        foreach (var row in prices)
        {
            if (row.Price is null || !quantities.TryGetValue(row.MaHangHoa, out var quantity))
                return BadRequest();
            total += row.Price.Value * quantity;
            if (total > 999999999999999999m)
                return BadRequest();
        }
        if (total <= 0)
            return BadRequest();
        return Ok(new { total = total.ToString("0", System.Globalization.CultureInfo.InvariantCulture) });
    }

    [HttpPost, Authorize(Roles = "VT05")]
    public async Task<IActionResult> Create(SaleInput input, CancellationToken ct)
    {
        if (input.Id == Guid.Empty || input.Lines.Count is < 1 or > 50)
            ModelState.AddModelError("", "Hóa đơn cần mã hợp lệ và từ 1 đến 50 dòng hàng.");
        if (input.Total <= 0 || decimal.Truncate(input.Total) != input.Total)
            ModelState.AddModelError("", "Tổng tiền phải là số nguyên dương.");
        if (!ModelState.IsValid)
            return View(input);

        var id = input.Id.ToString("N");
        var customer = string.IsNullOrWhiteSpace(input.Customer) ? null : input.Customer.Trim();
        var payment = input.Payment;
        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(ct);
            await db.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.sp_TaoHoaDon {id}, {Employee}, {customer}", ct);
            foreach (var line in input.Lines)
                await db.Database.ExecuteSqlInterpolatedAsync(
                    $"EXEC dbo.sp_ThemChiTietHoaDon {id}, {Employee}, {line.Product.Trim()}, {line.Quantity}", ct);
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"EXEC dbo.sp_ThanhToanHoaDon {id}, {Employee}, {payment}, {input.Total}", ct);
            await transaction.CommitAsync(ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51201)
                return Forbid();
            logger.LogWarning("Checkout rejected. SQL number: {Number}", error.Number);
            ModelState.AddModelError("", error.Number switch
            {
                51203 => "Có hàng hóa không còn kinh doanh.",
                51204 => "Tổng tiền đã thay đổi. Kiểm tra lại giá và xác nhận lại.",
                51205 => "Tồn kho không đủ để thanh toán.",
                2601 or 2627 => "Mã hóa đơn hoặc dòng hàng đã tồn tại.",
                547 => "Kiểm tra mã khách hàng và số lượng.",
                _ => "Không thể thanh toán. Kiểm tra mã hóa đơn trước khi thử lại."
            });
            return View(input);
        }
        return RedirectToAction(nameof(Details), new { id });
    }

    [HttpGet]
    public async Task<IActionResult> Details(string id, CancellationToken ct)
    {
        var result = await FindInvoiceAsync(id, ct);
        return result is null ? NotFound() : View(result);
    }

    [HttpGet("/api/invoices/{id}")]
    [ProducesResponseType(typeof(InvoiceDetail), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> InvoiceApi(string id, CancellationToken ct)
    {
        var result = await FindInvoiceAsync(id, ct);
        return result is null ? NotFound() : Ok(result);
    }

    private async Task<InvoiceDetail?> FindInvoiceAsync(string id, CancellationToken ct)
    {
        if (id is not { Length: > 0 and <= 32 })
            return null;
        var invoice = await Invoices().SingleOrDefaultAsync(row => row.MaHoaDon == id, ct);
        if (invoice is null)
            return null;
        var lines = await db.Database.SqlQuery<InvoiceLine>(
            $"SELECT * FROM dbo.fn_WebChiTietHoaDon({Employee}, {id})")
            .OrderBy(row => row.MaHangHoa).ToListAsync(ct);
        return new InvoiceDetail(invoice, lines);
    }

    private IQueryable<InvoiceRow> Invoices() =>
        db.Database.SqlQuery<InvoiceRow>($"SELECT * FROM dbo.fn_WebHoaDon({Employee})");
}
