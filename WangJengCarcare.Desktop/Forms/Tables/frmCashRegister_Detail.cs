using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCashRegister_Detail : EntityDetailForm<CashRegister>
{
    public frmCashRegister_Detail(IEntityService<CashRegister, long> service, CashRegister? entity = null)
        : base(service, entity, "CashRegister")
    {
    }
}
