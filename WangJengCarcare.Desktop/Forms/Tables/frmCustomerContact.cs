using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomerContact : EntityGridForm<CustomerContact>
{
    public frmCustomerContact(IEntityService<CustomerContact, long> service)
        : base(service, entity => new frmCustomerContact_Detail(service, entity), "CustomerContact")
    {
    }
}