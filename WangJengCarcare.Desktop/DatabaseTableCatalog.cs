using WangJengCarcare.Desktop.Forms;
using WangJengCarcare.Desktop.Forms.Tables;
using WangJengCarcare.Infrastructure.Models;

namespace WangJengCarcare.Desktop;

internal sealed record DatabaseTableEntry(string Caption, Type FormType);

internal sealed record DatabaseTableCategory(
    string Name,
    string Description,
    IReadOnlyList<DatabaseTableEntry> Tables);

internal static class DatabaseTableCatalog
{
    public static IReadOnlyList<DatabaseTableCategory> Categories { get; } =
    [
        new(
            "Step 2 - Foundation data",
            "Set up units, vehicle types, service catalogs, payment methods, and locations first.",
            [
                new("Units", typeof(frmUnit)),
                new("Vehicle types", typeof(frmVehicleType)),
                new("Vehicle brands", typeof(frmVehicleBrand)),
                new("Vehicle models", typeof(frmVehicleModel)),
                new("Categories", typeof(frmCategory)),
                new("Service categories", typeof(frmServiceCategory)),
                new("Services", typeof(frmService)),
                new("Service packages", typeof(frmServicePackage)),
                new("Service package details", typeof(frmServicePackageDetail)),
                new("Service product requirements", typeof(frmServiceProductRequirement)),
                new("Vehicle service prices", typeof(frmVehicleServicePrice)),
                new("Payment methods", typeof(frmPaymentMethod)),
                new("Cash registers", typeof(frmCashRegister)),
                new("Warehouses", typeof(frmWarehouse))
            ]),
        new(
            "Step 3 - Customers and vehicles",
            "Create customer groups and customers before registering their vehicles.",
            [
                new("Customer groups", typeof(frmCustomerGroup)),
                new("Customers", typeof(frmCustomer)),
                new("Customer contacts", typeof(frmCustomerContact)),
                new("Vehicles", typeof(frmVehicle))
            ]),
        new(
            "Step 4 - Products and inventory",
            "Set up suppliers and products before maintaining barcodes and prices.",
            [
                new("Suppliers", typeof(frmSupplier)),
                new("Products", typeof(frmProduct)),
                new("Product barcodes", typeof(frmProductBarcode)),
                new("Product prices", typeof(frmProductPrice))
            ]),
        new(
            "Step 5 - Promotions",
            "Create a promotion before adding its detail rows.",
            [
                new("Promotions", typeof(frmPromotion)),
                new("Promotion details", typeof(frmPromotionDetail))
            ]),
        new(
            "Step 6 - Users and administration",
            "Create roles and permissions, then assign roles to users and configure system settings.",
            [
                new("Employees", typeof(frmEmployee)),
                new("Roles", typeof(frmRole)),
                new("Permissions", typeof(frmPermission)),
                new("Role permissions", typeof(frmRolePermission)),
                new("Users", typeof(frmUser)),
                new("User roles", typeof(frmUserRole)),
                new("System settings", typeof(frmSystemSetting))
            ]),
        new(
            "Step 7 - Operational records",
            "Direct table maintenance for operational records. Use the normal workflow screens when available.",
            [
                new("Appointments", typeof(GenericEntityGridForm<Appointment>)),
                new("Appointment details", typeof(GenericEntityGridForm<AppointmentDetail>)),
                new("Vehicle inspections", typeof(GenericEntityGridForm<VehicleInspection>)),
                new("Vehicle inspection photos", typeof(GenericEntityGridForm<VehicleInspectionPhoto>)),
                new("Work orders", typeof(GenericEntityGridForm<WorkOrder>)),
                new("Work order assignments", typeof(GenericEntityGridForm<WorkOrderAssignment>)),
                new("Work order details", typeof(GenericEntityGridForm<WorkOrderDetail>)),
                new("Work order status histories", typeof(GenericEntityGridForm<WorkOrderStatusHistory>)),
                new("Sales", typeof(GenericEntityGridForm<Sale>)),
                new("Sale details", typeof(GenericEntityGridForm<SaleDetail>)),
                new("Sale payments", typeof(GenericEntityGridForm<SalePayment>)),
                new("Sale cancellations", typeof(GenericEntityGridForm<SaleCancellation>)),
                new("Sale returns", typeof(GenericEntityGridForm<SaleReturn>)),
                new("Sale return details", typeof(GenericEntityGridForm<SaleReturnDetail>)),
                new("Cash shifts", typeof(GenericEntityGridForm<CashShift>)),
                new("Cash transactions", typeof(GenericEntityGridForm<CashTransaction>)),
                new("Cash closings", typeof(GenericEntityGridForm<CashClosing>)),
                new("Cash closing details", typeof(GenericEntityGridForm<CashClosingDetail>)),
                new("Purchase orders", typeof(GenericEntityGridForm<PurchaseOrder>)),
                new("Purchase order details", typeof(GenericEntityGridForm<PurchaseOrderDetail>)),
                new("Goods receipts", typeof(GenericEntityGridForm<GoodsReceipt>)),
                new("Goods receipt details", typeof(GenericEntityGridForm<GoodsReceiptDetail>)),
                new("Stock balances", typeof(GenericEntityGridForm<StockBalance>)),
                new("Stock transactions", typeof(GenericEntityGridForm<StockTransaction>)),
                new("Stock adjustments", typeof(GenericEntityGridForm<StockAdjustment>)),
                new("Stock adjustment details", typeof(GenericEntityGridForm<StockAdjustmentDetail>)),
                new("Stock counts", typeof(GenericEntityGridForm<StockCount>)),
                new("Stock count details", typeof(GenericEntityGridForm<StockCountDetail>)),
                new("Member points", typeof(GenericEntityGridForm<MemberPoint>)),
                new("Member point transactions", typeof(GenericEntityGridForm<MemberPointTransaction>)),
                new("Document sequences", typeof(GenericEntityGridForm<DocumentSequence>)),
                new("Audit logs", typeof(GenericEntityGridForm<AuditLog>))
            ])
    ];
}
