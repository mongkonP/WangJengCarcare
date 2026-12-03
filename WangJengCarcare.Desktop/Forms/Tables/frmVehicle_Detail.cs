using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmVehicle_Detail : EntityDetailForm<Vehicle>
{
    public frmVehicle_Detail(IEntityService<Vehicle, long> service, Vehicle? entity = null)
        : base(service, entity, "Vehicle")
    {
    }
}
