using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServicePackage : EntityGridForm<ServicePackage>
{
    public frmServicePackage(IEntityService<ServicePackage, long> service)
        : base(service, entity => new frmServicePackage_Detail(service, entity), "ServicePackage")
    {
    }
}