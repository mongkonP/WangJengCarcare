using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmRole : EntityGridForm<Role>
{
    public frmRole(IEntityService<Role, long> service)
        : base(service, entity => new frmRole_Detail(service, entity), "Role")
    {
    }
}