using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCashRegister : EntityGridForm<CashRegister>
{
    public frmCashRegister(IEntityService<CashRegister, long> service)
        : base(service, entity => new frmCashRegister_Detail(service, entity), "CashRegister")
    {
    }
}