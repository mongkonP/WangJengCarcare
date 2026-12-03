using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmUserRole_Detail : EntityDetailForm<UserRole>
{
    public frmUserRole_Detail(IEntityService<UserRole, long> service, UserRole? entity = null)
        : base(service, entity, "UserRole")
    {
    }
}
