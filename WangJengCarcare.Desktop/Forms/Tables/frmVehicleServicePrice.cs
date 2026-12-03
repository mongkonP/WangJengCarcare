using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleServicePrice : EntityGridForm<VehicleServicePrice>
{
    public frmVehicleServicePrice(IEntityService<VehicleServicePrice, long> service)
        : base(service, entity => new frmVehicleServicePrice_Detail(service, entity), "VehicleServicePrice")
    {
    }
}