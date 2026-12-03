using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleType_Detail : EntityDetailForm<VehicleType>
{
    public frmVehicleType_Detail(IEntityService<VehicleType, long> service, VehicleType? entity = null)
        : base(service, entity, "VehicleType")
    {
    }
}
