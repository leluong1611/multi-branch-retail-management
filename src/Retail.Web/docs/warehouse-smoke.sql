-- Run only against a database provisioned for these tests.
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE 'RetailCore[_]WebSmoke[_]%'
    THROW 52000, 'Select an isolated RetailCore_WebSmoke_ database.', 1;

DECLARE @staff varchar(32), @warehouse varchar(32), @foreignWarehouse varchar(32),
        @product varchar(32), @supplier varchar(32), @before int;
SELECT TOP (1) @staff=a.MaNhanVien, @warehouse=k.MaKho, @product=t.MaHangHoa, @before=t.SoLuongTon
FROM dbo.TAI_KHOAN a
JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh
JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh
JOIN dbo.TON_KHO t ON t.MaKho=k.MaKho
JOIN dbo.HANG_HOA h ON h.MaHangHoa=t.MaHangHoa
WHERE a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND h.TrangThai=1
ORDER BY k.MaKho, t.MaHangHoa, a.MaNhanVien;
SELECT TOP (1) @supplier=MaNhaCungCap FROM dbo.NHA_CUNG_CAP ORDER BY MaNhaCungCap;
SELECT TOP (1) @foreignWarehouse=MaKho
FROM dbo.KHO_HANG
WHERE MaChiNhanh<>(SELECT MaChiNhanh FROM dbo.KHO_HANG WHERE MaKho=@warehouse) AND TrangThai=1;
IF @staff IS NULL OR @supplier IS NULL OR @foreignWarehouse IS NULL
    THROW 52001, 'Test fixture is incomplete.', 1;

DECLARE @receipt varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-',''),
        @dispatch varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-',''),
        @invalid varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-','');

BEGIN TRANSACTION;
EXEC dbo.sp_TaoPhieuNhap @receipt,@warehouse,@staff,@supplier;
EXEC dbo.sp_ThemChiTietPhieuNhap @receipt,@staff,@product,2,1000;
EXEC dbo.sp_XacNhanPhieuNhap @receipt,@staff;
IF NOT EXISTS (SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@warehouse AND MaHangHoa=@product AND SoLuongTon=@before+2)
    THROW 52002, 'Receipt stock mismatch.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.PHIEU_NHAP WHERE MaPhieuNhap=@receipt AND TrangThai='XAC_NHAN')
    THROW 52003, 'Receipt state mismatch.', 1;
EXEC dbo.sp_TaoPhieuXuat @dispatch,@warehouse,@staff,N'Smoke';
EXEC dbo.sp_ThemChiTietPhieuXuat @dispatch,@staff,@product,1;
EXEC dbo.sp_XacNhanPhieuXuat @dispatch,@staff;
IF NOT EXISTS (SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@warehouse AND MaHangHoa=@product AND SoLuongTon=@before+1)
    THROW 52004, 'Dispatch stock mismatch.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.PHIEU_XUAT WHERE MaPhieuXuat=@dispatch AND TrangThai='XAC_NHAN')
    THROW 52005, 'Dispatch state mismatch.', 1;
ROLLBACK TRANSACTION;
PRINT 'Receipt and dispatch procedures: PASS';

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_TaoPhieuXuat @invalid,@warehouse,@staff,N'Smoke';
    EXEC dbo.sp_ThemChiTietPhieuXuat @invalid,@staff,@product,2147483647;
    EXEC dbo.sp_XacNhanPhieuXuat @invalid,@staff;
    THROW 52006, 'Oversized dispatch succeeded.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER()<>51005 THROW;
END CATCH;
IF EXISTS (SELECT 1 FROM dbo.PHIEU_XUAT WHERE MaPhieuXuat=@invalid)
    THROW 52007, 'Draft survived rollback.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@warehouse AND MaHangHoa=@product AND SoLuongTon=@before)
    THROW 52008, 'Rollback stock mismatch.', 1;
PRINT 'Insufficient stock and rollback: PASS';

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_TaoPhieuXuat @invalid,@foreignWarehouse,@staff,N'Smoke';
    THROW 52009, 'Cross-branch dispatch succeeded.', 1;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER()<>51001 THROW;
END CATCH;
PRINT 'Cross-branch dispatch rejected: PASS';
