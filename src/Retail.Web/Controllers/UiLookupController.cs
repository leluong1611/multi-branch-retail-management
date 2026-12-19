using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;
using Retail.Web.Models;

namespace Retail.Web.Controllers;

[Authorize]
[ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class UiLookupController(RetailDbContext database) : Controller
{
    [HttpGet("/api/ui/options/{kind}")]
    [ProducesResponseType(typeof(List<UiOption>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Options(string kind, string? search, string? warehouse, CancellationToken ct)
    {
        var roles = kind switch
        {
            "warehouses" or "destinations" => new[] { "VT04" },
            "products" or "categories" => ["VT02", "VT03", "VT04", "VT05"],
            "pos" => ["VT05"],
            "suppliers" => ["VT02", "VT03", "VT04"],
            "customers" => ["VT02", "VT03", "VT05"],
            "branches" => ["VT01", "VT02", "VT03", "VT04", "VT05"],
            _ => Array.Empty<string>()
        };
        if (roles.Length == 0)
            return NotFound();
        if (!roles.Any(User.IsInRole))
            return Forbid();
        var user = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (search?.Length > 100 || warehouse?.Length > 32)
            return BadRequest();
        search = search?.Trim();
        var query = database.Database.SqlQuery<UiOption>($"SELECT * FROM dbo.fn_WebUiOptions({user}, {kind}, {warehouse})");
        if (!string.IsNullOrEmpty(search))
            query = query.Where(option => option.Code.Contains(search) || option.Name.Contains(search) ||
                option.Detail != null && option.Detail.Contains(search));
        return Ok(await query.OrderBy(option => option.Code).Take(24).ToListAsync(ct));
    }
}
