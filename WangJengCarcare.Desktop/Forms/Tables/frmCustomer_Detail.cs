using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomer_Detail : EntityDetailForm<Customer>
{
    public frmCustomer_Detail(IEntityService<Customer, long> service, Customer? entity = null)
        : base(service, entity, "Customer")
    {
    }
}
