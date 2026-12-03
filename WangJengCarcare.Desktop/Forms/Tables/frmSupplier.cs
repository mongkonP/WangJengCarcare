using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmSupplier : EntityGridForm<Supplier>
{
    public frmSupplier(IEntityService<Supplier, long> service)
        : base(service, entity => new frmSupplier_Detail(service, entity), "Supplier")
    {
    }
}