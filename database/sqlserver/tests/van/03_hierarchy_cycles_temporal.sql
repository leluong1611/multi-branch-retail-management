/*
  03_hierarchy_cycles_temporal.sql
  Retail Core 021 - Kiem tra phan cap DANH_MUC, chu trinh bat thuong (DANH_MUC & PHIEU_CHUYEN_KHO),
  va tinh nhat quan Temporal Table (HANG_HOA / HANG_HOA_HISTORY).
  Tac gia phan kiem tra: Khanh Van (khvanng206) - Issue #4.
  Chi doc / READ-ONLY - KHONG thay doi du lieu.
*/
SET NOCOUNT ON;

-- =========================================================
-- PHAN A. QUAN HE PHAN CAP DANH_MUC & PHAT HIEN CHU TRINH
-- =========================================================

-- A1. Tu tham chieu truc tiep (cap 1: A -> A; ky vong 0 nho CK_DANHMUC_CHA)
SELECT
    'DM_SELF_REF' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS IssueCount,
    N'Danh muc tu tro lam cha chinh no (CK_DANHMUC_CHA)' AS Description
FROM dbo.DANH_MUC
WHERE MaDanhMucCha = MaDanhMuc;

-- A2. Cha khong ton tai (mo coi neu FK_DANHMUC_CHA bi disable)
SELECT
    'DM_ORPHAN_PARENT' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS IssueCount,
    N'Danh muc co MaDanhMucCha khong ton tai' AS Description
FROM dbo.DANH_MUC d
WHERE d.MaDanhMucCha IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC p WHERE p.MaDanhMuc = d.MaDanhMucCha);

-- A3. Phat hien chu trinh DA CAP (A -> B -> A, A -> B -> C -> A, ...)
-- Xuat phat tu MOI node (khong chi node goc) vi mot chu trinh tach roi khong co root NULL!
;WITH Walk AS (
    SELECT
        d.MaDanhMuc AS StartId,
        d.MaDanhMuc AS CurrentId,
        d.MaDanhMucCha AS ParentId,
        0 AS Depth,
        CAST(N'/' + d.MaDanhMuc + N'/' AS nvarchar(max)) AS PathIds,
        CAST(0 AS bit) AS IsCycle
    FROM dbo.DANH_MUC d
    UNION ALL
    SELECT
        w.StartId,
        p.MaDanhMuc,
        p.MaDanhMucCha,
        w.Depth + 1,
        CAST(w.PathIds + p.MaDanhMuc + N'/' AS nvarchar(max)),
        CAST(CASE WHEN CHARINDEX(N'/' + p.MaDanhMuc + N'/', w.PathIds) > 0 THEN 1 ELSE 0 END AS bit)
    FROM Walk w
    JOIN dbo.DANH_MUC p ON p.MaDanhMuc = w.ParentId
    WHERE w.IsCycle = 0 AND w.Depth < 150
)
SELECT
    'DM_MULTI_CYCLE' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS CyclePathsDetected,
    N'Chu trinh da cap trong DANH_MUC (sp_WebLuuDanhSach chan, nhung DML truc tiep co the tao ra)' AS Description
FROM Walk
WHERE IsCycle = 1;

-- A4. Liet ke chi tiet cac nut nam trong chu trinh (tra 0 dong tren DB sach)
;WITH WalkDetail AS (
    SELECT
        d.MaDanhMuc AS StartId,
        d.MaDanhMuc AS CurrentId,
        d.MaDanhMucCha AS ParentId,
        0 AS Depth,
        CAST(N'/' + d.MaDanhMuc + N'/' AS nvarchar(max)) AS PathIds,
        CAST(0 AS bit) AS IsCycle
    FROM dbo.DANH_MUC d
    UNION ALL
    SELECT
        w.StartId,
        p.MaDanhMuc,
        p.MaDanhMucCha,
        w.Depth + 1,
        CAST(w.PathIds + p.MaDanhMuc + N'/' AS nvarchar(max)),
        CAST(CASE WHEN CHARINDEX(N'/' + p.MaDanhMuc + N'/', w.PathIds) > 0 THEN 1 ELSE 0 END AS bit)
    FROM WalkDetail w
    JOIN dbo.DANH_MUC p ON p.MaDanhMuc = w.ParentId
    WHERE w.IsCycle = 0 AND w.Depth < 150
)
SELECT StartId, Depth, PathIds
FROM WalkDetail
WHERE IsCycle = 1
ORDER BY StartId
OPTION (MAXRECURSION 200);

