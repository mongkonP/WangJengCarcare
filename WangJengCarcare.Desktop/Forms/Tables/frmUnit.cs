using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUnit : EntityGridForm<Unit>
{
    public frmUnit(IEntityService<Unit, long> service)
        : base(service, entity => new frmUnit_Detail(service, entity), "Unit")
    {
    }
}