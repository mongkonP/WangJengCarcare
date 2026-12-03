using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPermission : EntityGridForm<Permission>
{
    public frmPermission(IEntityService<Permission, long> service)
        : base(service, entity => new frmPermission_Detail(service, entity), "Permission")
    {
    }
}