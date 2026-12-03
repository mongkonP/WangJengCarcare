using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmRolePermission : EntityGridForm<RolePermission>
{
    public frmRolePermission(IEntityService<RolePermission, long> service)
        : base(service, entity => new frmRolePermission_Detail(service, entity), "RolePermission")
    {
    }
}