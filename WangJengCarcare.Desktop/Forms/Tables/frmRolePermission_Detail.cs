using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmRolePermission_Detail : EntityDetailForm<RolePermission>
{
    public frmRolePermission_Detail(IEntityService<RolePermission, long> service, RolePermission? entity = null)
        : base(service, entity, "RolePermission")
    {
    }
}
