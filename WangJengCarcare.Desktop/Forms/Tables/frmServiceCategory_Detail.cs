using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServiceCategory_Detail : EntityDetailForm<ServiceCategory>
{
    public frmServiceCategory_Detail(IEntityService<ServiceCategory, long> service, ServiceCategory? entity = null)
        : base(service, entity, "ServiceCategory")
    {
    }
}
