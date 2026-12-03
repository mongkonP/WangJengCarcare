using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmRole_Detail : EntityDetailForm<Role>
{
    public frmRole_Detail(IEntityService<Role, long> service, Role? entity = null)
        : base(service, entity, "Role")
    {
    }
}
