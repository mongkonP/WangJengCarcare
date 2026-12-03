SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'WangJengCarcareDB'
    THROW 51010, 'Run this migration in WangJengCarcareDB.', 1;

IF OBJECT_ID(N'dbo.DocumentSequences', N'U') IS NULL
    THROW 51011, 'dbo.DocumentSequences was not found. Run the database schema script first.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Mappings TABLE
    (
        DocumentType nvarchar(50) NOT NULL,
        Prefix nvarchar(20) NOT NULL,
        TableName sysname NOT NULL,
        ColumnName sysname NOT NULL
    );

    INSERT @Mappings (DocumentType, Prefix, TableName, ColumnName)
    VALUES
        (N'CUSTOMER', N'CUST', N'Customers', N'CustomerCode'),
        (N'SUPPLIER', N'SUPPLY', N'Suppliers', N'SupplierCode'),
        (N'EMPLOYEE', N'EMP', N'Employees', N'EmployeeNumber'),
        (N'PRODUCT', N'PROD', N'Products', N'ProductCode'),
        (N'SERVICE', N'SRV', N'Services', N'Code'),
        (N'APPOINTMENT', N'APT', N'Appointments', N'AppointmentNumber'),
        (N'WORKORDER', N'WO', N'WorkOrders', N'WorkOrderNumber'),
        (N'SALE', N'SO', N'Sales', N'SaleNumber'),
        (N'PURCHASE', N'PO', N'PurchaseOrders', N'PurchaseOrderNumber'),
        (N'GOODS_RECEIPT', N'GR', N'GoodsReceipts', N'GoodsReceiptNumber'),
        (N'STOCK_ADJUSTMENT', N'SA', N'StockAdjustments', N'AdjustmentNumber'),
        (N'STOCK_COUNT', N'SC', N'StockCounts', N'CountNumber'),
        (N'CASH_CLOSING', N'CC', N'CashClosings', N'ClosingNumber'),
        (N'SALE_RETURN', N'SR', N'SaleReturns', N'ReturnNumber'),
        (N'STOCK_TRANSACTION', N'ST', N'StockTransactions', N'TransactionNumber');

    DECLARE
        @DocumentType nvarchar(50),
        @DefaultPrefix nvarchar(20),
        @TableName sysname,
        @ColumnName sysname,
        @Prefix nvarchar(20),
        @MaxNumber bigint,
        @NextNumber bigint,
        @Sql nvarchar(max);

    DECLARE sequence_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT DocumentType, Prefix, TableName, ColumnName
        FROM @Mappings;

    OPEN sequence_cursor;
    FETCH NEXT FROM sequence_cursor
        INTO @DocumentType, @DefaultPrefix, @TableName, @ColumnName;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.DocumentSequences
            WHERE DocumentType = @DocumentType
        )
        BEGIN
            INSERT dbo.DocumentSequences
                (DocumentType, Prefix, NextNumber, PaddingLength)
            VALUES
                (@DocumentType, @DefaultPrefix, 1, 6);
        END;

        SELECT @Prefix = Prefix, @NextNumber = NextNumber
        FROM dbo.DocumentSequences
        WHERE DocumentType = @DocumentType;

        SET @MaxNumber = NULL;
        SET @Sql = N'
            SELECT @MaxNumber = MAX(TRY_CONVERT(bigint, CodeSuffix))
            FROM
            (
                SELECT SUBSTRING(' + QUOTENAME(@ColumnName) + N', LEN(@Prefix) + 1, 50) AS CodeSuffix
                FROM dbo.' + QUOTENAME(@TableName) + N'
                WHERE LEFT(' + QUOTENAME(@ColumnName) + N', LEN(@Prefix)) = @Prefix
            ) AS ExistingCodes
            WHERE CodeSuffix <> N''''
              AND CodeSuffix NOT LIKE N''%[^0-9]%'';';

        EXEC sys.sp_executesql
            @Sql,
            N'@Prefix nvarchar(20), @MaxNumber bigint OUTPUT',
            @Prefix = @Prefix,
            @MaxNumber = @MaxNumber OUTPUT;

        IF @MaxNumber IS NOT NULL AND @NextNumber <= @MaxNumber
            SET @NextNumber = @MaxNumber + 1;

        UPDATE dbo.DocumentSequences
        SET NextNumber = @NextNumber,
            UpdatedAt = SYSUTCDATETIME()
        WHERE DocumentType = @DocumentType;

        FETCH NEXT FROM sequence_cursor
            INTO @DocumentType, @DefaultPrefix, @TableName, @ColumnName;
    END;

    CLOSE sequence_cursor;
    DEALLOCATE sequence_cursor;

    COMMIT TRANSACTION;
    PRINT N'Document sequences are ready.';
END TRY
BEGIN CATCH
    IF CURSOR_STATUS('local', 'sequence_cursor') >= 0
        CLOSE sequence_cursor;
    IF CURSOR_STATUS('local', 'sequence_cursor') > -3
        DEALLOCATE sequence_cursor;
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
