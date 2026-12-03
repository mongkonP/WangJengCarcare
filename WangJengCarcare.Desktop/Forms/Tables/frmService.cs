using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmService : EntityGridForm<Service>
{
    public frmService(IEntityService<Service, long> service)
        : base(service, entity => new frmService_Detail(service, entity), "Service")
    {
    }
}