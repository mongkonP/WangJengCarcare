using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmEmployee_Detail : EntityDetailForm<Employee>
{
    public frmEmployee_Detail(IEntityService<Employee, long> service, Employee? entity = null)
        : base(service, entity, "Employee")
    {
    }
}
