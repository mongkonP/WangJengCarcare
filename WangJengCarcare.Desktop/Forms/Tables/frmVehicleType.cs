using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleType : EntityGridForm<VehicleType>
{
    public frmVehicleType(IEntityService<VehicleType, long> service)
        : base(service, entity => new frmVehicleType_Detail(service, entity), "VehicleType")
    {
    }
}