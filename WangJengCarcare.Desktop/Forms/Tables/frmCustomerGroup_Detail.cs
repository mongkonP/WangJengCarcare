using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomerGroup_Detail : EntityDetailForm<CustomerGroup>
{
    public frmCustomerGroup_Detail(IEntityService<CustomerGroup, long> service, CustomerGroup? entity = null)
        : base(service, entity, "CustomerGroup")
    {
    }
}
