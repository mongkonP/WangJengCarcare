USE [master];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_ID(N'WangJengCarcareDB') IS NULL
BEGIN
    THROW 51010, 'WangJengCarcareDB does not exist. Run 01_CreateDatabaseTables.sql first.', 1;
END;

USE [WangJengCarcareDB];

IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Roles', N'U') IS NULL
   OR OBJECT_ID(N'dbo.StockTransactions', N'U') IS NULL
   OR OBJECT_ID(N'dbo.DocumentSequences', N'U') IS NULL
   OR NOT EXISTS (SELECT 1 FROM dbo.Units WHERE Code = N'BTL')
   OR NOT EXISTS (SELECT 1 FROM dbo.VehicleTypes WHERE Name = N'รถเก๋ง')
   OR NOT EXISTS (SELECT 1 FROM dbo.Warehouses WHERE Code = N'MAIN')
BEGIN
    THROW 51011, 'The schema or its default data is incomplete. Run 01_CreateDatabaseTables.sql first.', 1;
END;

IF EXISTS
(
    SELECT 1
    FROM (VALUES
        (N'CUSTOMER', N'CUST'),
        (N'SUPPLIER', N'SUPPLY'),
        (N'EMPLOYEE', N'EMP'),
        (N'PRODUCT', N'PROD'),
        (N'SERVICE', N'SRV'),
        (N'STOCK_TRANSACTION', N'ST')
    ) AS expected(DocumentType, Prefix)
    LEFT JOIN dbo.DocumentSequences AS ds
        ON ds.DocumentType = expected.DocumentType
    WHERE ds.DocumentType IS NULL
       OR ds.Prefix <> expected.Prefix
       OR ds.PaddingLength <> 6
)
BEGIN
    THROW 51012, 'Seed data requires the standard document prefixes and six-digit padding. Reconcile dbo.DocumentSequences before seeding.', 1;
END;

BEGIN TRY
BEGIN TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM dbo.CustomerGroups WHERE Name = N'Retail')
    INSERT dbo.CustomerGroups (Name, Description, IsActive)
    VALUES (N'Retail', N'Sample customer group', 1);
DECLARE @CustomerGroupId bigint =
    (SELECT Id FROM dbo.CustomerGroups WHERE Name = N'Retail');

IF EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerCode = N'CUST-DEMO-001')
   AND NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerCode = N'CUST000001')
    UPDATE dbo.Customers SET CustomerCode = N'CUST000001'
    WHERE CustomerCode = N'CUST-DEMO-001';
IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerCode = N'CUST000001')
    INSERT dbo.Customers
        (CustomerCode, CustomerType, DisplayName, Phone, Email, Address, CustomerGroupId, IsActive)
    VALUES (N'CUST000001', N'Person', N'ตัวอย่าง ลูกค้าทั่วไป', N'0800000000',
            N'demo.customer@example.invalid', N'ที่อยู่ตัวอย่าง', @CustomerGroupId, 1);
DECLARE @CustomerId bigint =
    (SELECT Id FROM dbo.Customers WHERE CustomerCode = N'CUST000001');

IF NOT EXISTS (SELECT 1 FROM dbo.VehicleBrands WHERE Name = N'Toyota')
    INSERT dbo.VehicleBrands (Name, IsActive) VALUES (N'Toyota', 1);
DECLARE @VehicleBrandId bigint =
    (SELECT Id FROM dbo.VehicleBrands WHERE Name = N'Toyota');

IF NOT EXISTS (SELECT 1 FROM dbo.VehicleModels WHERE VehicleBrandId = @VehicleBrandId AND Name = N'Corolla')
    INSERT dbo.VehicleModels (VehicleBrandId, Name, IsActive) VALUES (@VehicleBrandId, N'Corolla', 1);
DECLARE @VehicleModelId bigint =
    (SELECT Id FROM dbo.VehicleModels WHERE VehicleBrandId = @VehicleBrandId AND Name = N'Corolla');

DECLARE @VehicleTypeId bigint =
    (SELECT Id FROM dbo.VehicleTypes WHERE Name = N'รถเก๋ง');

