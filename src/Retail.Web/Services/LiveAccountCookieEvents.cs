using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Data;

namespace Retail.Web.Services;

public sealed class LiveAccountCookieEvents(RetailDbContext db, ILogger<LiveAccountCookieEvents> logger)
    : CookieAuthenticationEvents
{
    public override async Task ValidatePrincipal(CookieValidatePrincipalContext context)
    {
        var principal = context.Principal;
        var employee = principal?.FindFirstValue(ClaimTypes.NameIdentifier);
        if (principal is null || employee is null)
        {
            context.RejectPrincipal();
            return;
        }

        LiveAccount? account;
        try
        {
            account = await db.Database.SqlQuery<LiveAccount>($"SELECT * FROM dbo.fn_WebPhien({employee})")
                .SingleOrDefaultAsync(context.HttpContext.RequestAborted);
        }
        catch (SqlException error)
        {
            logger.LogWarning("Session validation unavailable. SQL number: {Number}", error.Number);
            context.RejectPrincipal();
            return;
        }

        if (account is not null &&
            account.MaVaiTro == principal.FindFirstValue(ClaimTypes.Role) &&
            account.MaChiNhanh == principal.FindFirstValue("MaChiNhanh") &&
            account.TenDangNhap == principal.Identity?.Name &&
            account.CredentialStamp == principal.FindFirstValue("CredentialStamp"))
            return;

        context.RejectPrincipal();
        await context.HttpContext.SignOutAsync(context.Scheme.Name);
    }

    public override Task RedirectToLogin(RedirectContext<CookieAuthenticationOptions> context) =>
        RedirectApiOrBrowser(context, StatusCodes.Status401Unauthorized);

    public override Task RedirectToAccessDenied(RedirectContext<CookieAuthenticationOptions> context) =>
        RedirectApiOrBrowser(context, StatusCodes.Status403Forbidden);

    private static Task RedirectApiOrBrowser(RedirectContext<CookieAuthenticationOptions> context, int status)
    {
        if (context.Request.Path.StartsWithSegments("/api"))
            context.Response.StatusCode = status;
        else
            context.Response.Redirect(context.RedirectUri);
        return Task.CompletedTask;
    }

    private sealed record LiveAccount(string MaVaiTro, string? MaChiNhanh, string TenDangNhap, string CredentialStamp);
}
