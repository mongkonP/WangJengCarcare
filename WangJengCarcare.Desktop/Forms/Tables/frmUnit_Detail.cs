using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUnit_Detail : EntityDetailForm<Unit>
{
    public frmUnit_Detail(IEntityService<Unit, long> service, Unit? entity = null)
        : base(service, entity, "Unit")
    {
    }
}
