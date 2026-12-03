using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using TORServices.Data.Sql.Interfaces;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Infrastructure.Repositorys;

internal sealed class EfRepository<TEntity, TId> : IRepository<TEntity, TId>
    where TEntity : class
{
    private readonly WangJengCarcareDBContext context;
    private readonly CurrentUserContext currentUserContext;

    public EfRepository(
        WangJengCarcareDBContext context,
        CurrentUserContext currentUserContext)
    {
        this.context = context;
        this.currentUserContext = currentUserContext;
    }

    private DbSet<TEntity> Entities => context.Set<TEntity>();

    public List<TEntity> GetAll() =>
        Entities.AsNoTracking().ToList();

    public TEntity? GetById(TId id)
    {
        ValidateSingleKey();
        return Entities.Find(id);
    }

    public TId Insert(TEntity entity)
    {
        ArgumentNullException.ThrowIfNull(entity);
        var keyProperty = ValidateSingleKey();
        var now = DateTime.UtcNow;
        var entry = Entities.Add(entity);
        SetUpdatedAt(entry, now);

        using var transaction = context.Database.CurrentTransaction is null
            ? context.Database.BeginTransaction()
            : null;
        context.SaveChanges();

        var value = context.Entry(entity).Property(keyProperty.Name).CurrentValue;
        if (value is not TId key)
        {
            throw new InvalidOperationException(
                $"The generated key for {typeof(TEntity).Name} is not {typeof(TId).Name}.");
        }

        AddAuditLog("INSERT", value, now);
        context.SaveChanges();
        transaction?.Commit();
        return key;
    }

    public void Update(TEntity entity)
    {
        ArgumentNullException.ThrowIfNull(entity);
        var entry = context.Set<TEntity>().Update(entity);
        var now = DateTime.UtcNow;

        foreach (var property in entry.Properties)
        {
            if (property.Metadata.IsPrimaryKey() ||
                property.Metadata.ValueGenerated != ValueGenerated.Never ||
                property.Metadata.Name == "CreatedAt")
            {
                property.IsModified = false;
            }
        }

        SetUpdatedAt(entry, now);
        AddAuditLog("UPDATE", GetKeyValue(entry), now);

        context.SaveChanges();
    }

    public void Delete(TId id)
    {
        var keyProperty = ValidateSingleKey();
        var entity = Entities.Find(id);
        if (entity is null)
        {
            return;
        }

        var entry = context.Entry(entity);
        var activeProperty = entry.Metadata.FindProperty("IsActive");
        if (activeProperty?.ClrType != typeof(bool))
        {
            throw new InvalidOperationException(
                $"{typeof(TEntity).Name} does not support soft deletion.");
        }

        entry.Property(activeProperty.Name).CurrentValue = false;
        entry.Property(activeProperty.Name).IsModified = true;

        var now = DateTime.UtcNow;
        SetUpdatedAt(entry, now);
        AddAuditLog("DELETE", entry.Property(keyProperty.Name).CurrentValue, now);

        context.SaveChanges();
    }

    private static void SetUpdatedAt(Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry, DateTime value)
    {
        var updatedAt = entry.Metadata.FindProperty("UpdatedAt");
        if (updatedAt is not null)
        {
            entry.Property(updatedAt.Name).CurrentValue = value;
            if (entry.State != EntityState.Added)
            {
                entry.Property(updatedAt.Name).IsModified = true;
            }
        }
    }

    private void AddAuditLog(string action, object? id, DateTime occurredAt)
    {
        context.AuditLogs.Add(new AuditLog
        {
            UserId = currentUserContext.UserId,
            Action = action,
            EntityName = typeof(TEntity).Name,
            EntityId = Convert.ToString(id, CultureInfo.InvariantCulture),
            OccurredAt = occurredAt
        });
    }

    private static object? GetKeyValue(
        Microsoft.EntityFrameworkCore.ChangeTracking.EntityEntry entry) =>
        entry.Property(entry.Metadata.FindPrimaryKey()!.Properties[0].Name).CurrentValue;

    private IProperty ValidateSingleKey()
    {
        var key = context.Model.FindEntityType(typeof(TEntity))?.FindPrimaryKey();
        if (key is null ||
            key.Properties.Count != 1 ||
            key.Properties[0].ClrType != typeof(TId))
        {
            throw new InvalidOperationException(
                $"{typeof(TEntity).Name} must have one primary key of type {typeof(TId).Name}.");
        }

        return key.Properties[0];
    }
}
