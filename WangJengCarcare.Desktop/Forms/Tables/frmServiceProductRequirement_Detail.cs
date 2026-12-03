using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServiceProductRequirement_Detail : EntityDetailForm<ServiceProductRequirement>
{
    public frmServiceProductRequirement_Detail(IEntityService<ServiceProductRequirement, long> service, ServiceProductRequirement? entity = null)
        : base(service, entity, "ServiceProductRequirement")
    {
    }
}
