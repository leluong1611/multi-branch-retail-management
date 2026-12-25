/*
  02_integrity_orphan_duplicates.sql
  Retail Core 021 - Phat hien du lieu mo coi (39 FK), khoa trung lap, chuoi rong,
  va sai lech toan ven ngu nghia lien bang (chi doc / READ-ONLY).
  Tac gia phan kiem tra: Khanh Van (khvanng206) - Issue #4.
  Khac voi scripts/demo/validate.sql: chay duoc tren moi DB Retail Core 021,
  khong gioi han ten DB demo, khong sua du lieu.
  Ky vong tren DB sach: Tat ca kiem tra FAIL/ERROR deu tra 0 dong vi pham.
*/
SET NOCOUNT ON;

DECLARE @Issues TABLE (
    CheckCode   varchar(20),
    Severity    varchar(10), -- ERROR | WARN | INFO
    CheckName   nvarchar(120),
    IssueCount  int,
    Expected    nvarchar(60)
);

-- 1. Quet dong du lieu mo coi (ORPHAN) cho TOAN BO 39 FK trong sys.foreign_keys
-- (Phat hien duoc ca khi FK bi DISABLE hoac them bang WITH NOCHECK)
DECLARE @fkName sysname, @childSchema sysname, @childTbl sysname,
        @parentSchema sysname, @parentTbl sysname,
        @joinCond nvarchar(max), @notNullCond nvarchar(max),
        @sql nvarchar(max), @orphanCnt int;

DECLARE fk_cur CURSOR LOCAL FAST_FORWARD FOR
SELECT
    fk.name,
    SCHEMA_NAME(ct.schema_id), ct.name,
    SCHEMA_NAME(pt.schema_id), pt.name,
    STRING_AGG(N'c.' + QUOTENAME(cc.name) + N' = p.' + QUOTENAME(pc.name), N' AND ')
        WITHIN GROUP (ORDER BY fkc.constraint_column_id),
    STRING_AGG(N'c.' + QUOTENAME(cc.name) + N' IS NOT NULL', N' AND ')
        WITHIN GROUP (ORDER BY fkc.constraint_column_id)
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
JOIN sys.tables ct ON ct.object_id = fk.parent_object_id
JOIN sys.tables pt ON pt.object_id = fk.referenced_object_id
JOIN sys.columns cc ON cc.object_id = fkc.parent_object_id AND cc.column_id = fkc.parent_column_id
JOIN sys.columns pc ON pc.object_id = fkc.referenced_object_id AND pc.column_id = fkc.referenced_column_id
GROUP BY fk.name, ct.schema_id, ct.name, pt.schema_id, pt.name
ORDER BY fk.name;

OPEN fk_cur;
FETCH NEXT FROM fk_cur INTO @fkName, @childSchema, @childTbl, @parentSchema, @parentTbl, @joinCond, @notNullCond;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'SELECT @cnt = COUNT(*) FROM ' + QUOTENAME(@childSchema) + N'.' + QUOTENAME(@childTbl)
             + N' AS c WHERE ' + @notNullCond
             + N' AND NOT EXISTS (SELECT 1 FROM ' + QUOTENAME(@parentSchema) + N'.' + QUOTENAME(@parentTbl)
             + N' AS p WHERE ' + @joinCond + N');';
    EXEC sys.sp_executesql @sql, N'@cnt int OUTPUT', @cnt = @orphanCnt OUTPUT;

    IF @orphanCnt > 0
        INSERT INTO @Issues VALUES ('ORPHAN_' + LEFT(@fkName, 12), 'ERROR',
            N'Du lieu mo coi tai FK ' + @fkName + N' (' + @childTbl + N' -> ' + @parentTbl + N')', @orphanCnt, N'0');

    FETCH NEXT FROM fk_cur INTO @fkName, @childSchema, @childTbl, @parentSchema, @parentTbl, @joinCond, @notNullCond;
END;
CLOSE fk_cur;
DEALLOCATE fk_cur;