IF NOT EXISTS (SELECT 1 FROM dbo.Vehicles WHERE LicensePlate = N'DEMO-001' AND LicenseProvince = N'กรุงเทพมหานคร')
    INSERT dbo.Vehicles
        (CustomerId, VehicleBrandId, VehicleModelId, VehicleTypeId, LicensePlate, LicenseProvince,
         ModelYear, Color, Vin, LatestOdometer, IsActive)
    VALUES
        (@CustomerId, @VehicleBrandId, @VehicleModelId, @VehicleTypeId, N'DEMO-001',
         N'กรุงเทพมหานคร', 2022, N'ขาว', N'DEMO-CARCARE-000001', 25000, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.ServiceCategories WHERE Name = N'Car Wash')
    INSERT dbo.ServiceCategories (Name, Description, IsActive)
    VALUES (N'Car Wash', N'Sample car wash service category', 1);
DECLARE @ServiceCategoryId bigint =
    (SELECT Id FROM dbo.ServiceCategories WHERE Name = N'Car Wash');

IF EXISTS (SELECT 1 FROM dbo.Services WHERE Code = N'WASH-STD')
   AND NOT EXISTS (SELECT 1 FROM dbo.Services WHERE Code = N'SRV000001')
    UPDATE dbo.Services SET Code = N'SRV000001' WHERE Code = N'WASH-STD';
IF NOT EXISTS (SELECT 1 FROM dbo.Services WHERE Code = N'SRV000001')
    INSERT dbo.Services
        (ServiceCategoryId, Code, Name, Description, BasePrice, EstimatedMinutes, IsActive)
    VALUES (@ServiceCategoryId, N'SRV000001', N'ล้างรถมาตรฐาน',
            N'ล้างภายนอกและดูดฝุ่นภายใน (ข้อมูลตัวอย่าง)', 250.00, 45, 1);
DECLARE @ServiceId bigint = (SELECT Id FROM dbo.Services WHERE Code = N'SRV000001');

IF NOT EXISTS (SELECT 1 FROM dbo.ServicePackages WHERE Code = N'PKG-WASH-01')
    INSERT dbo.ServicePackages (Code, Name, Description, Price, IsActive)
    VALUES (N'PKG-WASH-01', N'แพ็กเกจล้างรถตัวอย่าง', N'ข้อมูลตัวอย่าง แก้ไขราคาให้ตรงกับร้าน', 250.00, 1);
DECLARE @ServicePackageId bigint =
    (SELECT Id FROM dbo.ServicePackages WHERE Code = N'PKG-WASH-01');

IF NOT EXISTS (SELECT 1 FROM dbo.ServicePackageDetails WHERE ServicePackageId = @ServicePackageId AND ServiceId = @ServiceId)
    INSERT dbo.ServicePackageDetails (ServicePackageId, ServiceId, Quantity)
    VALUES (@ServicePackageId, @ServiceId, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.VehicleServicePrices WHERE ServiceId = @ServiceId AND VehicleTypeId = @VehicleTypeId)
    INSERT dbo.VehicleServicePrices (ServiceId, VehicleTypeId, Price)
    VALUES (@ServiceId, @VehicleTypeId, 250.00);

IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE Name = N'Car Care Supplies')
    INSERT dbo.Categories (Name, IsActive) VALUES (N'Car Care Supplies', 1);
DECLARE @CategoryId bigint = (SELECT Id FROM dbo.Categories WHERE Name = N'Car Care Supplies');
DECLARE @UnitId bigint = (SELECT Id FROM dbo.Units WHERE Code = N'BTL');

IF EXISTS (SELECT 1 FROM dbo.Products WHERE ProductCode = N'SUPPLY-DEMO-001')
   AND NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductCode = N'PROD000001')
    UPDATE dbo.Products SET ProductCode = N'PROD000001'
    WHERE ProductCode = N'SUPPLY-DEMO-001';
IF NOT EXISTS (SELECT 1 FROM dbo.Products WHERE ProductCode = N'PROD000001')
    INSERT dbo.Products (ProductCode, Name, CategoryId, UnitId, ReorderLevel, IsActive)
    VALUES (N'PROD000001', N'น้ำยาแชมพูล้างรถ (ขวด 1 ลิตร; ข้อมูลตัวอย่าง)', @CategoryId, @UnitId, 5.000, 1);
DECLARE @ProductId bigint = (SELECT Id FROM dbo.Products WHERE ProductCode = N'PROD000001');

