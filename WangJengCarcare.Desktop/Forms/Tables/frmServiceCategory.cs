using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmServiceCategory : EntityGridForm<ServiceCategory>
{
    public frmServiceCategory(IEntityService<ServiceCategory, long> service)
        : base(service, entity => new frmServiceCategory_Detail(service, entity), "ServiceCategory")
    {
    }
}