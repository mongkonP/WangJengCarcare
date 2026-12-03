using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProductPrice : EntityGridForm<ProductPrice>
{
    public frmProductPrice(IEntityService<ProductPrice, long> service)
        : base(service, entity => new frmProductPrice_Detail(service, entity), "ProductPrice")
    {
    }
}