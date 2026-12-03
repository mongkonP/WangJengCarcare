using System.Text.RegularExpressions;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms;

internal sealed class GenericEntityGridForm<TEntity> : EntityGridForm<TEntity>
    where TEntity : class, new()
{
    public GenericEntityGridForm(IEntityService<TEntity, long> service)
        : base(
            service,
            entity => new GenericEntityDetailForm<TEntity>(service, entity),
            FormatEntityName(typeof(TEntity).Name))
    {
    }

    private static string FormatEntityName(string name) =>
        Regex.Replace(name, "([a-z0-9])([A-Z])", "$1 $2");
}

internal sealed class GenericEntityDetailForm<TEntity> : EntityDetailForm<TEntity>
    where TEntity : class, new()
{
    public GenericEntityDetailForm(IEntityService<TEntity, long> service, TEntity? entity)
        : base(
            service,
            entity,
            Regex.Replace(typeof(TEntity).Name, "([a-z0-9])([A-Z])", "$1 $2"))
    {
    }
}
