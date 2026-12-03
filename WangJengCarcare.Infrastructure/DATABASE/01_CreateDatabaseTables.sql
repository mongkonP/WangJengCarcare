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
    CREATE DATABASE [WangJengCarcareDB] COLLATE Thai_100_CI_AS;
END;
GO

IF CONVERT(nvarchar(128), DATABASEPROPERTYEX(N'WangJengCarcareDB', 'Collation')) <> N'Thai_100_CI_AS'
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM [WangJengCarcareDB].sys.objects
        WHERE is_ms_shipped = 0
    )
    BEGIN
        ;THROW 51000, 'WangJengCarcareDB has the wrong collation and contains user objects. Back up its data and create an empty database with Thai_100_CI_AS before running this script.', 1;
    END;

    ALTER DATABASE [WangJengCarcareDB] COLLATE Thai_100_CI_AS;
END;
GO

USE [WangJengCarcareDB];

IF CONVERT(nvarchar(128), DATABASEPROPERTYEX(DB_NAME(), 'Collation')) <> N'Thai_100_CI_AS'
BEGIN
    THROW 51000, 'WangJengCarcareDB must use Thai_100_CI_AS collation.', 1;
END;

IF EXISTS (SELECT 1 FROM sys.objects WHERE is_ms_shipped = 0)
BEGIN
    THROW 51001, 'WangJengCarcareDB contains user objects. Run this schema script only against a new, empty database.', 1;
END;

BEGIN TRY
BEGIN TRANSACTION;

CREATE TABLE [CashRegisters] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CashRegisters] PRIMARY KEY ([Id])
);


CREATE TABLE [Categories] (
    [Id] bigint NOT NULL IDENTITY,
    [Name] nvarchar(150) NOT NULL,
    [ParentCategoryId] bigint NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Categories] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Categories_Categories_ParentCategoryId] FOREIGN KEY ([ParentCategoryId]) REFERENCES [Categories] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CustomerGroups] (
    [Id] bigint NOT NULL IDENTITY,
    [Name] nvarchar(100) NOT NULL,
    [Description] nvarchar(500) NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CustomerGroups] PRIMARY KEY ([Id])
);


CREATE TABLE [DocumentSequences] (
    [Id] bigint NOT NULL IDENTITY,
    [DocumentType] nvarchar(50) NOT NULL,
    [Prefix] nvarchar(20) NOT NULL,
    [NextNumber] bigint NOT NULL,
    [PaddingLength] int NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_DocumentSequences] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_DocumentSequences_Numbers] CHECK ([NextNumber] > 0 AND [PaddingLength] BETWEEN 1 AND 20)
);


CREATE TABLE [Employees] (
    [Id] bigint NOT NULL IDENTITY,
    [EmployeeNumber] nvarchar(30) NOT NULL,
    [FullName] nvarchar(200) NOT NULL,
    [Phone] nvarchar(30) NULL,
    [Email] nvarchar(254) NULL,
    [Position] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Employees] PRIMARY KEY ([Id])
);


CREATE TABLE [PaymentMethods] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_PaymentMethods] PRIMARY KEY ([Id])
);


CREATE TABLE [Permissions] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(100) NOT NULL,
    [Name] nvarchar(150) NOT NULL,
    [Description] nvarchar(500) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Permissions] PRIMARY KEY ([Id])
);


CREATE TABLE [Promotions] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(200) NOT NULL,
    [DiscountType] nvarchar(20) NOT NULL,
    [DiscountValue] decimal(18,2) NOT NULL,
    [StartsAt] datetime2 NOT NULL,
    [EndsAt] datetime2 NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Promotions] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Promotions_DateRange] CHECK ([EndsAt] >= [StartsAt]),
    CONSTRAINT [CK_Promotions_Discount] CHECK ([DiscountValue] > 0),
    CONSTRAINT [CK_Promotions_DiscountType] CHECK ([DiscountType] IN ('Amount', 'Percent'))
);


CREATE TABLE [Roles] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(50) NOT NULL,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Roles] PRIMARY KEY ([Id])
);


CREATE TABLE [ServiceCategories] (
    [Id] bigint NOT NULL IDENTITY,
    [Name] nvarchar(100) NOT NULL,
    [Description] nvarchar(500) NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ServiceCategories] PRIMARY KEY ([Id])
);


CREATE TABLE [ServicePackages] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(200) NOT NULL,
    [Description] nvarchar(1000) NULL,
    [Price] decimal(18,2) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ServicePackages] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ServicePackages_Price] CHECK ([Price] >= 0)
);


CREATE TABLE [Suppliers] (
    [Id] bigint NOT NULL IDENTITY,
    [SupplierCode] nvarchar(30) NOT NULL,
    [Name] nvarchar(200) NOT NULL,
    [TaxNumber] nvarchar(30) NULL,
    [Phone] nvarchar(30) NULL,
    [Email] nvarchar(254) NULL,
    [Address] nvarchar(1000) NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Suppliers] PRIMARY KEY ([Id])
);


CREATE TABLE [SystemSettings] (
    [Id] bigint NOT NULL IDENTITY,
    [SettingKey] nvarchar(100) NOT NULL,
    [SettingValue] nvarchar(2000) NOT NULL,
    [Description] nvarchar(500) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SystemSettings] PRIMARY KEY ([Id])
);


CREATE TABLE [Units] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(20) NOT NULL,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Units] PRIMARY KEY ([Id])
);


CREATE TABLE [VehicleBrands] (
    [Id] bigint NOT NULL IDENTITY,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleBrands] PRIMARY KEY ([Id])
);


CREATE TABLE [VehicleTypes] (
    [Id] bigint NOT NULL IDENTITY,
    [Name] nvarchar(100) NOT NULL,
    [SizeFactor] decimal(9,3) NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleTypes] PRIMARY KEY ([Id])
);


CREATE TABLE [Warehouses] (
    [Id] bigint NOT NULL IDENTITY,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(150) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Warehouses] PRIMARY KEY ([Id])
);


