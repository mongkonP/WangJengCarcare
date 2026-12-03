using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServicePackageDetail : EntityGridForm<ServicePackageDetail>
{
    public frmServicePackageDetail(IEntityService<ServicePackageDetail, long> service)
        : base(service, entity => new frmServicePackageDetail_Detail(service, entity), "ServicePackageDetail")
    {
    }
}