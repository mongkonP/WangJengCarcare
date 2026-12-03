using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServicePackage_Detail : EntityDetailForm<ServicePackage>
{
    public frmServicePackage_Detail(IEntityService<ServicePackage, long> service, ServicePackage? entity = null)
        : base(service, entity, "ServicePackage")
    {
    }
}