CREATE TABLE [Customers] (
    [Id] bigint NOT NULL IDENTITY,
    [CustomerCode] nvarchar(30) NOT NULL,
    [CustomerType] nvarchar(20) NOT NULL,
    [DisplayName] nvarchar(200) NOT NULL,
    [TaxNumber] nvarchar(30) NULL,
    [Phone] nvarchar(30) NULL,
    [Email] nvarchar(254) NULL,
    [Address] nvarchar(1000) NULL,
    [CustomerGroupId] bigint NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Customers] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Customers_CustomerType] CHECK ([CustomerType] IN ('Person', 'Company')),
    CONSTRAINT [FK_Customers_CustomerGroups_CustomerGroupId] FOREIGN KEY ([CustomerGroupId]) REFERENCES [CustomerGroups] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Users] (
    [Id] bigint NOT NULL IDENTITY,
    [Username] nvarchar(100) NOT NULL,
    [FullName] nvarchar(200) NOT NULL,
    [PasswordHash] nvarchar(500) NOT NULL,
    [EmployeeId] bigint NULL,
    [IsActive] bit NOT NULL,
    [LastLoginAt] datetime2 NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Users] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Users_Employees_EmployeeId] FOREIGN KEY ([EmployeeId]) REFERENCES [Employees] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [RolePermissions] (
    [Id] bigint NOT NULL IDENTITY,
    [RoleId] bigint NOT NULL,
    [PermissionId] bigint NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_RolePermissions] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_RolePermissions_Permissions_PermissionId] FOREIGN KEY ([PermissionId]) REFERENCES [Permissions] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RolePermissions_Roles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [Roles] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Services] (
    [Id] bigint NOT NULL IDENTITY,
    [ServiceCategoryId] bigint NOT NULL,
    [Code] nvarchar(30) NOT NULL,
    [Name] nvarchar(200) NOT NULL,
    [Description] nvarchar(1000) NULL,
    [BasePrice] decimal(18,2) NOT NULL,
    [EstimatedMinutes] int NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Services] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Services_Prices] CHECK ([BasePrice] >= 0 AND [EstimatedMinutes] >= 0),
    CONSTRAINT [FK_Services_ServiceCategories_ServiceCategoryId] FOREIGN KEY ([ServiceCategoryId]) REFERENCES [ServiceCategories] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Products] (
    [Id] bigint NOT NULL IDENTITY,
    [ProductCode] nvarchar(40) NOT NULL,
    [Name] nvarchar(200) NOT NULL,
    [CategoryId] bigint NOT NULL,
    [UnitId] bigint NOT NULL,
    [ReorderLevel] decimal(18,3) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Products] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Products_ReorderLevel] CHECK ([ReorderLevel] >= 0),
    CONSTRAINT [FK_Products_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [Categories] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Products_Units_UnitId] FOREIGN KEY ([UnitId]) REFERENCES [Units] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [VehicleModels] (
    [Id] bigint NOT NULL IDENTITY,
    [VehicleBrandId] bigint NOT NULL,
    [Name] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleModels] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_VehicleModels_VehicleBrands_VehicleBrandId] FOREIGN KEY ([VehicleBrandId]) REFERENCES [VehicleBrands] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockCounts] (
    [Id] bigint NOT NULL IDENTITY,
    [CountNumber] nvarchar(40) NOT NULL,
    [WarehouseId] bigint NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [StartedAt] datetime2 NOT NULL,
    [CompletedAt] datetime2 NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockCounts] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_StockCounts_Warehouses_WarehouseId] FOREIGN KEY ([WarehouseId]) REFERENCES [Warehouses] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CustomerContacts] (
    [Id] bigint NOT NULL IDENTITY,
    [CustomerId] bigint NOT NULL,
    [ContactName] nvarchar(200) NOT NULL,
    [Phone] nvarchar(30) NULL,
    [Email] nvarchar(254) NULL,
    [Position] nvarchar(100) NULL,
    [IsPrimary] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CustomerContacts] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_CustomerContacts_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [MemberPoints] (
    [Id] bigint NOT NULL IDENTITY,
    [CustomerId] bigint NOT NULL,
    [Balance] decimal(18,2) NOT NULL,
    [ExpiresAt] datetime2 NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_MemberPoints] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_MemberPoints_Balance] CHECK ([Balance] >= 0),
    CONSTRAINT [FK_MemberPoints_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [AuditLogs] (
    [Id] bigint NOT NULL IDENTITY,
    [UserId] bigint NULL,
    [Action] nvarchar(100) NOT NULL,
    [EntityName] nvarchar(150) NOT NULL,
    [EntityId] nvarchar(100) NULL,
    [DetailsJson] nvarchar(max) NULL,
    [OccurredAt] datetime2 NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_AuditLogs] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_AuditLogs_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CashShifts] (
    [Id] bigint NOT NULL IDENTITY,
    [CashRegisterId] bigint NOT NULL,
    [OpenedByUserId] bigint NOT NULL,
    [OpenedAt] datetime2 NOT NULL,
    [OpeningAmount] decimal(18,2) NOT NULL,
    [ClosedByUserId] bigint NULL,
    [ClosedAt] datetime2 NULL,
    [Status] nvarchar(30) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CashShifts] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_CashShifts_OpeningAmount] CHECK ([OpeningAmount] >= 0),
    CONSTRAINT [FK_CashShifts_CashRegisters_CashRegisterId] FOREIGN KEY ([CashRegisterId]) REFERENCES [CashRegisters] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_CashShifts_Users_ClosedByUserId] FOREIGN KEY ([ClosedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_CashShifts_Users_OpenedByUserId] FOREIGN KEY ([OpenedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [PurchaseOrders] (
    [Id] bigint NOT NULL IDENTITY,
    [PurchaseOrderNumber] nvarchar(40) NOT NULL,
    [SupplierId] bigint NOT NULL,
    [OrderedAt] datetime2 NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [Subtotal] decimal(18,2) NOT NULL,
    [VatAmount] decimal(18,2) NOT NULL,
    [TotalAmount] decimal(18,2) NOT NULL,
    [CreatedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_PurchaseOrders] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_PurchaseOrders_Amounts] CHECK ([Subtotal] >= 0 AND [VatAmount] >= 0 AND [TotalAmount] >= 0),
    CONSTRAINT [FK_PurchaseOrders_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [Suppliers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_PurchaseOrders_Users_CreatedByUserId] FOREIGN KEY ([CreatedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockAdjustments] (
    [Id] bigint NOT NULL IDENTITY,
    [AdjustmentNumber] nvarchar(40) NOT NULL,
    [WarehouseId] bigint NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [Reason] nvarchar(1000) NOT NULL,
    [ApprovedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockAdjustments] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_StockAdjustments_Users_ApprovedByUserId] FOREIGN KEY ([ApprovedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockAdjustments_Warehouses_WarehouseId] FOREIGN KEY ([WarehouseId]) REFERENCES [Warehouses] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [UserRoles] (
    [Id] bigint NOT NULL IDENTITY,
    [UserId] bigint NOT NULL,
    [RoleId] bigint NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_UserRoles] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_UserRoles_Roles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [Roles] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_UserRoles_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [ServicePackageDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [ServicePackageId] bigint NOT NULL,
    [ServiceId] bigint NOT NULL,
    [Quantity] int NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ServicePackageDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ServicePackageDetails_Quantity] CHECK ([Quantity] > 0),
    CONSTRAINT [FK_ServicePackageDetails_ServicePackages_ServicePackageId] FOREIGN KEY ([ServicePackageId]) REFERENCES [ServicePackages] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_ServicePackageDetails_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [VehicleServicePrices] (
    [Id] bigint NOT NULL IDENTITY,
    [ServiceId] bigint NOT NULL,
    [VehicleTypeId] bigint NOT NULL,
    [Price] decimal(18,2) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleServicePrices] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_VehicleServicePrices_Price] CHECK ([Price] >= 0),
    CONSTRAINT [FK_VehicleServicePrices_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_VehicleServicePrices_VehicleTypes_VehicleTypeId] FOREIGN KEY ([VehicleTypeId]) REFERENCES [VehicleTypes] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [ProductBarcodes] (
    [Id] bigint NOT NULL IDENTITY,
    [ProductId] bigint NOT NULL,
    [Barcode] nvarchar(100) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ProductBarcodes] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ProductBarcodes_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [ProductPrices] (
    [Id] bigint NOT NULL IDENTITY,
    [ProductId] bigint NOT NULL,
    [CostPrice] decimal(18,2) NOT NULL,
    [SellingPrice] decimal(18,2) NOT NULL,
    [EffectiveFrom] datetime2 NOT NULL,
    [EffectiveTo] datetime2 NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ProductPrices] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ProductPrices_Amounts] CHECK ([CostPrice] >= 0 AND [SellingPrice] >= 0),
    CONSTRAINT [CK_ProductPrices_EffectiveRange] CHECK ([EffectiveTo] IS NULL OR [EffectiveTo] >= [EffectiveFrom]),
    CONSTRAINT [FK_ProductPrices_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [PromotionDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [PromotionId] bigint NOT NULL,
    [ProductId] bigint NULL,
    [ServiceId] bigint NULL,
    [MinimumQuantity] decimal(18,3) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_PromotionDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_PromotionDetails_Item] CHECK (([ProductId] IS NOT NULL AND [ServiceId] IS NULL) OR ([ProductId] IS NULL AND [ServiceId] IS NOT NULL)),
    CONSTRAINT [FK_PromotionDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_PromotionDetails_Promotions_PromotionId] FOREIGN KEY ([PromotionId]) REFERENCES [Promotions] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_PromotionDetails_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [ServiceProductRequirements] (
    [Id] bigint NOT NULL IDENTITY,
    [ServiceId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [Quantity] decimal(18,3) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_ServiceProductRequirements] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_ServiceProductRequirements_Quantity] CHECK ([Quantity] > 0),
    CONSTRAINT [FK_ServiceProductRequirements_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_ServiceProductRequirements_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockBalances] (
    [Id] bigint NOT NULL IDENTITY,
    [WarehouseId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [QuantityOnHand] decimal(18,3) NOT NULL,
    [QuantityReserved] decimal(18,3) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockBalances] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_StockBalances_Quantities] CHECK ([QuantityOnHand] >= 0 AND [QuantityReserved] >= 0 AND [QuantityReserved] <= [QuantityOnHand]),
    CONSTRAINT [FK_StockBalances_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockBalances_Warehouses_WarehouseId] FOREIGN KEY ([WarehouseId]) REFERENCES [Warehouses] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Vehicles] (
    [Id] bigint NOT NULL IDENTITY,
    [CustomerId] bigint NOT NULL,
    [VehicleBrandId] bigint NOT NULL,
    [VehicleModelId] bigint NOT NULL,
    [VehicleTypeId] bigint NOT NULL,
    [LicensePlate] nvarchar(30) NOT NULL,
    [LicenseProvince] nvarchar(100) NOT NULL,
    [ModelYear] int NULL,
    [Color] nvarchar(50) NULL,
    [Vin] nvarchar(50) NULL,
    [EngineNumber] nvarchar(50) NULL,
    [LatestOdometer] int NOT NULL,
    [IsActive] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Vehicles] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Vehicles_LatestOdometer] CHECK ([LatestOdometer] >= 0),
    CONSTRAINT [CK_Vehicles_ModelYear] CHECK ([ModelYear] IS NULL OR [ModelYear] BETWEEN 1886 AND 2200),
    CONSTRAINT [FK_Vehicles_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehicles_VehicleBrands_VehicleBrandId] FOREIGN KEY ([VehicleBrandId]) REFERENCES [VehicleBrands] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehicles_VehicleModels_VehicleModelId] FOREIGN KEY ([VehicleModelId]) REFERENCES [VehicleModels] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Vehicles_VehicleTypes_VehicleTypeId] FOREIGN KEY ([VehicleTypeId]) REFERENCES [VehicleTypes] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockCountDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [StockCountId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [SystemQuantity] decimal(18,3) NOT NULL,
    [CountedQuantity] decimal(18,3) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockCountDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_StockCountDetails_Amounts] CHECK ([SystemQuantity] >= 0 AND [CountedQuantity] >= 0),
    CONSTRAINT [FK_StockCountDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockCountDetails_StockCounts_StockCountId] FOREIGN KEY ([StockCountId]) REFERENCES [StockCounts] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CashClosings] (
    [Id] bigint NOT NULL IDENTITY,
    [ClosingNumber] nvarchar(450) NOT NULL,
    [CashShiftId] bigint NOT NULL,
    [ClosedAt] datetime2 NOT NULL,
    [ExpectedAmount] decimal(18,2) NOT NULL,
    [CountedAmount] decimal(18,2) NOT NULL,
    [ClosedByUserId] bigint NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CashClosings] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_CashClosings_Amounts] CHECK ([ExpectedAmount] >= 0 AND [CountedAmount] >= 0),
    CONSTRAINT [FK_CashClosings_CashShifts_CashShiftId] FOREIGN KEY ([CashShiftId]) REFERENCES [CashShifts] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_CashClosings_Users_ClosedByUserId] FOREIGN KEY ([ClosedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [GoodsReceipts] (
    [Id] bigint NOT NULL IDENTITY,
    [GoodsReceiptNumber] nvarchar(40) NOT NULL,
    [SupplierId] bigint NOT NULL,
    [PurchaseOrderId] bigint NULL,
    [WarehouseId] bigint NOT NULL,
    [ReceivedAt] datetime2 NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [ReceivedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_GoodsReceipts] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_GoodsReceipts_PurchaseOrders_PurchaseOrderId] FOREIGN KEY ([PurchaseOrderId]) REFERENCES [PurchaseOrders] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceipts_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [Suppliers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceipts_Users_ReceivedByUserId] FOREIGN KEY ([ReceivedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceipts_Warehouses_WarehouseId] FOREIGN KEY ([WarehouseId]) REFERENCES [Warehouses] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [PurchaseOrderDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [PurchaseOrderId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [QuantityOrdered] decimal(18,3) NOT NULL,
    [QuantityReceived] decimal(18,3) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [LineTotal] decimal(18,2) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_PurchaseOrderDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_PurchaseOrderDetails_Cost] CHECK ([UnitCost] >= 0 AND [LineTotal] >= 0),
    CONSTRAINT [CK_PurchaseOrderDetails_Quantity] CHECK ([QuantityOrdered] > 0 AND [QuantityReceived] >= 0 AND [QuantityReceived] <= [QuantityOrdered]),
    CONSTRAINT [FK_PurchaseOrderDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_PurchaseOrderDetails_PurchaseOrders_PurchaseOrderId] FOREIGN KEY ([PurchaseOrderId]) REFERENCES [PurchaseOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Appointments] (
    [Id] bigint NOT NULL IDENTITY,
    [AppointmentNumber] nvarchar(40) NOT NULL,
    [CustomerId] bigint NOT NULL,
    [VehicleId] bigint NOT NULL,
    [StartsAt] datetime2 NOT NULL,
    [EndsAt] datetime2 NOT NULL,
    [AssignedEmployeeId] bigint NULL,
    [Status] nvarchar(30) NOT NULL,
    [Notes] nvarchar(1000) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Appointments] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Appointments_Status] CHECK ([Status] IN ('Scheduled', 'Confirmed', 'CheckedIn', 'Completed', 'Cancelled', 'NoShow')),
    CONSTRAINT [CK_Appointments_TimeRange] CHECK ([EndsAt] > [StartsAt]),
    CONSTRAINT [FK_Appointments_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Appointments_Employees_AssignedEmployeeId] FOREIGN KEY ([AssignedEmployeeId]) REFERENCES [Employees] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Appointments_Vehicles_VehicleId] FOREIGN KEY ([VehicleId]) REFERENCES [Vehicles] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CashClosingDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [CashClosingId] bigint NOT NULL,
    [PaymentMethodId] bigint NOT NULL,
    [ExpectedAmount] decimal(18,2) NOT NULL,
    [CountedAmount] decimal(18,2) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CashClosingDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_CashClosingDetails_Amounts] CHECK ([ExpectedAmount] >= 0 AND [CountedAmount] >= 0),
    CONSTRAINT [FK_CashClosingDetails_CashClosings_CashClosingId] FOREIGN KEY ([CashClosingId]) REFERENCES [CashClosings] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_CashClosingDetails_PaymentMethods_PaymentMethodId] FOREIGN KEY ([PaymentMethodId]) REFERENCES [PaymentMethods] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [AppointmentDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [AppointmentId] bigint NOT NULL,
    [ServiceId] bigint NOT NULL,
    [Notes] nvarchar(500) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_AppointmentDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_AppointmentDetails_Appointments_AppointmentId] FOREIGN KEY ([AppointmentId]) REFERENCES [Appointments] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_AppointmentDetails_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [VehicleInspections] (
    [Id] bigint NOT NULL IDENTITY,
    [VehicleId] bigint NOT NULL,
    [AppointmentId] bigint NULL,
    [ReceivedByEmployeeId] bigint NOT NULL,
    [ReceivedAt] datetime2 NOT NULL,
    [Odometer] int NOT NULL,
    [FuelLevel] decimal(5,2) NULL,
    [ConditionNotes] nvarchar(2000) NULL,
    [Accessories] nvarchar(1000) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleInspections] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_VehicleInspections_FuelLevel] CHECK ([FuelLevel] IS NULL OR [FuelLevel] BETWEEN 0 AND 100),
    CONSTRAINT [CK_VehicleInspections_Odometer] CHECK ([Odometer] >= 0),
    CONSTRAINT [FK_VehicleInspections_Appointments_AppointmentId] FOREIGN KEY ([AppointmentId]) REFERENCES [Appointments] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_VehicleInspections_Employees_ReceivedByEmployeeId] FOREIGN KEY ([ReceivedByEmployeeId]) REFERENCES [Employees] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_VehicleInspections_Vehicles_VehicleId] FOREIGN KEY ([VehicleId]) REFERENCES [Vehicles] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [VehicleInspectionPhotos] (
    [Id] bigint NOT NULL IDENTITY,
    [VehicleInspectionId] bigint NOT NULL,
    [FilePath] nvarchar(1000) NOT NULL,
    [Caption] nvarchar(300) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_VehicleInspectionPhotos] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_VehicleInspectionPhotos_VehicleInspections_VehicleInspectionId] FOREIGN KEY ([VehicleInspectionId]) REFERENCES [VehicleInspections] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [WorkOrders] (
    [Id] bigint NOT NULL IDENTITY,
    [WorkOrderNumber] nvarchar(40) NOT NULL,
    [CustomerId] bigint NOT NULL,
    [VehicleId] bigint NOT NULL,
    [AppointmentId] bigint NULL,
    [VehicleInspectionId] bigint NULL,
    [OpenedAt] datetime2 NOT NULL,
    [ClosedAt] datetime2 NULL,
    [Status] nvarchar(30) NOT NULL,
    [PaymentStatus] nvarchar(30) NOT NULL,
    [DeliveryStatus] nvarchar(30) NOT NULL,
    [Subtotal] decimal(18,2) NOT NULL,
    [DiscountAmount] decimal(18,2) NOT NULL,
    [VatAmount] decimal(18,2) NOT NULL,
    [TotalAmount] decimal(18,2) NOT NULL,
    [CustomerApprovedEstimate] bit NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_WorkOrders] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_WorkOrders_Amounts] CHECK ([Subtotal] >= 0 AND [DiscountAmount] >= 0 AND [VatAmount] >= 0 AND [TotalAmount] >= 0),
    CONSTRAINT [CK_WorkOrders_DeliveryStatus] CHECK ([DeliveryStatus] IN ('NotReady', 'Ready', 'Delivered')),
    CONSTRAINT [CK_WorkOrders_PaymentStatus] CHECK ([PaymentStatus] IN ('Unpaid', 'PartiallyPaid', 'Paid', 'Refunded')),
    CONSTRAINT [CK_WorkOrders_Status] CHECK ([Status] IN ('Open', 'Inspecting', 'AwaitingApproval', 'InProgress', 'Completed', 'Cancelled')),
    CONSTRAINT [FK_WorkOrders_Appointments_AppointmentId] FOREIGN KEY ([AppointmentId]) REFERENCES [Appointments] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrders_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrders_VehicleInspections_VehicleInspectionId] FOREIGN KEY ([VehicleInspectionId]) REFERENCES [VehicleInspections] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrders_Vehicles_VehicleId] FOREIGN KEY ([VehicleId]) REFERENCES [Vehicles] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [Sales] (
    [Id] bigint NOT NULL IDENTITY,
    [SaleNumber] nvarchar(40) NOT NULL,
    [CustomerId] bigint NULL,
    [WorkOrderId] bigint NULL,
    [SoldAt] datetime2 NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [Subtotal] decimal(18,2) NOT NULL,
    [DiscountAmount] decimal(18,2) NOT NULL,
    [VatAmount] decimal(18,2) NOT NULL,
    [TotalAmount] decimal(18,2) NOT NULL,
    [CreatedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_Sales] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_Sales_Amounts] CHECK ([Subtotal] >= 0 AND [DiscountAmount] >= 0 AND [VatAmount] >= 0 AND [TotalAmount] >= 0),
    CONSTRAINT [FK_Sales_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Sales_Users_CreatedByUserId] FOREIGN KEY ([CreatedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_Sales_WorkOrders_WorkOrderId] FOREIGN KEY ([WorkOrderId]) REFERENCES [WorkOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockTransactions] (
    [Id] bigint NOT NULL IDENTITY,
    [TransactionNumber] nvarchar(40) NOT NULL,
    [WarehouseId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [TransactionType] nvarchar(30) NOT NULL,
    [Quantity] decimal(18,3) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [WorkOrderId] bigint NULL,
    [SourceDocumentType] nvarchar(40) NULL,
    [SourceDocumentId] bigint NULL,
    [TransactionAt] datetime2 NOT NULL,
    [CreatedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockTransactions] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_StockTransactions_Quantity] CHECK ([Quantity] <> 0 AND [UnitCost] >= 0),
    CONSTRAINT [FK_StockTransactions_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockTransactions_Users_CreatedByUserId] FOREIGN KEY ([CreatedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockTransactions_Warehouses_WarehouseId] FOREIGN KEY ([WarehouseId]) REFERENCES [Warehouses] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockTransactions_WorkOrders_WorkOrderId] FOREIGN KEY ([WorkOrderId]) REFERENCES [WorkOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [WorkOrderAssignments] (
    [Id] bigint NOT NULL IDENTITY,
    [WorkOrderId] bigint NOT NULL,
    [EmployeeId] bigint NOT NULL,
    [AssignedAt] datetime2 NOT NULL,
    [CompletedAt] datetime2 NULL,
    [Notes] nvarchar(1000) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_WorkOrderAssignments] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_WorkOrderAssignments_CompletedAt] CHECK ([CompletedAt] IS NULL OR [CompletedAt] >= [AssignedAt]),
    CONSTRAINT [FK_WorkOrderAssignments_Employees_EmployeeId] FOREIGN KEY ([EmployeeId]) REFERENCES [Employees] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrderAssignments_WorkOrders_WorkOrderId] FOREIGN KEY ([WorkOrderId]) REFERENCES [WorkOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [WorkOrderStatusHistories] (
    [Id] bigint NOT NULL IDENTITY,
    [WorkOrderId] bigint NOT NULL,
    [PreviousStatus] nvarchar(30) NOT NULL,
    [NewStatus] nvarchar(30) NOT NULL,
    [ChangedByUserId] bigint NULL,
    [ChangedAt] datetime2 NOT NULL,
    [Reason] nvarchar(1000) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_WorkOrderStatusHistories] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_WorkOrderStatusHistories_Users_ChangedByUserId] FOREIGN KEY ([ChangedByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrderStatusHistories_WorkOrders_WorkOrderId] FOREIGN KEY ([WorkOrderId]) REFERENCES [WorkOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [MemberPointTransactions] (
    [Id] bigint NOT NULL IDENTITY,
    [CustomerId] bigint NOT NULL,
    [SaleId] bigint NULL,
    [Points] decimal(18,2) NOT NULL,
    [TransactionType] nvarchar(max) NOT NULL,
    [Description] nvarchar(max) NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_MemberPointTransactions] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_MemberPointTransactions_Points] CHECK ([Points] <> 0),
    CONSTRAINT [FK_MemberPointTransactions_Customers_CustomerId] FOREIGN KEY ([CustomerId]) REFERENCES [Customers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_MemberPointTransactions_Sales_SaleId] FOREIGN KEY ([SaleId]) REFERENCES [Sales] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [SaleCancellations] (
    [Id] bigint NOT NULL IDENTITY,
    [SaleId] bigint NOT NULL,
    [CancelledAt] datetime2 NOT NULL,
    [Reason] nvarchar(1000) NOT NULL,
    [CancelledByUserId] bigint NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SaleCancellations] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_SaleCancellations_Sales_SaleId] FOREIGN KEY ([SaleId]) REFERENCES [Sales] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SaleCancellations_Users_CancelledByUserId] FOREIGN KEY ([CancelledByUserId]) REFERENCES [Users] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [SaleDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [SaleId] bigint NOT NULL,
    [ProductId] bigint NULL,
    [ServiceId] bigint NULL,
    [Description] nvarchar(500) NOT NULL,
    [Quantity] decimal(18,3) NOT NULL,
    [UnitPrice] decimal(18,2) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [DiscountAmount] decimal(18,2) NOT NULL,
    [VatAmount] decimal(18,2) NOT NULL,
    [LineTotal] decimal(18,2) NOT NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SaleDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_SaleDetails_Amounts] CHECK ([Quantity] > 0 AND [UnitPrice] >= 0 AND [UnitCost] >= 0 AND [DiscountAmount] >= 0 AND [VatAmount] >= 0 AND [LineTotal] >= 0),
    CONSTRAINT [CK_SaleDetails_Item] CHECK (([ProductId] IS NOT NULL AND [ServiceId] IS NULL) OR ([ProductId] IS NULL AND [ServiceId] IS NOT NULL)),
    CONSTRAINT [FK_SaleDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SaleDetails_Sales_SaleId] FOREIGN KEY ([SaleId]) REFERENCES [Sales] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SaleDetails_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [SalePayments] (
    [Id] bigint NOT NULL IDENTITY,
    [SaleId] bigint NOT NULL,
    [PaymentMethodId] bigint NOT NULL,
    [Amount] decimal(18,2) NOT NULL,
    [PaidAt] datetime2 NOT NULL,
    [ReferenceNumber] nvarchar(100) NULL,
    [CashShiftId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SalePayments] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_SalePayments_Amount] CHECK ([Amount] > 0),
    CONSTRAINT [FK_SalePayments_CashShifts_CashShiftId] FOREIGN KEY ([CashShiftId]) REFERENCES [CashShifts] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SalePayments_PaymentMethods_PaymentMethodId] FOREIGN KEY ([PaymentMethodId]) REFERENCES [PaymentMethods] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SalePayments_Sales_SaleId] FOREIGN KEY ([SaleId]) REFERENCES [Sales] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [SaleReturns] (
    [Id] bigint NOT NULL IDENTITY,
    [ReturnNumber] nvarchar(40) NOT NULL,
    [SaleId] bigint NOT NULL,
    [ReturnedAt] datetime2 NOT NULL,
    [Reason] nvarchar(1000) NOT NULL,
    [Status] nvarchar(30) NOT NULL,
    [CreatedByUserId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SaleReturns] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_SaleReturns_Sales_SaleId] FOREIGN KEY ([SaleId]) REFERENCES [Sales] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [GoodsReceiptDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [GoodsReceiptId] bigint NOT NULL,
    [PurchaseOrderDetailId] bigint NULL,
    [ProductId] bigint NOT NULL,
    [QuantityReceived] decimal(18,3) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [StockTransactionId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_GoodsReceiptDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_GoodsReceiptDetails_Amounts] CHECK ([QuantityReceived] > 0 AND [UnitCost] >= 0),
    CONSTRAINT [FK_GoodsReceiptDetails_GoodsReceipts_GoodsReceiptId] FOREIGN KEY ([GoodsReceiptId]) REFERENCES [GoodsReceipts] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceiptDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceiptDetails_PurchaseOrderDetails_PurchaseOrderDetailId] FOREIGN KEY ([PurchaseOrderDetailId]) REFERENCES [PurchaseOrderDetails] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_GoodsReceiptDetails_StockTransactions_StockTransactionId] FOREIGN KEY ([StockTransactionId]) REFERENCES [StockTransactions] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [StockAdjustmentDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [StockAdjustmentId] bigint NOT NULL,
    [ProductId] bigint NOT NULL,
    [SystemQuantity] decimal(18,3) NOT NULL,
    [CountedQuantity] decimal(18,3) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [StockTransactionId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_StockAdjustmentDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_StockAdjustmentDetails_Amounts] CHECK ([SystemQuantity] >= 0 AND [CountedQuantity] >= 0 AND [UnitCost] >= 0),
    CONSTRAINT [FK_StockAdjustmentDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockAdjustmentDetails_StockAdjustments_StockAdjustmentId] FOREIGN KEY ([StockAdjustmentId]) REFERENCES [StockAdjustments] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_StockAdjustmentDetails_StockTransactions_StockTransactionId] FOREIGN KEY ([StockTransactionId]) REFERENCES [StockTransactions] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [WorkOrderDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [WorkOrderId] bigint NOT NULL,
    [ServiceId] bigint NULL,
    [ProductId] bigint NULL,
    [Description] nvarchar(500) NOT NULL,
    [Quantity] decimal(18,3) NOT NULL,
    [UnitPrice] decimal(18,2) NOT NULL,
    [UnitCost] decimal(18,2) NOT NULL,
    [DiscountAmount] decimal(18,2) NOT NULL,
    [LineTotal] decimal(18,2) NOT NULL,
    [InspectionResult] nvarchar(2000) NULL,
    [StockTransactionId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_WorkOrderDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_WorkOrderDetails_Prices] CHECK ([UnitPrice] >= 0 AND [UnitCost] >= 0 AND [LineTotal] >= 0),
    CONSTRAINT [CK_WorkOrderDetails_Quantity] CHECK ([Quantity] > 0),
    CONSTRAINT [FK_WorkOrderDetails_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [Products] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrderDetails_Services_ServiceId] FOREIGN KEY ([ServiceId]) REFERENCES [Services] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrderDetails_StockTransactions_StockTransactionId] FOREIGN KEY ([StockTransactionId]) REFERENCES [StockTransactions] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_WorkOrderDetails_WorkOrders_WorkOrderId] FOREIGN KEY ([WorkOrderId]) REFERENCES [WorkOrders] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [CashTransactions] (
    [Id] bigint NOT NULL IDENTITY,
    [CashShiftId] bigint NOT NULL,
    [TransactionType] nvarchar(30) NOT NULL,
    [Amount] decimal(18,2) NOT NULL,
    [Description] nvarchar(500) NOT NULL,
    [TransactionAt] datetime2 NOT NULL,
    [SalePaymentId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_CashTransactions] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_CashTransactions_Amount] CHECK ([Amount] > 0),
    CONSTRAINT [FK_CashTransactions_CashShifts_CashShiftId] FOREIGN KEY ([CashShiftId]) REFERENCES [CashShifts] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_CashTransactions_SalePayments_SalePaymentId] FOREIGN KEY ([SalePaymentId]) REFERENCES [SalePayments] ([Id]) ON DELETE NO ACTION
);


