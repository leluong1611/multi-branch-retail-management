/*
  01_schema_metadata_audit.sql
  Retail Core 021 - Kiem tra doc lap metadata schema (chi doc / READ-ONLY).
  Tac gia phan kiem tra: Khanh Van (khvanng206) - Issue #4.
  Muc tieu: Bo sung phan ma validate.sql chua kiem tra (doi chieu 24 bang, 146 cot,
            23 PK, 39 FK, 10 UQ, 4 UX loc, 37 CHECK, 22 DEFAULT, migration 021,
            column_id gap, ten rang buoc tu sinh, trang thai disabled/untrusted).
  KHONG thay doi du lieu hay cau truc CSDL.
*/
SET NOCOUNT ON;

-- 0. Thong tin moi truong thuc thi
SELECT
    DB_NAME()                                               AS DatabaseName,
    @@SERVERNAME                                            AS ServerName,
    CONVERT(varchar(50), SERVERPROPERTY('ProductVersion'))  AS ProductVersion,
    CONVERT(varchar(50), SERVERPROPERTY('Edition'))         AS Edition,
    CONVERT(int, SERVERPROPERTY('ProductMajorVersion'))     AS MajorVersion,
    CASE
        WHEN CONVERT(int, SERVERPROPERTY('ProductMajorVersion')) = 16 THEN 'PASS (SQL Server 2022)'
        ELSE 'WARN (Khong phai SQL Server 2022; ghi nhan phien ban thuc te khi bao cao)'
    END                                                     AS VersionNote,
    SYSDATETIMEOFFSET()                                     AS CheckedAt;