-- A5. Do sau cay phan cap (so voi gioi han @depth >= 100 cua sp_WebLuuDanhSach)
;WITH Tree AS (
    SELECT MaDanhMuc, TenDanhMuc, MaDanhMucCha, 0 AS Cap,
           CAST(N'/' + MaDanhMuc + N'/' AS nvarchar(max)) AS DuongDan
    FROM dbo.DANH_MUC
    WHERE MaDanhMucCha IS NULL
    UNION ALL
    SELECT c.MaDanhMuc, c.TenDanhMuc, c.MaDanhMucCha, t.Cap + 1,
           CAST(t.DuongDan + c.MaDanhMuc + N'/' AS nvarchar(max))
    FROM dbo.DANH_MUC c
    JOIN Tree t ON c.MaDanhMucCha = t.MaDanhMuc
    WHERE CHARINDEX(N'/' + c.MaDanhMuc + N'/', t.DuongDan) = 0 AND t.Cap < 150
)
SELECT
    COUNT(*) AS ReachableNodes,
    (SELECT COUNT(*) FROM dbo.DANH_MUC) AS TotalNodes,
    ISNULL(MAX(Cap), -1) AS MaxDepth,
    CASE
        WHEN COUNT(*) <> (SELECT COUNT(*) FROM dbo.DANH_MUC) THEN 'FAIL (Co node tach roi / chu trinh / mo coi)'
        WHEN ISNULL(MAX(Cap), 0) >= 100 THEN 'WARN (Vuot gioi han do sau sp_WebLuuDanhSach)'
        ELSE 'PASS'
    END AS Status
FROM Tree
OPTION (MAXRECURSION 200);

-- =========================================================
-- PHAN B. PHAT HIEN VONG LAP BAT THUONG TREN CHUYEN KHO
-- =========================================================

-- B1. Tu chuyen ve chinh kho nguon (CK_PCK_KHO)
SELECT
    'PCK_SELF_TRANSFER' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS IssueCount,
    N'Phieu chuyen co MaKhoNguon = MaKhoDich' AS Description
FROM dbo.PHIEU_CHUYEN_KHO
WHERE MaKhoNguon = MaKhoDich;

-- B2. Vong lap chuyen kho dang mo (DANG_CHUYEN / CHO_XU_LY) vd A -> B -> A hoac A -> B -> C -> A
-- Ghi chu: Vong chuyen kho hop le co the xay ra trong thuc te khi dieu phoi lai hang;
--          day la canh bao INFO de kiem soat bat thuong, khong tu dong coi la loi schema.
;WITH ActiveEdges AS (
    SELECT DISTINCT MaKhoNguon, MaKhoDich
    FROM dbo.PHIEU_CHUYEN_KHO
    WHERE TrangThai IN ('DANG_CHUYEN', 'CHO_XU_LY')
),
TransferWalk AS (
    SELECT
        e.MaKhoNguon AS StartKho,
        e.MaKhoDich  AS CurrentKho,
        1 AS Hops,
        CAST(N'/' + e.MaKhoNguon + N'/' + e.MaKhoDich + N'/' AS nvarchar(max)) AS PathKho,
        CAST(CASE WHEN e.MaKhoDich = e.MaKhoNguon THEN 1 ELSE 0 END AS bit) AS IsCycle
    FROM ActiveEdges e
    UNION ALL
    SELECT
        w.StartKho,
        e.MaKhoDich,
        w.Hops + 1,
        CAST(w.PathKho + e.MaKhoDich + N'/' AS nvarchar(max)),
        CAST(CASE WHEN e.MaKhoDich = w.StartKho THEN 1 ELSE 0 END AS bit)
    FROM TransferWalk w
    JOIN ActiveEdges e ON e.MaKhoNguon = w.CurrentKho
    WHERE w.IsCycle = 0 AND w.Hops < 10
      AND (e.MaKhoDich = w.StartKho OR CHARINDEX(N'/' + e.MaKhoDich + N'/', w.PathKho) = 0)
)
SELECT
    'PCK_ACTIVE_CYCLE' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'INFO') AS Status,
    COUNT(*) AS ActiveCyclePaths,
    N'Canh bao vong lap phieu chuyen dang mo (vi du A->B va B->A cung luc)' AS Description
FROM TransferWalk
WHERE IsCycle = 1
OPTION (MAXRECURSION 50);

-- =========================================================
-- PHAN C. TINH NHAT QUAN TEMPORAL TABLE (HANG_HOA / HANG_HOA_HISTORY)
-- =========================================================

-- C1. Cau hinh system-versioning & lien ket history table
SELECT
    'TEMP_CONFIG' AS CheckCode,
    CASE
        WHEN t.temporal_type = 2
         AND OBJECT_NAME(t.history_table_id) = 'HANG_HOA_HISTORY'
         AND p.period_type = 1
         AND COL_NAME(p.object_id, p.start_column_id) = 'SysStartTime'
         AND COL_NAME(p.object_id, p.end_column_id) = 'SysEndTime'
        THEN 'PASS' ELSE 'FAIL'
    END AS Status,
    t.temporal_type_desc,
    OBJECT_NAME(t.history_table_id) AS HistoryTable,
    COL_NAME(p.object_id, p.start_column_id) AS StartCol,
    COL_NAME(p.object_id, p.end_column_id) AS EndCol
FROM sys.tables t
LEFT JOIN sys.periods p ON p.object_id = t.object_id
WHERE t.object_id = OBJECT_ID(N'dbo.HANG_HOA');