CREATE TABLE [SaleReturnDetails] (
    [Id] bigint NOT NULL IDENTITY,
    [SaleReturnId] bigint NOT NULL,
    [SaleDetailId] bigint NOT NULL,
    [Quantity] decimal(18,3) NOT NULL,
    [UnitRefundAmount] decimal(18,2) NOT NULL,
    [StockTransactionId] bigint NULL,
    [CreatedAt] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [UpdatedAt] datetime2 NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_SaleReturnDetails] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_SaleReturnDetails_Amounts] CHECK ([Quantity] > 0 AND [UnitRefundAmount] >= 0),
    CONSTRAINT [FK_SaleReturnDetails_SaleDetails_SaleDetailId] FOREIGN KEY ([SaleDetailId]) REFERENCES [SaleDetails] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SaleReturnDetails_SaleReturns_SaleReturnId] FOREIGN KEY ([SaleReturnId]) REFERENCES [SaleReturns] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_SaleReturnDetails_StockTransactions_StockTransactionId] FOREIGN KEY ([StockTransactionId]) REFERENCES [StockTransactions] ([Id]) ON DELETE NO ACTION
);


CREATE UNIQUE INDEX [IX_AppointmentDetails_AppointmentId_ServiceId] ON [AppointmentDetails] ([AppointmentId], [ServiceId]);


