using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProduct : EntityGridForm<Product>
{
    public frmProduct(IEntityService<Product, long> service)
        : base(service, entity => new frmProduct_Detail(service, entity), "Product")
    {
    }
}