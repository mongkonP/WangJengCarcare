using System.Globalization;
using System.Security.Claims;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Mvc;
using WangJengCarcare.Infrastructure.Extensions;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;
using WangJengCarcare.Web.Components;
using CarcareAuthenticationService = WangJengCarcare.Infrastructure.Services.AuthenticationService;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddHttpContextAccessor();
builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();
builder.Services.AddCascadingAuthenticationState();
builder.Services.AddAuthorization();
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.LoginPath = "/login";
        options.AccessDeniedPath = "/login?error=forbidden";
        options.Cookie.Name = "WangJengCarcare.Auth";
        options.Cookie.HttpOnly = true;
        options.Cookie.SameSite = SameSiteMode.Lax;
        options.Cookie.SecurePolicy = CookieSecurePolicy.Always;
        options.ExpireTimeSpan = TimeSpan.FromHours(8);
        options.SlidingExpiration = true;
    });
builder.Services.AddWangJengCarcareInfrastructure();

var app = builder.Build();

app.UseRouting();
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.UseAntiforgery();

app.MapPost("/account/login", SignInAsync).AllowAnonymous();
app.MapPost("/account/logout", SignOutAsync).RequireAuthorization();

app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();

static async Task<IResult> SignInAsync(
    [FromForm] LoginRequest request,
    HttpContext context,
    IAntiforgery antiforgery,
    IEntityService<UserRole, long> userRoles,
    IEntityService<Role, long> roles,
    CarcareAuthenticationService authenticationService,
    ILoggerFactory loggerFactory)
{
    try
    {
        await antiforgery.ValidateRequestAsync(context);
        var username = (request.Username ?? string.Empty).Trim();
        var user = authenticationService.Authenticate(username, request.Password ?? string.Empty);
        if (user is null)
        {
            return Results.Redirect("/login?error=invalid");
        }

        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, user.Id.ToString(CultureInfo.InvariantCulture)),
            new(ClaimTypes.Name, user.Username),
            new("DisplayName", user.FullName ?? user.Username)
        };
        var activeRoles = roles.GetAll()
            .Where(role => role.IsActive)
            .ToDictionary(role => role.Id);
        var assignedRoles = userRoles.GetAll()
            .Where(assignment => assignment.UserId == user.Id)
            .Select(assignment => activeRoles.TryGetValue(assignment.RoleId, out var role) ? role : null)
            .Where(role => role is not null)
            .Select(role => role!)
            .DistinctBy(role => role.Id)
            .ToList();
        claims.AddRange(assignedRoles
            .SelectMany(role => new[] { role.Code, role.Name })
            .Where(roleName => !string.IsNullOrWhiteSpace(roleName))
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .Select(roleName => new Claim(ClaimTypes.Role, roleName!)));
        if (assignedRoles.Count == 0)
        {
            claims.Add(new Claim(ClaimTypes.Role, "User"));
        }

        var principal = new ClaimsPrincipal(
            new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme));
        await context.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, principal);

        var returnUrl = IsLocalReturnUrl(request.ReturnUrl) ? request.ReturnUrl! : "/";
        return Results.LocalRedirect(returnUrl);
    }
    catch (Exception exception)
    {
        loggerFactory.CreateLogger("Authentication").LogError(exception, "Web login failed.");
        return Results.Redirect("/login?error=server");
    }
}

static async Task<IResult> SignOutAsync(HttpContext context, IAntiforgery antiforgery)
{
    try
    {
        await antiforgery.ValidateRequestAsync(context);
    }
    catch (AntiforgeryValidationException)
    {
        return Results.BadRequest();
    }

    await context.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
    return Results.Redirect("/login");
}

static bool IsLocalReturnUrl(string? returnUrl) =>
    !string.IsNullOrWhiteSpace(returnUrl) &&
    returnUrl.StartsWith("/", StringComparison.Ordinal) &&
    !returnUrl.StartsWith("//", StringComparison.Ordinal) &&
    !returnUrl.StartsWith("/\\", StringComparison.Ordinal);

sealed class LoginRequest
{
    public string Username { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    public string? ReturnUrl { get; set; }
}
