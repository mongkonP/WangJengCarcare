using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPaymentMethod_Detail : EntityDetailForm<PaymentMethod>
{
    public frmPaymentMethod_Detail(IEntityService<PaymentMethod, long> service, PaymentMethod? entity = null)
        : base(service, entity, "PaymentMethod")
    {
    }
}
