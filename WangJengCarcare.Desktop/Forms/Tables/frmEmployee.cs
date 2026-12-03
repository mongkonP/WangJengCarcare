using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmEmployee : EntityGridForm<Employee>
{
    public frmEmployee(IEntityService<Employee, long> service)
        : base(service, entity => new frmEmployee_Detail(service, entity), "Employee")
    {
    }
}