using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleModel_Detail : EntityDetailForm<VehicleModel>
{
    public frmVehicleModel_Detail(IEntityService<VehicleModel, long> service, VehicleModel? entity = null)
        : base(service, entity, "VehicleModel")
    {
    }
}
