namespace WangJengCarcare.Infrastructure.Services;

public interface IEntityService<TEntity, TId>
    where TEntity : class
{
    List<TEntity> GetAll();

    TEntity? GetById(TId id);

    EntityAuditInfo? GetAuditInfo(TId id);

    TId Insert(TEntity entity);

    void Update(TEntity entity);

    void Delete(TId id);
}
