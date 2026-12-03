using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmPaymentMethod : EntityGridForm<PaymentMethod>
{
    public frmPaymentMethod(IEntityService<PaymentMethod, long> service)
        : base(service, entity => new frmPaymentMethod_Detail(service, entity), "PaymentMethod")
    {
    }
}