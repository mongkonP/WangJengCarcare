using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPromotionDetail_Detail : EntityDetailForm<PromotionDetail>
{
    public frmPromotionDetail_Detail(IEntityService<PromotionDetail, long> service, PromotionDetail? entity = null)
        : base(service, entity, "PromotionDetail")
    {
    }
}
