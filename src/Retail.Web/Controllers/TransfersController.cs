using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize(Roles = "VT02,VT03,VT04")]
[AutoValidateAntiforgeryToken]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class TransfersController(RetailDbContext db, ILogger<TransfersController> logger) : Controller
{
    private string Employee => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    public async Task<IActionResult> Index(string? search, int page, CancellationToken ct)
    {
        var query = Documents();
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(row => row.MaPhieuChuyen.Contains(search));
        return View(await query.OrderByDescending(row => row.ThoiGianLap).ThenBy(row => row.MaPhieuChuyen)
            .Skip((Math.Clamp(page, 1, 10000) - 1) * 25).Take(25 + 1).ToListAsync(ct));
    }

    [HttpGet, Authorize(Roles = "VT04")]
    public IActionResult Create() => View(new TransferInput { Id = Guid.NewGuid() });

    [HttpPost, Authorize(Roles = "VT04")]
    public async Task<IActionResult> Create(TransferInput input, CancellationToken ct)
    {
        if (input.Id == Guid.Empty || input.Lines.Count is < 1 or > 50)
            ModelState.AddModelError("", "Phiếu cần mã hợp lệ và từ 1 đến 50 dòng hàng.");
        if (!ModelState.IsValid)
            return View(input);

        var id = input.Id.ToString("N");
        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync(ct);
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"EXEC dbo.sp_TaoPhieuChuyen {id}, {Employee}, {input.Source.Trim()}, {input.Destination.Trim()}", ct);
            foreach (var line in input.Lines)
                await db.Database.ExecuteSqlInterpolatedAsync(
                    $"EXEC dbo.sp_ThemChiTietChuyen {id}, {Employee}, {line.Product.Trim()}, {line.Quantity}", ct);
            await transaction.CommitAsync(ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51001)
                return Forbid();
            ModelState.AddModelError("", Describe(error));
            return View(input);
        }

        return RedirectToAction(nameof(Details), new { id });
    }

    [HttpGet]
    public async Task<IActionResult> Details(string id, CancellationToken ct)
    {
        var result = await FindTransferAsync(id, ct);
        return result is null ? NotFound() : View(result);
    }

    [HttpGet("/api/transfers/{id}")]
    [ProducesResponseType(typeof(TransferDetail), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> TransferApi(string id, CancellationToken ct)
    {
        var result = await FindTransferAsync(id, ct);
        return result is null ? NotFound() : Ok(result);
    }

    private async Task<TransferDetail?> FindTransferAsync(string id, CancellationToken ct)
    {
        if (!ValidId(id))
            return null;
        var document = await Documents().SingleOrDefaultAsync(row => row.MaPhieuChuyen == id, ct);
        if (document is null)
            return null;

        var lines = await db.Database.SqlQuery<TransferLine>(
            $"SELECT * FROM dbo.fn_WebChiTietChuyen({Employee}, {id})")
            .OrderBy(line => line.MaChiTietChuyen).ToListAsync(ct);
        return new TransferDetail(document, lines);
    }

    [HttpPost, Authorize(Roles = "VT04")]
    public Task<IActionResult> AddLine(string id, TransactionLine input, CancellationToken ct)
    {
        if (!ModelState.IsValid)
            return Task.FromResult(InvalidInput(id));
        return RunAsync(id, $"EXEC dbo.sp_WebThemDongChuyen {Employee}, {id}, {input.Product.Trim()}, {input.Quantity}", ct);
    }

    [HttpPost, Authorize(Roles = "VT04")]
    public Task<IActionResult> EditLine(string id, TransactionLine input, CancellationToken ct)
    {
        if (!ModelState.IsValid)
            return Task.FromResult(InvalidInput(id));
        return RunAsync(id, $"EXEC dbo.sp_WebSuaDongChuyen {Employee}, {id}, {input.Product.Trim()}, {input.Quantity}", ct);
    }

    [HttpPost, Authorize(Roles = "VT04")]
    public Task<IActionResult> Send(string id, CancellationToken ct) =>
        RunAsync(id, $"EXEC dbo.sp_XuatChuyen {id}, {Employee}", ct);

    [HttpPost, Authorize(Roles = "VT04")]
    public Task<IActionResult> Receive(string id, CancellationToken ct) =>
        RunAsync(id, $"EXEC dbo.sp_NhanChuyen {id}, {Employee}", ct);

    [HttpPost, Authorize(Roles = "VT04")]
    public async Task<IActionResult> Count(string id, List<TransferCount> counts, CancellationToken ct)
    {
        if (!ValidId(id))
            return NotFound();
        if (!ModelState.IsValid || counts.Count is < 1 or > 50)
            return InvalidInput(id);

        var items = JsonSerializer.Serialize(counts.Select(row => new { id = row.Id, qty = row.Quantity }));
        return await RunAsync(id, $"EXEC dbo.sp_KiemDemChuyen {id}, {Employee}, {items}", ct);
    }

    [HttpPost, Authorize(Roles = "VT03")]
    public Task<IActionResult> Resolve(string id, long line, int? actual, string? reason, CancellationToken ct)
    {
        if (line <= 0 || actual is null or < 0 || string.IsNullOrWhiteSpace(reason) || reason.Length > 500)
            return Task.FromResult(InvalidInput(id));
        return RunAsync(id, $"EXEC dbo.sp_XuLyChenhLechChuyen {id}, {Employee}, {line}, {actual.Value}, {reason.Trim()}", ct);
    }

    private IQueryable<TransferRow> Documents() =>
        db.Database.SqlQuery<TransferRow>($"SELECT * FROM dbo.fn_WebChuyenKho({Employee})");

    private async Task<IActionResult> RunAsync(string id, FormattableString command, CancellationToken ct)
    {
        if (!ValidId(id) || !await Documents().AnyAsync(row => row.MaPhieuChuyen == id, ct))
            return NotFound();
        try
        {
            await db.Database.ExecuteSqlInterpolatedAsync(command, ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51001)
                return Forbid();
            TempData["TransactionError"] = Describe(error);
        }
        return RedirectToAction(nameof(Details), new { id });
    }

    private IActionResult InvalidInput(string id)
    {
        TempData["TransactionError"] = "Kiểm tra số lượng và lý do đã nhập.";
        return RedirectToAction(nameof(Details), new { id });
    }

    private static bool ValidId(string? id) => id is { Length: > 0 and <= 32 };

    private string Describe(SqlException error)
    {
        logger.LogWarning("Transfer rejected. SQL number: {Number}", error.Number);
        return error.Number switch
        {
            51002 => "Trạng thái phiếu đã thay đổi.",
            51003 => "Có hàng hóa ngừng kinh doanh hoặc không tồn tại.",
            51005 => "Tồn kho không đủ hoặc số lượng vượt giới hạn.",
            51006 => "Kiểm tra số lượng kiểm đếm và các chênh lệch chưa xử lý.",
            51007 => "Phiếu chuyển có thể chứa tối đa 50 dòng hàng.",
            547 or 2601 or 2627 => "Kiểm tra kho, mã phiếu và các dòng hàng trùng.",
            _ => "Không thể lưu thao tác chuyển kho."
        };
    }
}