-- 1. Tong quan KPI catalog so voi chuan Retail Core 021
DECLARE @ActualTables     int = (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0);
DECLARE @ActualColumns    int = (SELECT COUNT(*) FROM sys.columns c JOIN sys.tables t ON t.object_id = c.object_id WHERE t.is_ms_shipped = 0);
DECLARE @ActualPK         int = (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK');
DECLARE @ActualFK         int = (SELECT COUNT(*) FROM sys.foreign_keys);
DECLARE @ActualFKCols     int = (SELECT COUNT(*) FROM sys.foreign_key_columns);
DECLARE @ActualCompositeFK int = (
    SELECT COUNT(*) FROM (
        SELECT constraint_object_id FROM sys.foreign_key_columns
        GROUP BY constraint_object_id HAVING COUNT(*) > 1
    ) x
);
DECLARE @ActualUQ         int = (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ');
DECLARE @ActualFilteredUX int = (SELECT COUNT(*) FROM sys.indexes WHERE is_unique = 1 AND has_filter = 1);
DECLARE @ActualCK         int = (SELECT COUNT(*) FROM sys.check_constraints);
DECLARE @ActualDF         int = (SELECT COUNT(*) FROM sys.default_constraints);
DECLARE @ActualMigrations int = CASE WHEN OBJECT_ID(N'dbo.WebComposeMigration', N'U') IS NOT NULL
                                     THEN (SELECT COUNT(*) FROM dbo.WebComposeMigration) ELSE -1 END;
DECLARE @ActualTriggers   int = (SELECT COUNT(*) FROM sys.triggers WHERE parent_class = 1);
DECLARE @HasOldLoyaltyCol int = CASE WHEN COL_LENGTH(N'dbo.LICH_SU_DIEM', N'LoaiBienDong') IS NOT NULL THEN 1 ELSE 0 END;

DECLARE @Kpi TABLE (CheckName varchar(60), ExpectedVal int, ActualVal int, Status varchar(10), Note nvarchar(200));
INSERT INTO @Kpi VALUES
    ('Tables (dbo, is_ms_shipped=0)',       24,  @ActualTables,     IIF(@ActualTables=24,'PASS','FAIL'),      N'21 nghiep vu + 1 audit + 1 temporal history + 1 WebComposeMigration'),
    ('Columns (all 24 tables)',             146, @ActualColumns,    IIF(@ActualColumns=146,'PASS','FAIL'),    N'ERD gom 144 cot (bo WebComposeMigration 2 cot)'),
    ('Primary Keys (PK)',                   23,  @ActualPK,         IIF(@ActualPK=23,'PASS','FAIL'),          N'HANG_HOA_HISTORY khong co PK; ERD co 22 PK'),
    ('Foreign Keys (constraints)',          39,  @ActualFK,         IIF(@ActualFK=39,'PASS','FAIL'),          N'Dem theo rang buoc sys.foreign_keys'),
    ('Foreign Key Columns',                 40,  @ActualFKCols,     IIF(@ActualFKCols=40,'PASS','FAIL'),      N'FK_BDK_TONKHO gom 2 cot (MaKho, MaHangHoa)'),
    ('Composite Foreign Keys',              1,   @ActualCompositeFK,IIF(@ActualCompositeFK=1,'PASS','FAIL'),  N'Chi FK_BDK_TONKHO'),
    ('Unique Constraints (UQ)',             10,  @ActualUQ,         IIF(@ActualUQ=10,'PASS','FAIL'),          N'Rang buoc UNIQUE toan bang (khong tinh UX loc)'),
    ('Filtered Unique Indexes (UX)',        4,   @ActualFilteredUX, IIF(@ActualFilteredUX=4,'PASS','FAIL'),   N'UX_BDK_BAN/CHUYEN/NHAP/XUAT'),
    ('CHECK Constraints',                   37,  @ActualCK,         IIF(@ActualCK=37,'PASS','FAIL'),          N'021 da bo CK_LSD_LOAI'),
    ('DEFAULT Constraints',                 22,  @ActualDF,         IIF(@ActualDF=22,'PASS','FAIL'),          N'021 da bo DEFAULT cua LoaiBienDong'),
    ('Triggers (table DML)',                2,   @ActualTriggers,   IIF(@ActualTriggers=2,'PASS','FAIL'),     N'trg_HoaDon_TichDiem, trg_HangHoa_Audit'),
    ('Migrations in WebComposeMigration',   19,  @ActualMigrations, IIF(@ActualMigrations=19,'PASS','FAIL'),  N'001..010, 013..021'),
    ('LICH_SU_DIEM.LoaiBienDong exists',    0,   @HasOldLoyaltyCol, IIF(@HasOldLoyaltyCol=0,'PASS','FAIL'),   N'021 da loai bo cot hang LoaiBienDong');

SELECT CheckName, ExpectedVal, ActualVal, Status, Note FROM @Kpi;

-- 2. Doi chieu so cot va PK cua tung bang voi chuan Core 021
DECLARE @ExpectedTables TABLE (TableName sysname PRIMARY KEY, ExpectedCols int, ExpectedHasPK bit, Category nvarchar(40));
INSERT INTO @ExpectedTables VALUES
    ('BIEN_DONG_KHO',         10, 1, N'Nghiep vu (so kho)'),
    ('CHENH_LECH_CHUYEN_KHO',  8, 1, N'Nghiep vu'),
    ('CHI_NHANH',              5, 1, N'Nghiep vu'),
    ('CHI_TIET_CHUYEN_KHO',    6, 1, N'Nghiep vu'),
    ('CHI_TIET_HOA_DON',       5, 1, N'Nghiep vu'),
    ('CHI_TIET_PHIEU_NHAP',    5, 1, N'Nghiep vu'),
    ('CHI_TIET_PHIEU_XUAT',    4, 1, N'Nghiep vu'),
    ('DANH_MUC',               4, 1, N'Nghiep vu'),
    ('HANG_HOA',              10, 1, N'Nghiep vu (temporal)'),
    ('HANG_HOA_HISTORY',      10, 0, N'Lich su temporal'),
    ('HOA_DON',                7, 1, N'Nghiep vu'),
    ('KHACH_HANG',             5, 1, N'Nghiep vu'),
    ('KHO_HANG',               4, 1, N'Nghiep vu'),
    ('LICH_SU_DIEM',           5, 1, N'Nghiep vu (so diem)'),
    ('NHA_CUNG_CAP',           5, 1, N'Nghiep vu'),
    ('NHAT_KY_HE_THONG',       9, 1, N'Ky thuat (audit)'),
    ('PHIEU_CHUYEN_KHO',      10, 1, N'Nghiep vu'),
    ('PHIEU_NHAP',             7, 1, N'Nghiep vu'),
    ('PHIEU_XUAT',             7, 1, N'Nghiep vu'),
    ('TAI_KHOAN',              7, 1, N'Nghiep vu'),
    ('THANH_TOAN',             5, 1, N'Nghiep vu'),
    ('TON_KHO',                3, 1, N'Nghiep vu (PK ghep)'),
    ('VAI_TRO',                3, 1, N'Nghiep vu'),
    ('WebComposeMigration',    2, 1, N'Ky thuat (trien khai)');

SELECT
    COALESCE(e.TableName, t.name) AS TableName,
    e.Category,
    e.ExpectedCols,
    a.ActualCols,
    e.ExpectedHasPK,
    a.ActualHasPK,
    CASE
        WHEN e.TableName IS NULL THEN 'FAIL (Bang la ngoai chuan 021)'
        WHEN t.name IS NULL      THEN 'FAIL (Thieu bang chuan 021)'
        WHEN e.ExpectedCols <> a.ActualCols OR e.ExpectedHasPK <> a.ActualHasPK THEN 'FAIL (Sai lech so cot/PK)'
        ELSE 'PASS'
    END AS Status
FROM @ExpectedTables e
FULL OUTER JOIN (
    SELECT
        t.name,
        t.object_id,
        (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS ActualCols,
        CASE WHEN EXISTS (SELECT 1 FROM sys.key_constraints kc WHERE kc.parent_object_id = t.object_id AND kc.type = 'PK') THEN 1 ELSE 0 END AS ActualHasPK
    FROM sys.tables t WHERE t.is_ms_shipped = 0
) a ON a.name = e.TableName
LEFT JOIN sys.tables t ON t.object_id = a.object_id
ORDER BY Status DESC, TableName;

-- 3. Kiem tra khoang trong column_id (ky vong duy nhat LICH_SU_DIEM bi thieu column_id = 4 sau 021)
SELECT
    t.name AS TableName,
    c.column_id,
    c.name AS ColumnName,
    LAG(c.column_id) OVER (PARTITION BY t.object_id ORDER BY c.column_id) AS PrevColumnId
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
WHERE t.is_ms_shipped = 0
  AND t.name = 'LICH_SU_DIEM'
ORDER BY c.column_id;

-- 4. Kiem tra khoa ghep (PK ghep, UQ ghep, UX loc ghep, FK ghep)
SELECT 'PK_COMPOSITE' AS KeyType, OBJECT_NAME(kc.parent_object_id) AS TableName, kc.name AS ConstraintName,
       STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS KeyColumns
FROM sys.key_constraints kc
JOIN sys.index_columns ic ON ic.object_id = kc.parent_object_id AND ic.index_id = kc.unique_index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE kc.type = 'PK'
GROUP BY kc.parent_object_id, kc.name
HAVING COUNT(*) > 1
UNION ALL
SELECT 'UQ_COMPOSITE', OBJECT_NAME(kc.parent_object_id), kc.name,
       STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal)
FROM sys.key_constraints kc
JOIN sys.index_columns ic ON ic.object_id = kc.parent_object_id AND ic.index_id = kc.unique_index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE kc.type = 'UQ'
GROUP BY kc.parent_object_id, kc.name
HAVING COUNT(*) > 1
UNION ALL
SELECT 'FILTERED_UX', OBJECT_NAME(i.object_id), i.name,
       STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal) + ' WHERE ' + i.filter_definition
FROM sys.indexes i
JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.is_included_column = 0
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.is_unique = 1 AND i.has_filter = 1
GROUP BY i.object_id, i.name, i.filter_definition
UNION ALL
SELECT 'FK_COMPOSITE', OBJECT_NAME(fk.parent_object_id), fk.name,
       STRING_AGG(COL_NAME(fkc.parent_object_id, fkc.parent_column_id), ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id)
       + ' -> ' + OBJECT_NAME(fk.referenced_object_id) + '('
       + STRING_AGG(COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id), ', ') WITHIN GROUP (ORDER BY fkc.constraint_column_id) + ')'
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
GROUP BY fk.parent_object_id, fk.referenced_object_id, fk.name
HAVING COUNT(*) > 1;

