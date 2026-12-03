using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProductBarcode_Detail : EntityDetailForm<ProductBarcode>
{
    public frmProductBarcode_Detail(IEntityService<ProductBarcode, long> service, ProductBarcode? entity = null)
        : base(service, entity, "ProductBarcode")
    {
    }
}
