-- 021: Core records earned points only. Preserve amounts, keys and event times.
-- Execute atomically both standalone and inside the Compose transaction.
SET XACT_ABORT ON;
DECLARE @own bit = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
IF @own = 1 BEGIN TRANSACTION;
BEGIN TRY
    IF OBJECT_ID(N'dbo.LICH_SU_DIEM', N'U') IS NULL
        THROW 53121, 'Missing points ledger.', 1;

    IF COL_LENGTH(N'dbo.LICH_SU_DIEM', N'LoaiBienDong') IS NOT NULL
    BEGIN
        -- Compare bytes: a case-insensitive CHECK can accept alternate spellings.
        EXEC sys.sp_executesql N'
            IF EXISTS (SELECT 1 FROM dbo.LICH_SU_DIEM WITH (TABLOCKX, HOLDLOCK)
                       WHERE LoaiBienDong IS NULL OR DATALENGTH(LoaiBienDong) <> 9
                          OR CONVERT(varbinary(8000), LoaiBienDong) <> CONVERT(varbinary(8000), ''TICH_DIEM''))
                THROW 53122, ''Unexpected points type. Review data before upgrade.'', 1;';

        DECLARE @df sysname;
        SELECT @df = dc.name
        FROM sys.default_constraints AS dc
        JOIN sys.columns AS c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
        WHERE dc.parent_object_id = OBJECT_ID(N'dbo.LICH_SU_DIEM') AND c.name = N'LoaiBienDong';

        IF @df IS NOT NULL
        BEGIN
            DECLARE @ddl nvarchar(512) = N'ALTER TABLE dbo.LICH_SU_DIEM DROP CONSTRAINT ' + QUOTENAME(@df);
            EXEC sys.sp_executesql @ddl;
        END;
        ALTER TABLE dbo.LICH_SU_DIEM DROP CONSTRAINT IF EXISTS CK_LSD_LOAI;
        ALTER TABLE dbo.LICH_SU_DIEM DROP COLUMN LoaiBienDong;
    END;
    IF @own = 1 COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @own = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
