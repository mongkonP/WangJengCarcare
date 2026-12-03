using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleBrand_Detail : EntityDetailForm<VehicleBrand>
{
    public frmVehicleBrand_Detail(IEntityService<VehicleBrand, long> service, VehicleBrand? entity = null)
        : base(service, entity, "VehicleBrand")
    {
    }
}
