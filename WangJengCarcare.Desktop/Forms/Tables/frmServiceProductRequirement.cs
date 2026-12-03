using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServiceProductRequirement : EntityGridForm<ServiceProductRequirement>
{
    public frmServiceProductRequirement(IEntityService<ServiceProductRequirement, long> service)
        : base(service, entity => new frmServiceProductRequirement_Detail(service, entity), "ServiceProductRequirement")
    {
    }
}