using System.Security.Claims;
using Microsoft.AspNetCore.Authentication.JwtBearer; // dotnet add package Microsoft.AspNetCore.Authentication.JwtBearer --version 10.0.9
using Microsoft.AspNetCore.Authorization;
using Microsoft.IdentityModel.Tokens; // dotnet add package Microsoft.IdentityModel.Tokens --version 8.19.1

// using Microsoft.AspNetCore.HttpLogging; // debug
// AppContext.SetSwitch("Switch.Microsoft.IdentityModel.DoNotScrubExceptions", true); // debug

string? ANGULAR_SERVER_URL = Environment.GetEnvironmentVariable("ANGULAR_SERVER_URL");
string? DOTNET_SERVER_URL = Environment.GetEnvironmentVariable("DOTNET_SERVER_URL");
string? KEYCLOAK_SERVER_URL = Environment.GetEnvironmentVariable("KEYCLOAK_SERVER_URL");
string? KEYCLOAK_REALM = Environment.GetEnvironmentVariable("KEYCLOAK_REALM");
string? KEYCLOAK_CLIENT_ID = Environment.GetEnvironmentVariable("KEYCLOAK_CLIENT_ID");

var allowedOrigin = ANGULAR_SERVER_URL ?? "";

var builder = WebApplication.CreateBuilder(args);

// // debug >{
// builder.Logging.SetMinimumLevel(LogLevel.Debug);
// builder.Logging.AddFilter("Microsoft.AspNetCore.Authentication.JwtBearer", LogLevel.Debug);
// builder.Logging.AddFilter("Microsoft.AspNetCore.Authorization", LogLevel.Debug);
// builder.Logging.AddFilter("Microsoft.AspNetCore.HttpLogging", LogLevel.Information);
// builder.Logging.AddFilter("System.Net.Http.HttpClient", LogLevel.Trace);
// // we may have to use low level tracing to identify calls by Keycloak plugin. at least slop machine talks about that behavior.
// // builder.Logging.AddFilter("System.Net.Http.HttpClient", LogLevel.Information);
// builder.Logging.AddSimpleConsole(options =>
// {
//     options.TimestampFormat = "HH:mm:ss.fff ";
//     options.SingleLine = false; // Keep multi-line HTTP headers readable
// });
// builder.Services.AddHttpLogging(logging =>
// {
//     logging.LoggingFields = HttpLoggingFields.RequestHeaders | HttpLoggingFields.ResponseHeaders;
//     logging.RequestHeaders.Add("Authorization");
//     logging.RequestHeaders.Add("Origin");
// });
// builder.Services.AddHttpLoggingInterceptor<JwtClaimLoggingInterceptor>();
// // }<

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAngularApp", policy => policy
        .WithOrigins(allowedOrigin)
                    .AllowAnyMethod()
                    .AllowAnyHeader()
        );
});

var authority = $"{KEYCLOAK_SERVER_URL}/realms/{KEYCLOAK_REALM}";
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Authority = authority;
        // options.Audience = KEYCLOAK_CLIENT_ID;
        // options.RequireHttpsMetadata = !builder.Environment.IsDevelopment();
        options.RequireHttpsMetadata = false; // dev only
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidAudiences = [KEYCLOAK_CLIENT_ID, "account"], // Keycloak default for Public Clients to "account"
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            RequireSignedTokens = true,
            RequireExpirationTime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            NameClaimType = "preferred_username",
            RoleClaimType = "role",
        };
    });

// default: endpoints require a valid token (if RequireAuthorization is omitted)
// ASP.NET has no way to force every endpoint to be explicit on authorization
// .AllowAnonymous() bypasses policy evaluation
// if you want routes to bypass authentication and authorization, servce it before
// app.UseAuthentication() and app.UseAuthorization()
// FallbackPolicy applies, when there is no authorization metadata.
// 3 exceptions
// * 1 [Authorize], RequireAuthorization("MyPolicy") => uses DefaultPolicy or named policy.
// * 2 Assets served by app.UseStaticFiles() bypass FallbackPolicy.
// * 3 incoming request not matching valid route patterns make from 404 Not Found
//     401 Unauthorized.
//     - user mistypes => tries to access non-existing resources => forced logout
//     - workaround
//       app.MapFallback("{*path}", () => Results.NotFound())
//       .AllowAnonymous();

// New endpoints require a valid token even if RequireAuthorization is omitted.
builder.Services.AddAuthorizationBuilder()
    // used by endpoints with .RequireAuthorization() including or [Authorize]
    .SetDefaultPolicy(new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build())
    // used by endpoints without any authorization metadata
    .SetFallbackPolicy(new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build())
    // used by endpoints with .RequireAuthorization(STRING_POLICY)
    .AddPolicy("AdminOnly", policy => policy
        .RequireAuthenticatedUser()
        .RequireRole("admin"))
    .AddPolicy("EmailVerifiedUsers", policy => policy
        .RequireAuthenticatedUser()
        .RequireClaim("email_verified", "true"));

builder.Services.AddHealthChecks();

var app = builder.Build();
// app.UseHttpLogging(); // debug
app.UseCors("AllowAngularApp");
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/me", (ClaimsPrincipal user) =>
{
    var claims = user.Claims.Select(c => new { c.Type, c.Value }).ToList();
    // Console.WriteLine($"User Claims: {System.Text.Json.JsonSerializer.Serialize(claims)}");
    return Results.Ok(claims);
});

app.MapHealthChecks("/health")
   .AllowAnonymous();

app.MapFallback("{*path}", () => Results.NotFound())
   .AllowAnonymous();

app.Run();

// if used, app.UseRouting() and app.UseEndpoints() must be justified, because
// they break intended abstractions on pipeline ordering (how middleware is executed)

// // debug >{
// sealed class JwtClaimLoggingInterceptor : IHttpLoggingInterceptor
// {
//     public ValueTask OnRequestAsync(HttpLoggingInterceptorContext ctx) => default;
//
//     public ValueTask OnResponseAsync(HttpLoggingInterceptorContext ctx)
//     {
//         if (ctx.HttpContext.User.Identity?.IsAuthenticated == true)
//         {
//             ctx.AddParameter("JwtClaims", string.Join(", ", ctx.HttpContext.User.Claims.Select(c => $"{c.Type}={c.Value}")));
//         }
//         else if (ctx.HttpContext.Request.Headers.Authorization.ToString() is { Length: > 7 } auth)
//         {
//             var jwt = new System.IdentityModel.Tokens.Jwt.JwtSecurityTokenHandler().ReadJwtToken(auth[7..]);
//             ctx.AddParameter("FailedJwtClaims", string.Join(", ", jwt.Claims.Select(c => $"{c.Type}={c.Value}")));
//         }
//         return default;
//     }
// } // }<