INSERT INTO @Issues
SELECT 'ORPHAN_SUMMARY',
       IIF(EXISTS (SELECT 1 FROM @Issues WHERE CheckCode LIKE 'ORPHAN[_]%' AND CheckCode <> 'ORPHAN_SUMMARY'), 'ERROR', 'PASS'),
       N'Tong so FK phat hien du lieu mo coi (tren 39 FK)',
       (SELECT COUNT(*) FROM @Issues WHERE CheckCode LIKE 'ORPHAN[_]%' AND CheckCode <> 'ORPHAN_SUMMARY'),
       N'0';

-- 2. Kiem tra trung lap khoa ghep va khoa thay the (ca khi index/constraint bi vo hieu hoa)
INSERT INTO @Issues
SELECT 'DUP_TONKHO_PK', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap PK ghep TON_KHO(MaKho, MaHangHoa)', COUNT(*), N'0'
FROM (SELECT MaKho, MaHangHoa FROM dbo.TON_KHO GROUP BY MaKho, MaHangHoa HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_CTHD_PAIR', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ ghep CHI_TIET_HOA_DON(MaHoaDon, MaHangHoa)', COUNT(*), N'0'
FROM (SELECT MaHoaDon, MaHangHoa FROM dbo.CHI_TIET_HOA_DON GROUP BY MaHoaDon, MaHangHoa HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_CTPX_PAIR', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ ghep CHI_TIET_PHIEU_XUAT(MaPhieuXuat, MaHangHoa)', COUNT(*), N'0'
FROM (SELECT MaPhieuXuat, MaHangHoa FROM dbo.CHI_TIET_PHIEU_XUAT GROUP BY MaPhieuXuat, MaHangHoa HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_CTCK_PAIR', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ ghep CHI_TIET_CHUYEN_KHO(MaPhieuChuyen, MaHangHoa)', COUNT(*), N'0'
FROM (SELECT MaPhieuChuyen, MaHangHoa FROM dbo.CHI_TIET_CHUYEN_KHO GROUP BY MaPhieuChuyen, MaHangHoa HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_KHO_CN', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ KHO_HANG(MaChiNhanh)', COUNT(*), N'0'
FROM (SELECT MaChiNhanh FROM dbo.KHO_HANG GROUP BY MaChiNhanh HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_KH_SDT', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ KHACH_HANG(SoDienThoai)', COUNT(*), N'0'
FROM (SELECT SoDienThoai FROM dbo.KHACH_HANG GROUP BY SoDienThoai HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_TK_USER', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ TAI_KHOAN(TenDangNhap)', COUNT(*), N'0'
FROM (SELECT TenDangNhap FROM dbo.TAI_KHOAN GROUP BY TenDangNhap HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_VT_TEN', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ VAI_TRO(TenVaiTro)', COUNT(*), N'0'
FROM (SELECT TenVaiTro FROM dbo.VAI_TRO GROUP BY TenVaiTro HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_TT_HD', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ THANH_TOAN(MaHoaDon)', COUNT(*), N'0'
FROM (SELECT MaHoaDon FROM dbo.THANH_TOAN GROUP BY MaHoaDon HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_LSD_HD', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ LICH_SU_DIEM(MaHoaDon)', COUNT(*), N'0'
FROM (SELECT MaHoaDon FROM dbo.LICH_SU_DIEM GROUP BY MaHoaDon HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_CLCK_CT', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UQ CHENH_LECH_CHUYEN_KHO(MaChiTietChuyen)', COUNT(*), N'0'
FROM (SELECT MaChiTietChuyen FROM dbo.CHENH_LECH_CHUYEN_KHO GROUP BY MaChiTietChuyen HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_BDK_BAN', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UX loc BIEN_DONG_KHO(MaChiTietHoaDon)', COUNT(*), N'0'
FROM (SELECT MaChiTietHoaDon FROM dbo.BIEN_DONG_KHO WHERE MaChiTietHoaDon IS NOT NULL GROUP BY MaChiTietHoaDon HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_BDK_NHAP', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UX loc BIEN_DONG_KHO(MaChiTietNhap)', COUNT(*), N'0'
FROM (SELECT MaChiTietNhap FROM dbo.BIEN_DONG_KHO WHERE MaChiTietNhap IS NOT NULL GROUP BY MaChiTietNhap HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_BDK_XUAT', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UX loc BIEN_DONG_KHO(MaChiTietXuat)', COUNT(*), N'0'
FROM (SELECT MaChiTietXuat FROM dbo.BIEN_DONG_KHO WHERE MaChiTietXuat IS NOT NULL GROUP BY MaChiTietXuat HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'DUP_BDK_CHUYEN', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'Trung lap UX loc BIEN_DONG_KHO(MaChiTietChuyen, LoaiBienDong)', COUNT(*), N'0'
FROM (SELECT MaChiTietChuyen, LoaiBienDong FROM dbo.BIEN_DONG_KHO WHERE MaChiTietChuyen IS NOT NULL GROUP BY MaChiTietChuyen, LoaiBienDong HAVING COUNT(*) > 1) d;

-- 3. Quan sat cac cap / cot khong co UQ (chi canh bao INFO, khong coi la loi DDL)
INSERT INTO @Issues
SELECT 'INFO_CTPN_PAIR', 'INFO',
       N'Cap lap CHI_TIET_PHIEU_NHAP(MaPhieuNhap, MaHangHoa) - khong co UQ', COUNT(*), N'Theo doi (cho phep khac gia nhap)'
FROM (SELECT MaPhieuNhap, MaHangHoa FROM dbo.CHI_TIET_PHIEU_NHAP GROUP BY MaPhieuNhap, MaHangHoa HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'INFO_HH_MAVACH_DUP', 'INFO',
       N'MaVach trung nhau (khac NULL) tren HANG_HOA - khong co UQ', COUNT(*), N'Theo doi (BR-03 chi rang buoc MaHangHoa)'
FROM (SELECT MaVach FROM dbo.HANG_HOA WHERE MaVach IS NOT NULL GROUP BY MaVach HAVING COUNT(*) > 1) d
UNION ALL
SELECT 'INFO_HH_MAVACH_NULL', 'INFO',
       N'So mat hang co MaVach IS NULL', COUNT(*), N'Ghi nhan (seed = 100/100)'
FROM dbo.HANG_HOA WHERE MaVach IS NULL
UNION ALL
SELECT 'INFO_CN_DUP_TEN', 'INFO',
       N'Ten chi nhanh trung nhau tren CHI_NHANH (rui ro GROUP BY ten nhu Q04)', COUNT(*), N'0'
FROM (SELECT TenChiNhanh FROM dbo.CHI_NHANH GROUP BY TenChiNhanh HAVING COUNT(*) > 1) d;

-- 4. Kiem tra toan ven ngu nghia lien bang (khong the chan bang 1 FK don)
INSERT INTO @Issues
SELECT 'SEM_CN_NO_KHO', IIF(COUNT(*)=0,'PASS','WARN'),
       N'Chi nhanh chua co KHO_HANG (DB cho phep 0..1; CBR-02 ky vong 1..1)', COUNT(*), N'0'
FROM dbo.CHI_NHANH c
WHERE NOT EXISTS (SELECT 1 FROM dbo.KHO_HANG k WHERE k.MaChiNhanh = c.MaChiNhanh)
UNION ALL
SELECT 'SEM_TK_ROLE_CN', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'TAI_KHOAN sai quy tac MaChiNhanh theo vai tro (VT01/02 NULL; VT03-05 NOT NULL)', COUNT(*), N'0'
FROM dbo.TAI_KHOAN
WHERE (MaVaiTro IN ('VT01','VT02') AND MaChiNhanh IS NOT NULL)
   OR (MaVaiTro IN ('VT03','VT04','VT05') AND MaChiNhanh IS NULL)
UNION ALL
SELECT 'SEM_BDK_XOR_SRC', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'BIEN_DONG_KHO vi pham dung 1 trong 4 nguon chung tu', COUNT(*), N'0'
FROM dbo.BIEN_DONG_KHO
WHERE (CASE WHEN MaChiTietNhap IS NOT NULL THEN 1 ELSE 0 END
     + CASE WHEN MaChiTietXuat IS NOT NULL THEN 1 ELSE 0 END
     + CASE WHEN MaChiTietChuyen IS NOT NULL THEN 1 ELSE 0 END
     + CASE WHEN MaChiTietHoaDon IS NOT NULL THEN 1 ELSE 0 END) <> 1
UNION ALL
SELECT 'SEM_BDK_NHAP_MISM', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'BIEN_DONG_KHO(NHAP_KHO) lech kho/hang/so luong so voi CHI_TIET_PHIEU_NHAP', COUNT(*), N'0'
FROM dbo.BIEN_DONG_KHO b
JOIN dbo.CHI_TIET_PHIEU_NHAP d ON d.MaChiTietNhap = b.MaChiTietNhap
JOIN dbo.PHIEU_NHAP p ON p.MaPhieuNhap = d.MaPhieuNhap
WHERE b.LoaiBienDong <> 'NHAP_KHO' OR b.MaKho <> p.MaKho OR b.MaHangHoa <> d.MaHangHoa OR b.SoLuongBienDong <> d.SoLuongNhap
UNION ALL
SELECT 'SEM_BDK_XUAT_MISM', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'BIEN_DONG_KHO(XUAT_KHO) lech kho/hang/so luong so voi CHI_TIET_PHIEU_XUAT', COUNT(*), N'0'
FROM dbo.BIEN_DONG_KHO b
JOIN dbo.CHI_TIET_PHIEU_XUAT d ON d.MaChiTietXuat = b.MaChiTietXuat
JOIN dbo.PHIEU_XUAT p ON p.MaPhieuXuat = d.MaPhieuXuat
WHERE b.LoaiBienDong <> 'XUAT_KHO' OR b.MaKho <> p.MaKho OR b.MaHangHoa <> d.MaHangHoa OR b.SoLuongBienDong <> -d.SoLuongXuat
UNION ALL
SELECT 'SEM_BDK_BAN_MISM', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'BIEN_DONG_KHO(XUAT_BAN) lech kho/hang/so luong so voi CHI_TIET_HOA_DON', COUNT(*), N'0'
FROM dbo.BIEN_DONG_KHO b
JOIN dbo.CHI_TIET_HOA_DON d ON d.MaChiTietHoaDon = b.MaChiTietHoaDon
JOIN dbo.HOA_DON h ON h.MaHoaDon = d.MaHoaDon
JOIN dbo.KHO_HANG k ON k.MaChiNhanh = h.MaChiNhanh
WHERE b.LoaiBienDong <> 'XUAT_BAN' OR b.MaKho <> k.MaKho OR b.MaHangHoa <> d.MaHangHoa OR b.SoLuongBienDong <> -d.SoLuongBan
UNION ALL
SELECT 'SEM_BDK_CHUYEN_MISM', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'BIEN_DONG_KHO(CHUYEN) lech kho/hang so voi PHIEU_CHUYEN_KHO', COUNT(*), N'0'
FROM dbo.BIEN_DONG_KHO b
JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaChiTietChuyen = b.MaChiTietChuyen
JOIN dbo.PHIEU_CHUYEN_KHO p ON p.MaPhieuChuyen = d.MaPhieuChuyen
WHERE b.MaHangHoa <> d.MaHangHoa
   OR (b.LoaiBienDong = 'XUAT_CHUYEN' AND (b.MaKho <> p.MaKhoNguon OR b.SoLuongBienDong <> -d.SoLuongThucGui))
   OR (b.LoaiBienDong = 'NHAP_CHUYEN' AND (b.MaKho <> p.MaKhoDich  OR b.SoLuongBienDong <> d.SoLuongThucNhan))
UNION ALL
SELECT 'SEM_LSD_KH_MISM', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'LICH_SU_DIEM sai khach hang, sai trang thai HD hoac sai cong thuc diem (10.000 = 1)', COUNT(*), N'0'
FROM dbo.LICH_SU_DIEM l
JOIN dbo.HOA_DON h ON h.MaHoaDon = l.MaHoaDon
LEFT JOIN dbo.THANH_TOAN t ON t.MaHoaDon = h.MaHoaDon
WHERE h.TrangThai <> 'HOAN_TAT'
   OR h.MaKhachHang IS NULL
   OR l.MaKhachHang <> h.MaKhachHang
   OR t.MaThanhToan IS NULL
   OR l.SoDiemThayDoi <> FLOOR(t.SoTienThanhToan / 10000.0)
UNION ALL
SELECT 'SEM_HD_NV_CN_DIFF', 'INFO',
       N'HOA_DON.MaChiNhanh khac TAI_KHOAN.MaChiNhanh hien tai (co the do dieu chuyen NV)', COUNT(*), N'Theo doi (khong tu ket luan loi)'
FROM dbo.HOA_DON h
JOIN dbo.TAI_KHOAN tk ON tk.MaNhanVien = h.MaNhanVien
WHERE tk.MaChiNhanh IS NOT NULL AND tk.MaChiNhanh <> h.MaChiNhanh
UNION ALL
SELECT 'SEM_CLCK_MATH', IIF(COUNT(*)=0,'PASS','ERROR'),
       N'CHENH_LECH_CHUYEN_KHO lech toan hoc: SoLuongKiemDem + SoLuongThatThoat <> SoLuongThucGui (DA_XU_LY)', COUNT(*), N'0'
FROM dbo.CHENH_LECH_CHUYEN_KHO c
JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaChiTietChuyen = c.MaChiTietChuyen
WHERE c.TrangThaiXuLy = 'DA_XU_LY'
  AND (d.SoLuongThucGui IS NULL OR c.SoLuongKiemDem + c.SoLuongThatThoat <> d.SoLuongThucGui);

-- 5. Kiem tra chuoi rong / chi chua khoang trang (DDL chua co CHECK LEN(TRIM(...))>0)
INSERT INTO @Issues
SELECT 'BLANK_TEXT', IIF(COUNT(*)=0,'PASS','WARN'),
       N'Gia tri chuoi rong/khoang trang o cot ten/SDT/ma bat buoc', COUNT(*), N'0'
FROM (
    SELECT 'CHI_NHANH.TenChiNhanh' AS Col FROM dbo.CHI_NHANH WHERE LEN(TRIM(TenChiNhanh)) = 0
    UNION ALL SELECT 'CHI_NHANH.SoDienThoai' FROM dbo.CHI_NHANH WHERE LEN(TRIM(SoDienThoai)) = 0
    UNION ALL SELECT 'DANH_MUC.TenDanhMuc' FROM dbo.DANH_MUC WHERE LEN(TRIM(TenDanhMuc)) = 0
    UNION ALL SELECT 'HANG_HOA.TenHangHoa' FROM dbo.HANG_HOA WHERE LEN(TRIM(TenHangHoa)) = 0
    UNION ALL SELECT 'HANG_HOA.DonViTinh' FROM dbo.HANG_HOA WHERE LEN(TRIM(DonViTinh)) = 0
    UNION ALL SELECT 'KHACH_HANG.HoTen' FROM dbo.KHACH_HANG WHERE LEN(TRIM(HoTen)) = 0
    UNION ALL SELECT 'KHACH_HANG.SoDienThoai' FROM dbo.KHACH_HANG WHERE LEN(TRIM(SoDienThoai)) = 0
    UNION ALL SELECT 'NHA_CUNG_CAP.TenNhaCungCap' FROM dbo.NHA_CUNG_CAP WHERE LEN(TRIM(TenNhaCungCap)) = 0
    UNION ALL SELECT 'TAI_KHOAN.HoTen' FROM dbo.TAI_KHOAN WHERE LEN(TRIM(HoTen)) = 0
    UNION ALL SELECT 'TAI_KHOAN.TenDangNhap' FROM dbo.TAI_KHOAN WHERE LEN(TRIM(TenDangNhap)) = 0
) b;

SELECT CheckCode, Severity, CheckName, IssueCount, Expected
FROM @Issues
ORDER BY CASE Severity WHEN 'ERROR' THEN 1 WHEN 'WARN' THEN 2 WHEN 'INFO' THEN 3 ELSE 4 END, CheckCode;
