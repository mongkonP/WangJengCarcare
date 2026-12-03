using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPromotion : EntityGridForm<Promotion>
{
    public frmPromotion(IEntityService<Promotion, long> service)
        : base(service, entity => new frmPromotion_Detail(service, entity), "Promotion")
    {
    }
}