-- C2. Dong bo cot giua HANG_HOA va HANG_HOA_HISTORY (ten, kieu, max_length, precision, scale, nullability)
;WITH CurrCols AS (
    SELECT c.column_id, c.name, ty.name AS type_name, c.max_length, c.precision, c.scale, c.is_nullable
    FROM sys.columns c JOIN sys.types ty ON ty.user_type_id = c.user_type_id
    WHERE c.object_id = OBJECT_ID(N'dbo.HANG_HOA')
),
HistCols AS (
    SELECT c.column_id, c.name, ty.name AS type_name, c.max_length, c.precision, c.scale, c.is_nullable
    FROM sys.columns c JOIN sys.types ty ON ty.user_type_id = c.user_type_id
    WHERE c.object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')
)
SELECT
    'TEMP_COL_PARITY' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS MismatchedColumns,
    N'So sanh cau truc cot giua HANG_HOA va HANG_HOA_HISTORY' AS Description
FROM CurrCols c
FULL OUTER JOIN HistCols h ON h.column_id = c.column_id
WHERE c.name IS NULL OR h.name IS NULL
   OR c.name <> h.name OR c.type_name <> h.type_name
   OR c.max_length <> h.max_length OR c.precision <> h.precision
   OR c.scale <> h.scale OR c.is_nullable <> h.is_nullable;

-- C3. Rang buoc tren HANG_HOA_HISTORY (ky vong 0 PK, 0 FK, 0 UQ, 0 triggers)
SELECT
    'TEMP_HIST_CONSTRAINTS' AS CheckCode,
    IIF((SELECT COUNT(*) FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) = 0
    AND (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')
                                                  OR referenced_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) = 0
    AND (SELECT COUNT(*) FROM sys.triggers WHERE parent_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) = 0,
    'PASS', 'WARN') AS Status,
    (SELECT COUNT(*) FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) AS KeyConstraints,
    (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')
                                             OR referenced_object_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) AS ForeignKeys,
    (SELECT COUNT(*) FROM sys.triggers WHERE parent_id = OBJECT_ID(N'dbo.HANG_HOA_HISTORY')) AS Triggers;

-- C4. Kiem tra tinh hop le moc thoi gian he thong tren ca ban hien hanh va lich su
DECLARE @MaxDt2 datetime2(7) = CONVERT(datetime2(7), '9999-12-31 23:59:59.9999999');

SELECT 'TEMP_CURR_OPEN_END' AS CheckCode,
       IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
       COUNT(*) AS IssueCount,
       N'Ban hien hanh co SysEndTime <> 9999-12-31 23:59:59.9999999 hoac SysStartTime > SysEndTime' AS Description
FROM dbo.HANG_HOA
WHERE SysEndTime <> @MaxDt2 OR SysStartTime > SysEndTime
UNION ALL
SELECT 'TEMP_HIST_INVALID_RANGE',
       IIF(COUNT(*) = 0, 'PASS', 'FAIL'),
       COUNT(*),
       N'Ban lich su co SysEndTime = MAX hoac SysStartTime > SysEndTime'
FROM dbo.HANG_HOA_HISTORY
WHERE SysEndTime = @MaxDt2 OR SysStartTime > SysEndTime
UNION ALL
SELECT 'TEMP_HIST_ZERO_LEN',
       IIF(COUNT(*) = 0, 'PASS', 'INFO'),
       COUNT(*),
       N'Ban lich su co khoang rong (SysStartTime = SysEndTime) do nhieu UPDATE trong cung 1 giao dich'
FROM dbo.HANG_HOA_HISTORY
WHERE SysStartTime = SysEndTime
UNION ALL
SELECT 'TEMP_HIST_DUP_KEY_TIME',
       IIF(COUNT(*) = 0, 'PASS', 'INFO'),
       COUNT(*),
       N'Trung (MaHangHoa, SysStartTime, SysEndTime) trong lich su - minh chung khong tu gan PK cho history'
FROM (
    SELECT MaHangHoa, SysStartTime, SysEndTime
    FROM dbo.HANG_HOA_HISTORY
    GROUP BY MaHangHoa, SysStartTime, SysEndTime
    HAVING COUNT(*) > 1
) x;

-- C5. Phat hien khoang thoi gian chong lap (overlap) cho cung 1 MaHangHoa tren FOR SYSTEM_TIME ALL
;WITH AllVer AS (
    SELECT
        MaHangHoa,
        SysStartTime,
        SysEndTime,
        ROW_NUMBER() OVER (PARTITION BY MaHangHoa ORDER BY SysStartTime, SysEndTime) AS rn
    FROM dbo.HANG_HOA FOR SYSTEM_TIME ALL
    WHERE SysStartTime < SysEndTime -- bo qua khoang rong do cung 1 giao dich
)
SELECT
    'TEMP_INTERVAL_OVERLAP' AS CheckCode,
    IIF(COUNT(*) = 0, 'PASS', 'FAIL') AS Status,
    COUNT(*) AS OverlapCount,
    N'Cac phien ban thoi gian (co do dai > 0) bi chong lap cung MaHangHoa' AS Description
FROM AllVer a
JOIN AllVer b
  ON a.MaHangHoa = b.MaHangHoa
 AND a.rn < b.rn
 AND a.SysStartTime < b.SysEndTime
 AND b.SysStartTime < a.SysEndTime;
