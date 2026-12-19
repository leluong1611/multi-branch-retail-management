using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Retail.Web.Services;
using Retail.Web.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.DataProtection;

if (args is ["--provision-compose"])
{
    Environment.ExitCode = await ComposeDatabaseProvisioner.RunAsync();
    return;
}

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
var cookieScope = builder.Configuration["BrowserCookieScope"];
var keyDirectory = builder.Configuration["DataProtectionKeyDirectory"];
if (!string.IsNullOrWhiteSpace(keyDirectory))
{
    builder.Services.AddDataProtection()
        .PersistKeysToFileSystem(new DirectoryInfo(keyDirectory))
        .SetApplicationName($"RetailCore.{cookieScope ?? "default"}");
}
else if (builder.Environment.IsDevelopment() && builder.Configuration.GetValue<bool>("UseEphemeralSessionKeys"))
    builder.Services.AddDataProtection().UseEphemeralDataProtectionProvider();
if (!string.IsNullOrWhiteSpace(cookieScope))
{
    builder.Services.AddAntiforgery(options => options.Cookie.Name = $"RetailCore.Csrf.{cookieScope}");
}
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<LiveAccountCookieEvents>();
builder.Services.AddSingleton<RuntimeDatabase>();
builder.Services.AddDbContext<RetailDbContext>((services, options) =>
    options.UseSqlServer(services.GetRequiredService<RuntimeDatabase>().ConnectionString,
        sql => sql.CommandTimeout(15)));
builder.Services.AddHealthChecks().AddCheck<DatabaseHealthCheck>("sqlserver");
builder.Services.AddSwaggerGen();
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/Account/Login";
        options.AccessDeniedPath = "/Account/AccessDenied";
        options.Cookie.Name = string.IsNullOrWhiteSpace(cookieScope) ? "RetailCore.Auth" : $"RetailCore.Auth.{cookieScope}";
        options.Cookie.HttpOnly = true;
        options.Cookie.SameSite = SameSiteMode.Lax;
        options.Cookie.SecurePolicy = builder.Environment.IsDevelopment()
            ? CookieSecurePolicy.SameAsRequest : CookieSecurePolicy.Always;
        options.ExpireTimeSpan = TimeSpan.FromMinutes(30);
        options.SlidingExpiration = true;
        options.EventsType = typeof(LiveAccountCookieEvents);
    });
builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy = new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build();
});

var app = builder.Build();
app.UseExceptionHandler("/Home/Error");
if (!app.Environment.IsDevelopment())
{
    app.UseHsts();
    app.UseHttpsRedirection();
}
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapHealthChecks("/health/ready").AllowAnonymous();
app.MapControllers();
app.MapStaticAssets().AllowAnonymous();
app.MapControllerRoute(name: "default", pattern: "{controller=Account}/{action=Index}/{id?}")
    .WithStaticAssets();
app.Run();


