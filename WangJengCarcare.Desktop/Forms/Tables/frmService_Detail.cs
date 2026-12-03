using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmService_Detail : EntityDetailForm<Service>
{
    public frmService_Detail(IEntityService<Service, long> service, Service? entity = null)
        : base(service, entity, "Service")
    {
    }
}
