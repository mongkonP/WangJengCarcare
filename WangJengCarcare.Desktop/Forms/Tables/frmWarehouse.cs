using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmWarehouse : EntityGridForm<Warehouse>
{
    public frmWarehouse(IEntityService<Warehouse, long> service)
        : base(service, entity => new frmWarehouse_Detail(service, entity), "Warehouse")
    {
    }
}