CREATE INDEX [IX_AppointmentDetails_ServiceId] ON [AppointmentDetails] ([ServiceId]);


CREATE UNIQUE INDEX [IX_Appointments_AppointmentNumber] ON [Appointments] ([AppointmentNumber]);


CREATE INDEX [IX_Appointments_AssignedEmployeeId] ON [Appointments] ([AssignedEmployeeId]);


CREATE INDEX [IX_Appointments_CustomerId] ON [Appointments] ([CustomerId]);


CREATE INDEX [IX_Appointments_StartsAt_EndsAt_AssignedEmployeeId] ON [Appointments] ([StartsAt], [EndsAt], [AssignedEmployeeId]);


CREATE INDEX [IX_Appointments_VehicleId_StartsAt_EndsAt] ON [Appointments] ([VehicleId], [StartsAt], [EndsAt]);


CREATE INDEX [IX_AuditLogs_EntityName_EntityId_OccurredAt] ON [AuditLogs] ([EntityName], [EntityId], [OccurredAt]);


CREATE INDEX [IX_AuditLogs_UserId] ON [AuditLogs] ([UserId]);


CREATE INDEX [IX_CashClosingDetails_CashClosingId] ON [CashClosingDetails] ([CashClosingId]);


CREATE INDEX [IX_CashClosingDetails_PaymentMethodId] ON [CashClosingDetails] ([PaymentMethodId]);


