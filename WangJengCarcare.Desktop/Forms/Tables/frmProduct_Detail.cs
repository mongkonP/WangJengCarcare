using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProduct_Detail : EntityDetailForm<Product>
{
    public frmProduct_Detail(IEntityService<Product, long> service, Product? entity = null)
        : base(service, entity, "Product")
    {
    }
}
