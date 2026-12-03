using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmSupplier_Detail : EntityDetailForm<Supplier>
{
    public frmSupplier_Detail(IEntityService<Supplier, long> service, Supplier? entity = null)
        : base(service, entity, "Supplier")
    {
    }
}
