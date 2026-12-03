using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmSystemSetting_Detail : EntityDetailForm<SystemSetting>
{
    public frmSystemSetting_Detail(IEntityService<SystemSetting, long> service, SystemSetting? entity = null)
        : base(service, entity, "SystemSetting")
    {
    }
}
