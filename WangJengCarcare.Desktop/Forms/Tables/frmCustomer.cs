using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomer : EntityGridForm<Customer>
{
    public frmCustomer(IEntityService<Customer, long> service)
        : base(service, entity => new frmCustomer_Detail(service, entity), "Customer")
    {
    }
}