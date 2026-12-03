using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleServicePrice_Detail : EntityDetailForm<VehicleServicePrice>
{
    public frmVehicleServicePrice_Detail(IEntityService<VehicleServicePrice, long> service, VehicleServicePrice? entity = null)
        : base(service, entity, "VehicleServicePrice")
    {
    }
}
