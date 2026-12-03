using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleBrand : EntityGridForm<VehicleBrand>
{
    public frmVehicleBrand(IEntityService<VehicleBrand, long> service)
        : base(service, entity => new frmVehicleBrand_Detail(service, entity), "VehicleBrand")
    {
    }
}