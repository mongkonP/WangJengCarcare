using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServicePackageDetail_Detail : EntityDetailForm<ServicePackageDetail>
{
    public frmServicePackageDetail_Detail(IEntityService<ServicePackageDetail, long> service, ServicePackageDetail? entity = null)
        : base(service, entity, "ServicePackageDetail")
    {
    }
}