CREATE UNIQUE INDEX [IX_CashClosings_CashShiftId] ON [CashClosings] ([CashShiftId]);


CREATE INDEX [IX_CashClosings_ClosedByUserId] ON [CashClosings] ([ClosedByUserId]);


CREATE UNIQUE INDEX [IX_CashClosings_ClosingNumber] ON [CashClosings] ([ClosingNumber]);


CREATE UNIQUE INDEX [IX_CashRegisters_Code] ON [CashRegisters] ([Code]);


CREATE UNIQUE INDEX [IX_CashShifts_CashRegisterId] ON [CashShifts] ([CashRegisterId]) WHERE [Status] = 'Open';


CREATE INDEX [IX_CashShifts_ClosedByUserId] ON [CashShifts] ([ClosedByUserId]);


CREATE INDEX [IX_CashShifts_OpenedByUserId] ON [CashShifts] ([OpenedByUserId]);


CREATE INDEX [IX_CashTransactions_CashShiftId] ON [CashTransactions] ([CashShiftId]);


CREATE INDEX [IX_CashTransactions_SalePaymentId] ON [CashTransactions] ([SalePaymentId]);


CREATE UNIQUE INDEX [IX_Categories_Name] ON [Categories] ([Name]);


CREATE INDEX [IX_Categories_ParentCategoryId] ON [Categories] ([ParentCategoryId]);


