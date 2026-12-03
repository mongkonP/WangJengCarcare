using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicle : EntityGridForm<Vehicle>
{
    public frmVehicle(IEntityService<Vehicle, long> service)
        : base(service, entity => new frmVehicle_Detail(service, entity), "Vehicle")
    {
    }
}