IF NOT EXISTS (SELECT 1 FROM dbo.ProductPrices WHERE ProductId = @ProductId AND EffectiveTo IS NULL)
    INSERT dbo.ProductPrices (ProductId, CostPrice, SellingPrice, EffectiveFrom)
    VALUES (@ProductId, 60.00, 100.00, CONVERT(date, SYSUTCDATETIME()));

IF NOT EXISTS (SELECT 1 FROM dbo.ProductBarcodes WHERE Barcode = N'8850000000001')
    INSERT dbo.ProductBarcodes (ProductId, Barcode) VALUES (@ProductId, N'8850000000001');

IF NOT EXISTS (SELECT 1 FROM dbo.ServiceProductRequirements WHERE ServiceId = @ServiceId AND ProductId = @ProductId)
    INSERT dbo.ServiceProductRequirements (ServiceId, ProductId, Quantity)
    VALUES (@ServiceId, @ProductId, 0.100);

DECLARE @WarehouseId bigint = (SELECT Id FROM dbo.Warehouses WHERE Code = N'MAIN');
IF NOT EXISTS (SELECT 1 FROM dbo.StockBalances WHERE WarehouseId = @WarehouseId AND ProductId = @ProductId)
    INSERT dbo.StockBalances (WarehouseId, ProductId, QuantityOnHand, QuantityReserved)
    VALUES (@WarehouseId, @ProductId, 20.000, 0.000);

IF EXISTS
(
    SELECT 1
    FROM dbo.StockTransactions
    WHERE SourceDocumentType = N'SeedOpening'
      AND SourceDocumentId = 1
      AND ProductId = @ProductId
)
    UPDATE dbo.StockTransactions
    SET TransactionNumber = N'ST000001'
    WHERE SourceDocumentType = N'SeedOpening'
      AND SourceDocumentId = 1
      AND ProductId = @ProductId
      AND TransactionNumber LIKE N'ST-SEED-%'
      AND NOT EXISTS (SELECT 1 FROM dbo.StockTransactions WHERE TransactionNumber = N'ST000001');

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.StockTransactions
    WHERE SourceDocumentType = N'SeedOpening'
      AND SourceDocumentId = 1
      AND ProductId = @ProductId
)
    INSERT dbo.StockTransactions
        (TransactionNumber, WarehouseId, ProductId, TransactionType, Quantity, UnitCost,
         SourceDocumentType, SourceDocumentId, TransactionAt)
    VALUES
        (N'ST000001', @WarehouseId, @ProductId, N'OpeningBalance',
         20.000, 60.00, N'SeedOpening', 1, SYSUTCDATETIME());

IF EXISTS (SELECT 1 FROM dbo.Suppliers WHERE SupplierCode = N'SUPPLY-DEMO-001')
   AND NOT EXISTS (SELECT 1 FROM dbo.Suppliers WHERE SupplierCode = N'SUPPLY000001')
    UPDATE dbo.Suppliers SET SupplierCode = N'SUPPLY000001'
    WHERE SupplierCode = N'SUPPLY-DEMO-001';
IF NOT EXISTS (SELECT 1 FROM dbo.Suppliers WHERE SupplierCode = N'SUPPLY000001')
    INSERT dbo.Suppliers (SupplierCode, Name, Phone, Email, Address, IsActive)
    VALUES (N'SUPPLY000001', N'ผู้จำหน่ายตัวอย่าง', N'0800000001',
            N'demo.supplier@example.invalid', N'ที่อยู่ตัวอย่าง', 1);

IF EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeNumber = N'EMP-DEMO-001')
   AND NOT EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeNumber = N'EMP000001')
    UPDATE dbo.Employees SET EmployeeNumber = N'EMP000001'
    WHERE EmployeeNumber = N'EMP-DEMO-001';
IF NOT EXISTS (SELECT 1 FROM dbo.Employees WHERE EmployeeNumber = N'EMP000001')
    INSERT dbo.Employees (EmployeeNumber, FullName, Phone, Position, IsActive)
    VALUES (N'EMP000001', N'พนักงานตัวอย่าง', N'0800000002', N'Technician', 1);

UPDATE dbo.DocumentSequences
SET NextNumber = CASE WHEN NextNumber < 2 THEN 2 ELSE NextNumber END,
    UpdatedAt = SYSUTCDATETIME()
WHERE DocumentType IN
    (N'CUSTOMER', N'SUPPLIER', N'EMPLOYEE', N'PRODUCT', N'SERVICE', N'STOCK_TRANSACTION');

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
