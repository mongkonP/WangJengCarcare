using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmSystemSetting : EntityGridForm<SystemSetting>
{
    public frmSystemSetting(IEntityService<SystemSetting, long> service)
        : base(service, entity => new frmSystemSetting_Detail(service, entity), "SystemSetting")
    {
    }
}