-- 5. Kiem tra rang buoc/trigger/index bi vo hieu hoa (disabled) hoac khong dang tin (is_not_trusted)
SELECT 'FOREIGN_KEY' AS ObjectType, OBJECT_NAME(parent_object_id) AS TableName, name AS ObjectName,
       is_disabled, is_not_trusted,
       CONVERT(nvarchar(max), delete_referential_action_desc + ' / ' + update_referential_action_desc) COLLATE DATABASE_DEFAULT AS ExtraInfo
FROM sys.foreign_keys
WHERE is_disabled = 1 OR is_not_trusted = 1
   OR delete_referential_action_desc <> 'NO_ACTION' OR update_referential_action_desc <> 'NO_ACTION'
UNION ALL
SELECT 'CHECK_CONSTRAINT', OBJECT_NAME(parent_object_id), name, is_disabled, is_not_trusted,
       CONVERT(nvarchar(max), definition) COLLATE DATABASE_DEFAULT
FROM sys.check_constraints
WHERE is_disabled = 1 OR is_not_trusted = 1
UNION ALL
SELECT 'TRIGGER', OBJECT_NAME(parent_id), name, is_disabled, 0,
       CONVERT(nvarchar(max), N'Table DML trigger') COLLATE DATABASE_DEFAULT
FROM sys.triggers
WHERE parent_class = 1 AND is_disabled = 1
UNION ALL
SELECT 'UNIQUE_INDEX', OBJECT_NAME(object_id), name, is_disabled, 0,
       CONVERT(nvarchar(max), type_desc) COLLATE DATABASE_DEFAULT
FROM sys.indexes
WHERE is_unique = 1 AND is_disabled = 1 AND object_id IN (SELECT object_id FROM sys.tables WHERE is_ms_shipped = 0);

-- 6. Kiem ke ten rang buoc tu sinh (de giai thich sai lech ten PK__WebCompo__... va DF__...)
SELECT 'AUTO_NAMED_PK' AS Kind, OBJECT_NAME(parent_object_id) AS TableName, name AS ConstraintName
FROM sys.key_constraints
WHERE is_system_named = 1 AND type = 'PK'
UNION ALL
SELECT 'AUTO_NAMED_DF', OBJECT_NAME(parent_object_id), name
FROM sys.default_constraints
WHERE is_system_named = 1
ORDER BY Kind, TableName;

-- 7. Kiem tra collation nhat quan tren tat ca cot chuoi
SELECT collation_name, COUNT(*) AS ColumnCount
FROM sys.columns c
JOIN sys.tables t ON t.object_id = c.object_id
WHERE t.is_ms_shipped = 0 AND c.collation_name IS NOT NULL
GROUP BY collation_name;
