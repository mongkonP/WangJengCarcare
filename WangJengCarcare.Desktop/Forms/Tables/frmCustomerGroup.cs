using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomerGroup : EntityGridForm<CustomerGroup>
{
    public frmCustomerGroup(IEntityService<CustomerGroup, long> service)
        : base(service, entity => new frmCustomerGroup_Detail(service, entity), "CustomerGroup")
    {
    }
}