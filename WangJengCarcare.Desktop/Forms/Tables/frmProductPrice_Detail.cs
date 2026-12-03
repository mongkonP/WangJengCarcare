using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProductPrice_Detail : EntityDetailForm<ProductPrice>
{
    public frmProductPrice_Detail(IEntityService<ProductPrice, long> service, ProductPrice? entity = null)
        : base(service, entity, "ProductPrice")
    {
    }
}
