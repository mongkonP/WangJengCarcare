using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmWarehouse_Detail : EntityDetailForm<Warehouse>
{
    public frmWarehouse_Detail(IEntityService<Warehouse, long> service, Warehouse? entity = null)
        : base(service, entity, "Warehouse")
    {
    }
}
