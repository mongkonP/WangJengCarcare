using System.Globalization;
using Microsoft.EntityFrameworkCore;
using TORServices.Data.Sql.Interfaces;
using WangJengCarcare.Infrastructure.Models;

namespace WangJengCarcare.Infrastructure.Services;

internal sealed class GenericEntityService<TEntity, TId> :
    IService<TEntity, TId>,
    IEntityService<TEntity, TId>
    where TEntity : class
{
    private readonly IRepository<TEntity, TId> repository;
    private readonly WangJengCarcareDBContext context;
    private readonly IDocumentNumberGenerator documentNumberGenerator;

    public GenericEntityService(
        IRepository<TEntity, TId> repository,
        WangJengCarcareDBContext context,
        IDocumentNumberGenerator documentNumberGenerator)
    {
        this.repository = repository;
        this.context = context;
        this.documentNumberGenerator = documentNumberGenerator;
    }

    public List<TEntity> GetAll() => repository.GetAll();

    public TEntity? GetById(TId id) => repository.GetById(id);

    public EntityAuditInfo? GetAuditInfo(TId id)
    {
        var entityId = Convert.ToString(id, CultureInfo.InvariantCulture);
        var audit = context.AuditLogs
            .AsNoTracking()
            .Where(log => log.EntityName == typeof(TEntity).Name && log.EntityId == entityId)
            .OrderByDescending(log => log.OccurredAt)
            .ThenByDescending(log => log.Id)
            .Select(log => new
            {
                log.OccurredAt,
                UpdatedBy = log.User == null ? null : log.User.FullName
            })
            .FirstOrDefault();

        return audit is null
            ? null
            : new EntityAuditInfo(audit.OccurredAt, audit.UpdatedBy);
    }

    public TId Insert(TEntity entity)
    {
        ArgumentNullException.ThrowIfNull(entity);

        if (DocumentNumberDefinitions.TryGet(typeof(TEntity), out var definition))
        {
            var property = typeof(TEntity).GetProperty(definition.PropertyName)
                ?? throw new InvalidOperationException(
                    $"{typeof(TEntity).Name} is missing {definition.PropertyName}.");
            property.SetValue(entity, documentNumberGenerator.Next(definition.SequenceName));
        }

        return repository.Insert(entity);
    }

    public void Update(TEntity entity) => repository.Update(entity);

    public void Delete(TId id) => repository.Delete(id);
}
