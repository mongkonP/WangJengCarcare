using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPermission_Detail : EntityDetailForm<Permission>
{
    public frmPermission_Detail(IEntityService<Permission, long> service, Permission? entity = null)
        : base(service, entity, "Permission")
    {
    }
}
