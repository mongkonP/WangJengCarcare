using WangJengCarcare.Infrastructure.Models;

namespace WangJengCarcare.Infrastructure.Services;

public sealed record DocumentNumberDefinition(string SequenceName, string PropertyName);

public static class DocumentNumberDefinitions
{
    private static readonly IReadOnlyDictionary<Type, DocumentNumberDefinition> Definitions =
        new Dictionary<Type, DocumentNumberDefinition>
        {
            [typeof(Customer)] = new("CUSTOMER", nameof(Customer.CustomerCode)),
            [typeof(Supplier)] = new("SUPPLIER", nameof(Supplier.SupplierCode)),
            [typeof(Employee)] = new("EMPLOYEE", nameof(Employee.EmployeeNumber)),
            [typeof(Product)] = new("PRODUCT", nameof(Product.ProductCode)),
            [typeof(Service)] = new("SERVICE", nameof(Service.Code)),
            [typeof(Appointment)] = new("APPOINTMENT", nameof(Appointment.AppointmentNumber)),
            [typeof(WorkOrder)] = new("WORKORDER", nameof(WorkOrder.WorkOrderNumber)),
            [typeof(Sale)] = new("SALE", nameof(Sale.SaleNumber)),
            [typeof(PurchaseOrder)] = new("PURCHASE", nameof(PurchaseOrder.PurchaseOrderNumber)),
            [typeof(GoodsReceipt)] = new("GOODS_RECEIPT", nameof(GoodsReceipt.GoodsReceiptNumber)),
            [typeof(StockAdjustment)] = new("STOCK_ADJUSTMENT", nameof(StockAdjustment.AdjustmentNumber)),
            [typeof(StockCount)] = new("STOCK_COUNT", nameof(StockCount.CountNumber)),
            [typeof(CashClosing)] = new("CASH_CLOSING", nameof(CashClosing.ClosingNumber)),
            [typeof(SaleReturn)] = new("SALE_RETURN", nameof(SaleReturn.ReturnNumber)),
            [typeof(StockTransaction)] = new("STOCK_TRANSACTION", nameof(StockTransaction.TransactionNumber))
        };

    public static bool TryGet(Type entityType, out DocumentNumberDefinition definition) =>
        Definitions.TryGetValue(entityType, out definition!);
}
