using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCategory_Detail : EntityDetailForm<Category>
{
    public frmCategory_Detail(IEntityService<Category, long> service, Category? entity = null)
        : base(service, entity, "Category")
    {
    }
}
