using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using TORServices.Data.Sql.Interfaces;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Repositorys;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Infrastructure.Extensions;

public static class InfrastructureServiceCollectionExtensions
{
    private const string ConfigurationFileName = "WangJengCarcare.Infrastructure.json";
    private const string ConnectionStringName = "WangJengCarcareDB";

    public static IServiceCollection AddWangJengCarcareInfrastructure(
        this IServiceCollection services,
        string? configurationPath = null)
    {
        ArgumentNullException.ThrowIfNull(services);

        configurationPath ??= Path.Combine(AppContext.BaseDirectory, ConfigurationFileName);
        if (!File.Exists(configurationPath))
        {
            var assemblyDirectory = Path.GetDirectoryName(
                typeof(InfrastructureServiceCollectionExtensions).Assembly.Location);
            var assemblyConfigurationPath = assemblyDirectory is null
                ? null
                : Path.Combine(assemblyDirectory, ConfigurationFileName);

            if (assemblyConfigurationPath is null || !File.Exists(assemblyConfigurationPath))
            {
                throw new FileNotFoundException(
                    $"Infrastructure configuration '{ConfigurationFileName}' was not found.",
                    configurationPath);
            }

            configurationPath = assemblyConfigurationPath;
        }

        var connectionString = ReadConnectionString(configurationPath);
        services.AddDbContext<WangJengCarcareDBContext>(
            options => options.UseSqlServer(connectionString));
        services.AddScoped(typeof(IRepository<,>), typeof(EfRepository<,>));
        services.AddScoped(typeof(GenericEntityService<,>));
        services.AddScoped(typeof(IService<,>), typeof(GenericEntityService<,>));
        services.AddScoped(typeof(IEntityService<,>), typeof(GenericEntityService<,>));
        services.AddScoped<CurrentUserContext>();
        services.AddScoped<IDocumentNumberGenerator, DocumentNumberGenerator>();
        services.AddScoped<IPasswordHasher<User>, PasswordHasher<User>>();
        services.AddScoped(serviceProvider => new AuthenticationService(
            serviceProvider.GetRequiredService<WangJengCarcareDBContext>(),
            serviceProvider.GetRequiredService<IPasswordHasher<User>>()));

        return services;
    }

    private static string ReadConnectionString(string configurationPath)
    {
        using var document = JsonDocument.Parse(File.ReadAllText(configurationPath));
        if (!document.RootElement.TryGetProperty("ConnectionStrings", out var connectionStrings) ||
            !connectionStrings.TryGetProperty(ConnectionStringName, out var connectionStringElement) ||
            connectionStringElement.ValueKind != JsonValueKind.String)
        {
            throw new InvalidOperationException(
                $"ConnectionStrings:{ConnectionStringName} is missing from {configurationPath}.");
        }

        var connectionString = connectionStringElement.GetString();
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                $"ConnectionStrings:{ConnectionStringName} is empty in {configurationPath}.");
        }

        return connectionString;
    }
}
