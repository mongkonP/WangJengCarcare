using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicleModel : EntityGridForm<VehicleModel>
{
    public frmVehicleModel(IEntityService<VehicleModel, long> service)
        : base(service, entity => new frmVehicleModel_Detail(service, entity), "VehicleModel")
    {
    }
}