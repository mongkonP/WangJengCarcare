using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPromotion_Detail : EntityDetailForm<Promotion>
{
    public frmPromotion_Detail(IEntityService<Promotion, long> service, Promotion? entity = null)
        : base(service, entity, "Promotion")
    {
    }
}
