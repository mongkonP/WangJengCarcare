using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmCategory : EntityGridForm<Category>
{
    public frmCategory(IEntityService<Category, long> service)
        : base(service, entity => new frmCategory_Detail(service, entity), "Category")
    {
    }
}