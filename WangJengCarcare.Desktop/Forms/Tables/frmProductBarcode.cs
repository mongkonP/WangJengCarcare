using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Infrastructure.Models;
using WangJengCarcare.Infrastructure.Services;

namespace WangJengCarcare.Desktop.Forms.Tables;

public sealed class frmProductBarcode : EntityGridForm<ProductBarcode>
{
    public frmProductBarcode(IEntityService<ProductBarcode, long> service)
        : base(service, entity => new frmProductBarcode_Detail(service, entity), "ProductBarcode")
    {
    }
}