CREATE INDEX [IX_CustomerContacts_CustomerId] ON [CustomerContacts] ([CustomerId]);


CREATE UNIQUE INDEX [IX_CustomerGroups_Name] ON [CustomerGroups] ([Name]);


CREATE UNIQUE INDEX [IX_Customers_CustomerCode] ON [Customers] ([CustomerCode]);


CREATE INDEX [IX_Customers_CustomerGroupId] ON [Customers] ([CustomerGroupId]);


CREATE INDEX [IX_Customers_DisplayName] ON [Customers] ([DisplayName]);


CREATE INDEX [IX_Customers_Phone] ON [Customers] ([Phone]);


CREATE UNIQUE INDEX [IX_DocumentSequences_DocumentType] ON [DocumentSequences] ([DocumentType]);


CREATE UNIQUE INDEX [IX_Employees_EmployeeNumber] ON [Employees] ([EmployeeNumber]);


CREATE INDEX [IX_GoodsReceiptDetails_GoodsReceiptId] ON [GoodsReceiptDetails] ([GoodsReceiptId]);


CREATE INDEX [IX_GoodsReceiptDetails_ProductId] ON [GoodsReceiptDetails] ([ProductId]);


CREATE INDEX [IX_GoodsReceiptDetails_PurchaseOrderDetailId] ON [GoodsReceiptDetails] ([PurchaseOrderDetailId]);


CREATE INDEX [IX_GoodsReceiptDetails_StockTransactionId] ON [GoodsReceiptDetails] ([StockTransactionId]);


CREATE UNIQUE INDEX [IX_GoodsReceipts_GoodsReceiptNumber] ON [GoodsReceipts] ([GoodsReceiptNumber]);


CREATE INDEX [IX_GoodsReceipts_PurchaseOrderId] ON [GoodsReceipts] ([PurchaseOrderId]);


CREATE INDEX [IX_GoodsReceipts_ReceivedByUserId] ON [GoodsReceipts] ([ReceivedByUserId]);


CREATE INDEX [IX_GoodsReceipts_SupplierId] ON [GoodsReceipts] ([SupplierId]);


CREATE INDEX [IX_GoodsReceipts_WarehouseId] ON [GoodsReceipts] ([WarehouseId]);


CREATE UNIQUE INDEX [IX_MemberPoints_CustomerId] ON [MemberPoints] ([CustomerId]);


CREATE INDEX [IX_MemberPointTransactions_CustomerId] ON [MemberPointTransactions] ([CustomerId]);


CREATE INDEX [IX_MemberPointTransactions_SaleId] ON [MemberPointTransactions] ([SaleId]);


CREATE UNIQUE INDEX [IX_PaymentMethods_Code] ON [PaymentMethods] ([Code]);


CREATE UNIQUE INDEX [IX_Permissions_Code] ON [Permissions] ([Code]);


CREATE UNIQUE INDEX [IX_ProductBarcodes_Barcode] ON [ProductBarcodes] ([Barcode]);


CREATE INDEX [IX_ProductBarcodes_ProductId] ON [ProductBarcodes] ([ProductId]);


CREATE INDEX [IX_ProductPrices_ProductId] ON [ProductPrices] ([ProductId]);


CREATE INDEX [IX_Products_CategoryId] ON [Products] ([CategoryId]);


CREATE UNIQUE INDEX [IX_Products_ProductCode] ON [Products] ([ProductCode]);


CREATE INDEX [IX_Products_UnitId] ON [Products] ([UnitId]);


CREATE INDEX [IX_PromotionDetails_ProductId] ON [PromotionDetails] ([ProductId]);


CREATE INDEX [IX_PromotionDetails_PromotionId] ON [PromotionDetails] ([PromotionId]);


CREATE INDEX [IX_PromotionDetails_ServiceId] ON [PromotionDetails] ([ServiceId]);


CREATE UNIQUE INDEX [IX_Promotions_Code] ON [Promotions] ([Code]);


CREATE INDEX [IX_PurchaseOrderDetails_ProductId] ON [PurchaseOrderDetails] ([ProductId]);


CREATE INDEX [IX_PurchaseOrderDetails_PurchaseOrderId] ON [PurchaseOrderDetails] ([PurchaseOrderId]);


CREATE INDEX [IX_PurchaseOrders_CreatedByUserId] ON [PurchaseOrders] ([CreatedByUserId]);


CREATE UNIQUE INDEX [IX_PurchaseOrders_PurchaseOrderNumber] ON [PurchaseOrders] ([PurchaseOrderNumber]);


CREATE INDEX [IX_PurchaseOrders_SupplierId] ON [PurchaseOrders] ([SupplierId]);


CREATE INDEX [IX_RolePermissions_PermissionId] ON [RolePermissions] ([PermissionId]);


CREATE UNIQUE INDEX [IX_RolePermissions_RoleId_PermissionId] ON [RolePermissions] ([RoleId], [PermissionId]);


CREATE UNIQUE INDEX [IX_Roles_Code] ON [Roles] ([Code]);


CREATE INDEX [IX_SaleCancellations_CancelledByUserId] ON [SaleCancellations] ([CancelledByUserId]);


CREATE UNIQUE INDEX [IX_SaleCancellations_SaleId] ON [SaleCancellations] ([SaleId]);


CREATE INDEX [IX_SaleDetails_ProductId] ON [SaleDetails] ([ProductId]);


CREATE INDEX [IX_SaleDetails_SaleId] ON [SaleDetails] ([SaleId]);


CREATE INDEX [IX_SaleDetails_ServiceId] ON [SaleDetails] ([ServiceId]);


CREATE INDEX [IX_SalePayments_CashShiftId] ON [SalePayments] ([CashShiftId]);


CREATE INDEX [IX_SalePayments_PaymentMethodId] ON [SalePayments] ([PaymentMethodId]);


CREATE UNIQUE INDEX [IX_SalePayments_SaleId_ReferenceNumber] ON [SalePayments] ([SaleId], [ReferenceNumber]) WHERE [ReferenceNumber] IS NOT NULL;


CREATE INDEX [IX_SaleReturnDetails_SaleDetailId] ON [SaleReturnDetails] ([SaleDetailId]);


CREATE INDEX [IX_SaleReturnDetails_SaleReturnId] ON [SaleReturnDetails] ([SaleReturnId]);


CREATE INDEX [IX_SaleReturnDetails_StockTransactionId] ON [SaleReturnDetails] ([StockTransactionId]);


CREATE UNIQUE INDEX [IX_SaleReturns_ReturnNumber] ON [SaleReturns] ([ReturnNumber]);


CREATE INDEX [IX_SaleReturns_SaleId] ON [SaleReturns] ([SaleId]);


CREATE INDEX [IX_Sales_CreatedByUserId] ON [Sales] ([CreatedByUserId]);


CREATE INDEX [IX_Sales_CustomerId] ON [Sales] ([CustomerId]);


CREATE UNIQUE INDEX [IX_Sales_SaleNumber] ON [Sales] ([SaleNumber]);


CREATE UNIQUE INDEX [IX_Sales_WorkOrderId] ON [Sales] ([WorkOrderId]) WHERE [WorkOrderId] IS NOT NULL;


CREATE INDEX [IX_ServicePackageDetails_ServiceId] ON [ServicePackageDetails] ([ServiceId]);


