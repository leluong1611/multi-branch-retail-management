using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize(Roles = "VT04")]
[AutoValidateAntiforgeryToken]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class WarehouseController(RetailDbContext database, ILogger<WarehouseController> logger) : Controller
{
    [HttpGet]
    public IActionResult Receive() => Document(true, new WarehouseDocumentInput { DocumentId = Guid.NewGuid() });

    [HttpGet]
    public IActionResult Dispatch() => Document(false, new WarehouseDocumentInput { DocumentId = Guid.NewGuid() });

    [HttpPost]
    public Task<IActionResult> Receive(WarehouseDocumentInput input, bool saveDraft, CancellationToken ct) =>
        CommitAsync(true, input, saveDraft, ct);

    [HttpPost]
    public Task<IActionResult> Dispatch(WarehouseDocumentInput input, bool saveDraft, CancellationToken ct) =>
        CommitAsync(false, input, saveDraft, ct);

    private async Task<IActionResult> CommitAsync(bool inbound, WarehouseDocumentInput input, bool saveDraft, CancellationToken ct)
    {
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrWhiteSpace(employee) || string.IsNullOrWhiteSpace(User.FindFirstValue("MaChiNhanh")))
            return Forbid();

        if (input.DocumentId == Guid.Empty)
            ModelState.AddModelError(string.Empty, "Mã phiếu không hợp lệ. Mở lại trang để lập phiếu.");
        if (input.Lines.Count is < 1 or > 50)
            ModelState.AddModelError(string.Empty, "Phiếu cần có từ 1 đến 50 dòng hàng.");
        if (inbound && string.IsNullOrWhiteSpace(input.Supplier))
            ModelState.AddModelError(nameof(input.Supplier), "Nhập mã nhà cung cấp.");
        if (inbound && input.Lines.Any(line => line.UnitCost is null || decimal.Truncate(line.UnitCost.Value) != line.UnitCost))
            ModelState.AddModelError(string.Empty, "Đơn giá nhập phải là số nguyên.");
        if (!inbound && string.IsNullOrWhiteSpace(input.Reason))
            ModelState.AddModelError(nameof(input.Reason), "Nhập lý do xuất kho.");
        if (!ModelState.IsValid)
            return Document(inbound, input);

        var id = input.DocumentId.ToString("N");
        try
        {
            await using var transaction = await database.Database.BeginTransactionAsync(ct);
            if (inbound)
            {
                await database.Database.ExecuteSqlInterpolatedAsync(
                    $"EXEC dbo.sp_TaoPhieuNhap {id}, {input.Warehouse.Trim()}, {employee}, {input.Supplier!.Trim()}", ct);
                foreach (var line in input.Lines)
                    await database.Database.ExecuteSqlInterpolatedAsync(
                        $"EXEC dbo.sp_ThemChiTietPhieuNhap {id}, {employee}, {line.Product.Trim()}, {line.Quantity}, {line.UnitCost}", ct);
                if (!saveDraft)
                    await database.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.sp_XacNhanPhieuNhap {id}, {employee}", ct);
            }
            else
            {
                await database.Database.ExecuteSqlInterpolatedAsync(
                    $"EXEC dbo.sp_TaoPhieuXuat {id}, {input.Warehouse.Trim()}, {employee}, {input.Reason!.Trim()}", ct);
                foreach (var line in input.Lines)
                    await database.Database.ExecuteSqlInterpolatedAsync(
                        $"EXEC dbo.sp_ThemChiTietPhieuXuat {id}, {employee}, {line.Product.Trim()}, {line.Quantity}", ct);
                if (!saveDraft)
                    await database.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.sp_XacNhanPhieuXuat {id}, {employee}", ct);
            }

            await transaction.CommitAsync(ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51001)
                return Forbid();
            logger.LogWarning("Warehouse document rejected. SQL number: {SqlNumber}", error.Number);
            ModelState.AddModelError(string.Empty, error.Number switch
            {
                51002 => "Phiếu không ở trạng thái nháp.",
                51003 => "Mặt hàng không tồn tại hoặc đã ngừng hoạt động.",
                51005 => "Số lượng không hợp lệ hoặc tồn kho không đủ.",
                2601 or 2627 => "Phiếu hoặc dòng hàng đã tồn tại. Kiểm tra mã phiếu trước khi lập lại.",
                547 => "Kiểm tra mã kho, mã nhà cung cấp và số lượng.",
                _ => "Không thể xác nhận phiếu. Kiểm tra trạng thái trước khi gửi lại."
            });
            return Document(inbound, input);
        }

        if (saveDraft)
            return RedirectToAction("Document", "Inventory", new { kind = inbound ? "nhap" : "xuat", id });

        TempData["WarehouseSuccess"] = $"Đã xác nhận phiếu {id}.";
        return RedirectToAction(inbound ? nameof(Receive) : nameof(Dispatch));
    }

    [HttpPost]
    public async Task<IActionResult> Confirm(string kind, string id, CancellationToken ct)
    {
        if (kind is not ("nhap" or "xuat") || id is not { Length: > 0 and <= 32 })
            return NotFound();
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!await database.Database.SqlQuery<WarehouseRecord>(
                $"SELECT * FROM dbo.fn_WebPhieuKho({employee})")
            .AnyAsync(row => row.MaPhieu == id && row.Loai == kind, ct))
            return NotFound();

        try
        {
            if (kind == "nhap")
                await database.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.sp_XacNhanPhieuNhap {id}, {employee}", ct);
            else
                await database.Database.ExecuteSqlInterpolatedAsync($"EXEC dbo.sp_XacNhanPhieuXuat {id}, {employee}", ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51001)
                return Forbid();
            logger.LogWarning("Warehouse confirmation rejected. SQL number: {SqlNumber}", error.Number);
            TempData["WarehouseError"] = error.Number == 51005
                ? "Tồn kho không đủ hoặc số lượng vượt giới hạn."
                : "Không thể xác nhận phiếu ở trạng thái hiện tại.";
        }
        return RedirectToAction("Document", "Inventory", new { kind, id });
    }

    [HttpPost]
    public async Task<IActionResult> EditLine(string kind, string id, string? product, int quantity, decimal? cost, CancellationToken ct)
    {
        if (kind is not ("nhap" or "xuat") || id is not { Length: > 0 and <= 32 })
            return NotFound();
        var employee = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!await database.Database.SqlQuery<WarehouseRecord>($"SELECT * FROM dbo.fn_WebPhieuKho({employee})")
                .AnyAsync(row => row.MaPhieu == id && row.Loai == kind, ct))
            return NotFound();
        if (!ModelState.IsValid || product is null || product.Trim().Length is < 1 or > 32 || quantity < 1 ||
            (kind == "nhap" && (cost is null or < 0 or > 999999999999999999m || decimal.Truncate(cost.Value) != cost)))
        {
            TempData["WarehouseError"] = "Kiểm tra số lượng và giá nhập.";
            return RedirectToAction("Document", "Inventory", new { kind, id });
        }

        try
        {
            await database.Database.ExecuteSqlInterpolatedAsync(
                $"EXEC dbo.sp_WebSuaSoLuongNhapXuat {employee}, {kind}, {id}, {product.Trim()}, {quantity}, {cost}", ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51001)
                return Forbid();
            logger.LogWarning("Draft edit rejected. SQL number: {SqlNumber}", error.Number);
            TempData["WarehouseError"] = "Không thể sửa dòng hàng ở trạng thái hiện tại.";
        }
        return RedirectToAction("Document", "Inventory", new { kind, id });
    }

    private IActionResult Document(bool inbound, WarehouseDocumentInput input)
    {
        ViewData["Inbound"] = inbound;
        return View("Document", input);
    }
}

