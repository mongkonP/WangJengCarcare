using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCustomerContact_Detail : EntityDetailForm<CustomerContact>
{
    public frmCustomerContact_Detail(IEntityService<CustomerContact, long> service, CustomerContact? entity = null)
        : base(service, entity, "CustomerContact")
    {
    }
}
