using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;
using Retail.Web.Services;

namespace Retail.Web.Controllers;

[Authorize]
[AutoValidateAntiforgeryToken]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class MasterDataController(RetailDbContext db, ILogger<MasterDataController> logger) : Controller
{
    private static readonly MasterSection[] Sections =
    [
        new("accounts", "Tài khoản", ["VT01"], ["VT01"], "Tên đăng nhập", "Vai trò", "Chi nhánh", null, true),
        new("branches", "Chi nhánh", ["VT02", "VT03"], ["VT02"], "Địa chỉ", "Điện thoại", "Mã kho", null, true),
        new("categories", "Danh mục", ["VT02", "VT03", "VT04", "VT05"], ["VT02"], "Danh mục cha", "Mô tả", null, null, false),
        new("products", "Hàng hóa", ["VT02", "VT03", "VT04", "VT05"], ["VT02"], "Danh mục", "Đơn vị", "Mã vạch", "Giá bán (₫)", true),
        new("suppliers", "Nhà cung cấp", ["VT02", "VT03", "VT04"], ["VT02", "VT03"], "Địa chỉ", "Điện thoại", "Người liên hệ", null, false),
        new("customers", "Khách hàng", ["VT02", "VT03", "VT05"], ["VT05"], "Điện thoại", null, null, "Điểm", false)
    ];

    private string Employee => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    [HttpGet]
    public async Task<IActionResult> Index(string section, string? search, string? state, int page, CancellationToken ct)
    {
        var definition = Find(section);
        if (definition is null)
            return NotFound();
        if (!Can(definition.Read))
            return Forbid();

        var query = Rows(section);
        if (definition.Status && state is "active" or "inactive")
            query = query.Where(row => row.Active == (state == "active"));
        search = search?.Trim();
        if (!string.IsNullOrEmpty(search))
            query = query.Where(row => row.Id.Contains(search) || row.Name.Contains(search) ||
                ((section == "customers" || section == "accounts") && row.FirstField != null && row.FirstField.Contains(search)));
        page = Math.Clamp(page, 1, 10000);
        var rows = await query.OrderBy(row => row.Id).Skip((page - 1) * 25).Take(26).ToListAsync(ct);
        var names = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        if (section == "accounts")
        {
            var branches = await db.Database.SqlQuery<AccountBranchOption>(
                $"SELECT * FROM dbo.fn_WebChiNhanhTaiKhoan({Employee})").ToListAsync(ct);
            foreach (var branch in branches)
                names.Add(branch.Id, branch.Name);
        }
        else if (section is "products" or "categories")
        {
            var categories = await Rows("categories").Select(row => new { row.Id, row.Name }).ToListAsync(ct);
            foreach (var category in categories)
                names.Add(category.Id, category.Name);
        }
        return View(new MasterList(definition, rows.Take(25).ToList(), Can(definition.Write))
        {
            ReferenceNames = names, HasNext = rows.Count > 25 && page < 10000
        });
    }

    [HttpGet]
    public async Task<IActionResult> Edit(string section, string? id, CancellationToken ct)
    {
        var definition = Find(section);
        if (definition is null)
            return NotFound();
        if (!Can(definition.Write))
            return Forbid();
        var input = new MasterInput();
        if (id is not null)
        {
            var row = await Rows(section).SingleOrDefaultAsync(item => item.Id == id, ct);
            if (row is null)
                return NotFound();
            input = new MasterInput
            {
                Id = row.Id,
                Name = row.Name,
                First = row.FirstField,
                Second = row.SecondField,
                Third = row.ThirdField,
                Amount = section == "products" ? row.Amount : null,
                Active = row.Active ?? true
            };
        }
        return View(await EditFormAsync(definition, input, id is null, ct));
    }

    [HttpPost]
    public async Task<IActionResult> Edit(string section, string? id, MasterInput input, CancellationToken ct)
    {
        var definition = Find(section);
        if (definition is null)
            return NotFound();
        if (!Can(definition.Write))
            return Forbid();
        var create = id is null;
        if (!create && !string.Equals(id, input.Id, StringComparison.Ordinal))
            return BadRequest();
        if (section == "products" && (input.Amount is null || decimal.Truncate(input.Amount.Value) != input.Amount))
            ModelState.AddModelError("Input.Amount", "Giá bán phải là số nguyên không âm.");
        if (section == "accounts")
        {
            if ((create || !string.IsNullOrEmpty(input.Password)) && !AuthService.MeetsPasswordPolicy(input.Password))
                ModelState.AddModelError("Input.Password", AuthService.PasswordPolicyMessage);
            if (string.IsNullOrWhiteSpace(input.First) || input.First.Trim().Length > 100)
                ModelState.AddModelError("Input.First", "Nhập tên đăng nhập từ 1 đến 100 ký tự.");
            if (input.Second is "VT03" or "VT04" or "VT05" && string.IsNullOrWhiteSpace(input.Third))
                ModelState.AddModelError("Input.Third", "Chọn chi nhánh cho vai trò này.");
            if (input.Second is "VT01" or "VT02" && !string.IsNullOrWhiteSpace(input.Third))
                ModelState.AddModelError("Input.Third", "Vai trò này phải để trống chi nhánh.");
        }
        if (!ModelState.IsValid)
            return View(await EditFormAsync(definition, input, create, ct));

        var hash = section == "accounts" && !string.IsNullOrEmpty(input.Password)
            ? BCrypt.Net.BCrypt.HashPassword(input.Password)
            : null;
        try
        {
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"EXEC dbo.sp_WebLuuDanhSach {Employee}, {section}, {create}, {input.Id.Trim()}, {input.Name.Trim()}, {Clean(input.First)}, {Clean(input.Second)}, {Clean(input.Third)}, {input.Amount}, {input.Active}, {hash}", ct);
        }
        catch (SqlException error)
        {
            if (error.Number == 51401)
                return Forbid();
            logger.LogWarning("Master data save rejected. SQL number: {Number}", error.Number);
            ModelState.AddModelError("", error.Number switch
            {
                2601 or 2627 => "Mã, tên đăng nhập hoặc điện thoại đã được sử dụng.",
                547 => "Kiểm tra dữ liệu liên quan và các điều kiện nghiệp vụ.",
                2628 or 8152 => "Có trường vượt quá độ dài cho phép.",
                51402 => "Kiểm tra các trường bắt buộc, vai trò và quan hệ giữa dữ liệu.",
                _ => "Không thể lưu bản ghi."
            });
            return View(await EditFormAsync(definition, input, create, ct));
        }

        if (section == "accounts" && !create && id == Employee &&
            (hash is not null || Clean(input.First) != User.Identity?.Name))
        {
            await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            TempData["CredentialUpdated"] = "Đã cập nhật thông tin quản trị. Hãy đăng nhập lại bằng thông tin mới.";
            return RedirectToAction("Login", "Account");
        }

        TempData["MasterSaved"] = "Đã lưu bản ghi.";
        return RedirectToAction(nameof(Index), new { section });
    }

    [HttpGet]
    public async Task<IActionResult> Loyalty(string id, CancellationToken ct)
    {
        if (!Can(["VT02", "VT03", "VT05"]))
            return Forbid();
        if (id is not { Length: > 0 and <= 32 })
            return NotFound();
        var customer = await Rows("customers").SingleOrDefaultAsync(row => row.Id == id, ct);
        if (customer is null)
            return NotFound();
        var points = await db.Database.SqlQuery<LoyaltyRow>($"SELECT * FROM dbo.fn_WebDiem({Employee}, {id})")
            .OrderByDescending(row => row.ThoiGian).Take(100).ToListAsync(ct);
        return View(new LoyaltyDetail(customer, points));
    }

    private IQueryable<MasterRow> Rows(string section) =>
        db.Database.SqlQuery<MasterRow>($"SELECT * FROM dbo.fn_WebDanhSach({Employee}, {section})");

    private async Task<MasterEdit> EditFormAsync(MasterSection definition, MasterInput input, bool create, CancellationToken ct)
    {
        var form = new MasterEdit(definition, input, create);
        if (definition.Key != "accounts")
            return form;

        input.Password = null;
        return form with
        {
            Branches = await db.Database.SqlQuery<AccountBranchOption>(
                $"SELECT * FROM dbo.fn_WebChiNhanhTaiKhoan({Employee})").OrderBy(branch => branch.Id).ToListAsync(ct)
        };
    }

    private static MasterSection? Find(string section) => Sections.SingleOrDefault(item => item.Key == section);

    private bool Can(string[] roles) => roles.Any(User.IsInRole);

    private static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}