CREATE UNIQUE INDEX [IX_ServicePackageDetails_ServicePackageId_ServiceId] ON [ServicePackageDetails] ([ServicePackageId], [ServiceId]);


CREATE UNIQUE INDEX [IX_ServicePackages_Code] ON [ServicePackages] ([Code]);


CREATE INDEX [IX_ServiceProductRequirements_ProductId] ON [ServiceProductRequirements] ([ProductId]);


CREATE UNIQUE INDEX [IX_ServiceProductRequirements_ServiceId_ProductId] ON [ServiceProductRequirements] ([ServiceId], [ProductId]);


CREATE UNIQUE INDEX [IX_Services_Code] ON [Services] ([Code]);


CREATE INDEX [IX_Services_ServiceCategoryId] ON [Services] ([ServiceCategoryId]);


CREATE INDEX [IX_StockAdjustmentDetails_ProductId] ON [StockAdjustmentDetails] ([ProductId]);


CREATE INDEX [IX_StockAdjustmentDetails_StockAdjustmentId] ON [StockAdjustmentDetails] ([StockAdjustmentId]);


CREATE INDEX [IX_StockAdjustmentDetails_StockTransactionId] ON [StockAdjustmentDetails] ([StockTransactionId]);


CREATE UNIQUE INDEX [IX_StockAdjustments_AdjustmentNumber] ON [StockAdjustments] ([AdjustmentNumber]);


CREATE INDEX [IX_StockAdjustments_ApprovedByUserId] ON [StockAdjustments] ([ApprovedByUserId]);


CREATE INDEX [IX_StockAdjustments_WarehouseId] ON [StockAdjustments] ([WarehouseId]);


CREATE INDEX [IX_StockBalances_ProductId] ON [StockBalances] ([ProductId]);


CREATE UNIQUE INDEX [IX_StockBalances_WarehouseId_ProductId] ON [StockBalances] ([WarehouseId], [ProductId]);


CREATE INDEX [IX_StockCountDetails_ProductId] ON [StockCountDetails] ([ProductId]);


CREATE INDEX [IX_StockCountDetails_StockCountId] ON [StockCountDetails] ([StockCountId]);


CREATE UNIQUE INDEX [IX_StockCounts_CountNumber] ON [StockCounts] ([CountNumber]);


CREATE INDEX [IX_StockCounts_WarehouseId] ON [StockCounts] ([WarehouseId]);


CREATE INDEX [IX_StockTransactions_CreatedByUserId] ON [StockTransactions] ([CreatedByUserId]);


CREATE INDEX [IX_StockTransactions_ProductId] ON [StockTransactions] ([ProductId]);


CREATE UNIQUE INDEX [IX_StockTransactions_SourceDocumentType_SourceDocumentId_ProductId] ON [StockTransactions] ([SourceDocumentType], [SourceDocumentId], [ProductId]) WHERE [SourceDocumentType] IS NOT NULL AND [SourceDocumentId] IS NOT NULL;


CREATE UNIQUE INDEX [IX_StockTransactions_TransactionNumber] ON [StockTransactions] ([TransactionNumber]);


CREATE INDEX [IX_StockTransactions_WarehouseId] ON [StockTransactions] ([WarehouseId]);


CREATE INDEX [IX_StockTransactions_WorkOrderId] ON [StockTransactions] ([WorkOrderId]);


CREATE UNIQUE INDEX [IX_Suppliers_SupplierCode] ON [Suppliers] ([SupplierCode]);


CREATE UNIQUE INDEX [IX_SystemSettings_SettingKey] ON [SystemSettings] ([SettingKey]);


CREATE UNIQUE INDEX [IX_Units_Code] ON [Units] ([Code]);


CREATE INDEX [IX_UserRoles_RoleId] ON [UserRoles] ([RoleId]);


CREATE UNIQUE INDEX [IX_UserRoles_UserId_RoleId] ON [UserRoles] ([UserId], [RoleId]);


CREATE UNIQUE INDEX [IX_Users_EmployeeId] ON [Users] ([EmployeeId]) WHERE [EmployeeId] IS NOT NULL;


CREATE UNIQUE INDEX [IX_Users_Username] ON [Users] ([Username]);


CREATE UNIQUE INDEX [IX_VehicleBrands_Name] ON [VehicleBrands] ([Name]);


CREATE INDEX [IX_VehicleInspectionPhotos_VehicleInspectionId] ON [VehicleInspectionPhotos] ([VehicleInspectionId]);


CREATE INDEX [IX_VehicleInspections_AppointmentId] ON [VehicleInspections] ([AppointmentId]);


CREATE INDEX [IX_VehicleInspections_ReceivedByEmployeeId] ON [VehicleInspections] ([ReceivedByEmployeeId]);


CREATE INDEX [IX_VehicleInspections_VehicleId] ON [VehicleInspections] ([VehicleId]);


CREATE UNIQUE INDEX [IX_VehicleModels_VehicleBrandId_Name] ON [VehicleModels] ([VehicleBrandId], [Name]);


CREATE INDEX [IX_Vehicles_CustomerId] ON [Vehicles] ([CustomerId]);


CREATE UNIQUE INDEX [IX_Vehicles_LicensePlate_LicenseProvince] ON [Vehicles] ([LicensePlate], [LicenseProvince]);


CREATE INDEX [IX_Vehicles_VehicleBrandId] ON [Vehicles] ([VehicleBrandId]);


CREATE INDEX [IX_Vehicles_VehicleModelId] ON [Vehicles] ([VehicleModelId]);


CREATE INDEX [IX_Vehicles_VehicleTypeId] ON [Vehicles] ([VehicleTypeId]);


CREATE UNIQUE INDEX [IX_Vehicles_Vin] ON [Vehicles] ([Vin]) WHERE [Vin] IS NOT NULL;


CREATE UNIQUE INDEX [IX_VehicleServicePrices_ServiceId_VehicleTypeId] ON [VehicleServicePrices] ([ServiceId], [VehicleTypeId]);


CREATE INDEX [IX_VehicleServicePrices_VehicleTypeId] ON [VehicleServicePrices] ([VehicleTypeId]);


CREATE UNIQUE INDEX [IX_VehicleTypes_Name] ON [VehicleTypes] ([Name]);


CREATE UNIQUE INDEX [IX_Warehouses_Code] ON [Warehouses] ([Code]);


CREATE INDEX [IX_WorkOrderAssignments_EmployeeId] ON [WorkOrderAssignments] ([EmployeeId]);


CREATE INDEX [IX_WorkOrderAssignments_WorkOrderId_EmployeeId_CompletedAt] ON [WorkOrderAssignments] ([WorkOrderId], [EmployeeId], [CompletedAt]);


CREATE INDEX [IX_WorkOrderDetails_ProductId] ON [WorkOrderDetails] ([ProductId]);


CREATE INDEX [IX_WorkOrderDetails_ServiceId] ON [WorkOrderDetails] ([ServiceId]);


CREATE INDEX [IX_WorkOrderDetails_StockTransactionId] ON [WorkOrderDetails] ([StockTransactionId]);


CREATE INDEX [IX_WorkOrderDetails_WorkOrderId] ON [WorkOrderDetails] ([WorkOrderId]);


CREATE INDEX [IX_WorkOrders_AppointmentId] ON [WorkOrders] ([AppointmentId]);


CREATE INDEX [IX_WorkOrders_CustomerId] ON [WorkOrders] ([CustomerId]);


CREATE INDEX [IX_WorkOrders_VehicleId] ON [WorkOrders] ([VehicleId]);


CREATE INDEX [IX_WorkOrders_VehicleInspectionId] ON [WorkOrders] ([VehicleInspectionId]);


CREATE UNIQUE INDEX [IX_WorkOrders_WorkOrderNumber] ON [WorkOrders] ([WorkOrderNumber]);


CREATE INDEX [IX_WorkOrderStatusHistories_ChangedByUserId] ON [WorkOrderStatusHistories] ([ChangedByUserId]);


CREATE INDEX [IX_WorkOrderStatusHistories_WorkOrderId] ON [WorkOrderStatusHistories] ([WorkOrderId]);

