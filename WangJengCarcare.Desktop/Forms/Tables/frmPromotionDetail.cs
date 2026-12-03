using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPromotionDetail : EntityGridForm<PromotionDetail>
{
    public frmPromotionDetail(IEntityService<PromotionDetail, long> service)
        : base(service, entity => new frmPromotionDetail_Detail(service, entity), "PromotionDetail")
    {
    }
}