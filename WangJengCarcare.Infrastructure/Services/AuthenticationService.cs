using Microsoft.AspNetCore.Identity;
using System.Security.Cryptography;
using System.Text;
using WangJengCarcare.Infrastructure.Models;

namespace WangJengCarcare.Infrastructure.Services;

public sealed class AuthenticationService
{
    private readonly WangJengCarcareDBContext context;
    private readonly IPasswordHasher<User> passwordHasher;

    internal AuthenticationService(
        WangJengCarcareDBContext context,
        IPasswordHasher<User> passwordHasher)
    {
        this.context = context;
        this.passwordHasher = passwordHasher;
    }

    public User? Authenticate(string username, string password)
    {
        if (string.IsNullOrWhiteSpace(username) || string.IsNullOrEmpty(password))
        {
            return null;
        }

        var user = context.Users.FirstOrDefault(candidate =>
            candidate.Username == username.Trim() && candidate.IsActive);
        if (user is null)
        {
            return null;
        }

        var verification = PasswordVerificationResult.Failed;
        try
        {
            verification = passwordHasher.VerifyHashedPassword(
                user,
                user.PasswordHash,
                password);
        }
        catch (FormatException)
        {
            // Legacy rows may contain a plaintext value instead of a PasswordHasher hash.
        }

        var shouldRehash = verification == PasswordVerificationResult.SuccessRehashNeeded;
        if (verification == PasswordVerificationResult.Failed)
        {
            if (!MatchesLegacyPassword(user.PasswordHash, password))
            {
                return null;
            }

            shouldRehash = true;
        }

        var now = DateTime.UtcNow;
        if (shouldRehash)
        {
            user.PasswordHash = passwordHasher.HashPassword(user, password);
            user.UpdatedAt = now;
        }

        user.LastLoginAt = now;
        context.SaveChanges();
        return user;
    }

    public bool IsAdministrator(long userId) =>
        context.UserRoles.Any(assignment =>
            assignment.UserId == userId &&
            context.Roles.Any(role =>
                role.Id == assignment.RoleId &&
                role.Code == "ADMIN" &&
                role.IsActive));

    private static bool MatchesLegacyPassword(string? storedPassword, string password)
    {
        if (string.IsNullOrWhiteSpace(storedPassword) ||
            storedPassword.StartsWith("REPLACE_WITH_", StringComparison.Ordinal) ||
            storedPassword.StartsWith("AQAAAAEAACcQAAAAEN...", StringComparison.Ordinal))
        {
            return false;
        }

        return CryptographicOperations.FixedTimeEquals(
            Encoding.UTF8.GetBytes(storedPassword),
            Encoding.UTF8.GetBytes(password));
    }
}