INSERT dbo.Units (Code, Name, IsActive)
VALUES
    (N'PCS', N'ชิ้น', 1),
    (N'BTL', N'ขวด', 1),
    (N'L', N'ลิตร', 1),
    (N'ML', N'มิลลิลิตร', 1),
    (N'KG', N'กิโลกรัม', 1),
    (N'G', N'กรัม', 1),
    (N'SET', N'ชุด', 1),
    (N'BOX', N'กล่อง', 1),
    (N'PACK', N'แพ็ก', 1);

INSERT dbo.Categories (Name, IsActive)
VALUES (N'ทั่วไป', 1);

INSERT dbo.CustomerGroups (Name, Description, IsActive)
VALUES (N'ทั่วไป', N'กลุ่มลูกค้าทั่วไป', 1);

INSERT dbo.ServiceCategories (Name, Description, IsActive)
VALUES (N'บริการทั่วไป', N'หมวดบริการเริ่มต้น แก้ไขหรือเพิ่มหมวดได้ตามการใช้งาน', 1);

INSERT dbo.VehicleTypes (Name, SizeFactor, IsActive)
VALUES
    (N'รถเก๋ง', 1.000, 1),
    (N'รถแฮทช์แบ็ก', 1.000, 1),
    (N'รถ SUV', 1.200, 1),
    (N'รถกระบะ', 1.250, 1),
    (N'รถตู้/MPV', 1.400, 1),
    (N'รถจักรยานยนต์', 0.600, 1);

INSERT dbo.PaymentMethods (Code, Name, IsActive)
VALUES
    (N'CASH', N'เงินสด', 1),
    (N'TRANSFER', N'โอนเงิน/พร้อมเพย์', 1),
    (N'CARD', N'บัตรเครดิต/เดบิต', 1),
    (N'E_WALLET', N'e-Wallet', 1);

INSERT dbo.CashRegisters (Code, Name, IsActive)
VALUES (N'COUNTER-01', N'แคชเชียร์หน้าร้าน', 1);

INSERT dbo.Warehouses (Code, Name, IsActive)
VALUES (N'MAIN', N'คลังสินค้าหลัก', 1);

INSERT dbo.Roles (Code, Name, IsActive)
VALUES
    (N'ADMIN', N'ผู้ดูแลระบบ', 1),
    (N'MANAGER', N'ผู้จัดการ', 1),
    (N'RECEPTION', N'พนักงานต้อนรับ', 1),
    (N'TECHNICIAN', N'ช่างบริการ', 1);

INSERT dbo.Permissions (Code, Name, Description)
VALUES
    (N'DASHBOARD_VIEW', N'ดู Dashboard', N'View business dashboard'),
    (N'CUSTOMERS_VIEW', N'ดูลูกค้า', N'View customer information'),
    (N'CUSTOMERS_EDIT', N'จัดการลูกค้า', N'Manage customer information'),
    (N'VEHICLES_VIEW', N'ดูรถยนต์', N'View vehicle information'),
    (N'VEHICLES_EDIT', N'จัดการรถยนต์', N'Manage vehicle information'),
    (N'APPOINTMENTS_VIEW', N'ดูนัดหมาย', N'View appointments'),
    (N'APPOINTMENTS_EDIT', N'จัดการนัดหมาย', N'Manage appointments'),
    (N'WORKORDERS_VIEW', N'ดูใบสั่งงาน', N'View work orders'),
    (N'WORKORDERS_EDIT', N'จัดการใบสั่งงาน', N'Manage work orders'),
    (N'INVENTORY_VIEW', N'ดูสต๊อก', N'View stock information'),
    (N'INVENTORY_EDIT', N'จัดการสต๊อก', N'Manage inventory transactions'),
    (N'SALES_VIEW', N'ดูการขาย', N'View sales'),
    (N'SALES_EDIT', N'จัดการการขาย', N'Manage sales documents'),
    (N'REPORTS_VIEW', N'ดูรายงาน', N'View authorized reports'),
    (N'USERS_EDIT', N'จัดการผู้ใช้', N'Manage users and roles'),
    (N'SYSTEM_SETTINGS_EDIT', N'ตั้งค่าระบบ', N'Manage system settings');

INSERT dbo.RolePermissions (RoleId, PermissionId)
SELECT r.Id, p.Id
FROM dbo.Roles AS r
CROSS JOIN dbo.Permissions AS p
WHERE r.Code = N'ADMIN';

INSERT dbo.RolePermissions (RoleId, PermissionId)
SELECT r.Id, p.Id
FROM dbo.Roles AS r
JOIN dbo.Permissions AS p
    ON p.Code IN
    (
        N'DASHBOARD_VIEW', N'CUSTOMERS_VIEW', N'CUSTOMERS_EDIT',
        N'VEHICLES_VIEW', N'VEHICLES_EDIT', N'APPOINTMENTS_VIEW',
        N'APPOINTMENTS_EDIT', N'WORKORDERS_VIEW', N'WORKORDERS_EDIT',
        N'INVENTORY_VIEW', N'INVENTORY_EDIT', N'SALES_VIEW',
        N'SALES_EDIT', N'REPORTS_VIEW'
    )
WHERE r.Code = N'MANAGER';

INSERT dbo.RolePermissions (RoleId, PermissionId)
SELECT r.Id, p.Id
FROM dbo.Roles AS r
JOIN dbo.Permissions AS p
    ON p.Code IN
    (
        N'DASHBOARD_VIEW', N'CUSTOMERS_VIEW', N'CUSTOMERS_EDIT',
        N'VEHICLES_VIEW', N'VEHICLES_EDIT', N'APPOINTMENTS_VIEW',
        N'APPOINTMENTS_EDIT', N'WORKORDERS_VIEW'
    )
WHERE r.Code = N'RECEPTION';

INSERT dbo.RolePermissions (RoleId, PermissionId)
SELECT r.Id, p.Id
FROM dbo.Roles AS r
JOIN dbo.Permissions AS p
    ON p.Code IN
    (
        N'DASHBOARD_VIEW', N'VEHICLES_VIEW',
        N'WORKORDERS_VIEW', N'INVENTORY_VIEW'
    )
WHERE r.Code = N'TECHNICIAN';

INSERT dbo.Users (Username, FullName, PasswordHash, IsActive)
VALUES
    (N'admin', N'System Administrator', N'Administrator@admin', 1);

DECLARE @BootstrapAdminId bigint = CONVERT(bigint, SCOPE_IDENTITY());

INSERT dbo.UserRoles (UserId, RoleId)
SELECT @BootstrapAdminId, Id
FROM dbo.Roles
WHERE Code = N'ADMIN';

INSERT dbo.SystemSettings (SettingKey, SettingValue, Description)
VALUES
    (N'Business.Name', N'WangJeng Carcare', N'ชื่อกิจการ แก้ไขให้ตรงกับร้าน'),
    (N'Business.VatRate', N'7.00', N'อัตราภาษีมูลค่าเพิ่มเริ่มต้น (เปอร์เซ็นต์)');

INSERT dbo.DocumentSequences (DocumentType, Prefix, NextNumber, PaddingLength)
VALUES
    (N'CUSTOMER', N'CUST', 1, 6),
    (N'SUPPLIER', N'SUPPLY', 1, 6),
    (N'EMPLOYEE', N'EMP', 1, 6),
    (N'PRODUCT', N'PROD', 1, 6),
    (N'SERVICE', N'SRV', 1, 6),
    (N'APPOINTMENT', N'APT', 1, 6),
    (N'WORKORDER', N'WO', 1, 6),
    (N'SALE', N'SO', 1, 6),
    (N'PURCHASE', N'PO', 1, 6),
    (N'GOODS_RECEIPT', N'GR', 1, 6),
    (N'STOCK_ADJUSTMENT', N'SA', 1, 6),
    (N'STOCK_COUNT', N'SC', 1, 6),
    (N'CASH_CLOSING', N'CC', 1, 6),
    (N'SALE_RETURN', N'SR', 1, 6),
    (N'STOCK_TRANSACTION', N'ST', 1, 6);

IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) <> 63
BEGIN
    THROW 51002, 'Schema creation did not produce the expected 63 user tables.', 1;
END;

COMMIT TRANSACTION;

PRINT N'WangJengCarcareDB schema created successfully (63 tables).';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

