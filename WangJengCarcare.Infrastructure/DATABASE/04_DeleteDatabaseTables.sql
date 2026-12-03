USE [WangJengCarcareDB];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'WangJengCarcareDB'
    THROW 51020, 'หยุดทำงาน: ฐานข้อมูลที่เลือกไม่ใช่ WangJengCarcareDB', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Sql nvarchar(max);

    SELECT @Sql = STRING_AGG(
        CAST(
            N'ALTER TABLE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.'
            + QUOTENAME(t.name) + N' DROP CONSTRAINT ' + QUOTENAME(fk.name) + N';'
            AS nvarchar(max)),
        NCHAR(10))
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.tables AS t ON t.object_id = fk.parent_object_id
    WHERE t.is_ms_shipped = 0;

    IF @Sql IS NOT NULL
        EXEC sys.sp_executesql @Sql;

    SELECT @Sql = STRING_AGG(
        CAST(
            N'DROP TABLE ' + QUOTENAME(SCHEMA_NAME(schema_id)) + N'.'
            + QUOTENAME(name) + N';'
            AS nvarchar(max)),
        NCHAR(10))
    FROM sys.tables
    WHERE is_ms_shipped = 0;

    IF @Sql IS NOT NULL
        EXEC sys.sp_executesql @Sql;

    COMMIT TRANSACTION;
    PRINT N'ลบตารางทั้งหมดเรียบร้อยแล้ว';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
