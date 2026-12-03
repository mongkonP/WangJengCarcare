using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUserRole : EntityGridForm<UserRole>
{
    public frmUserRole(IEntityService<UserRole, long> service)
        : base(service, entity => new frmUserRole_Detail(service, entity), "UserRole")
    {
    }
}