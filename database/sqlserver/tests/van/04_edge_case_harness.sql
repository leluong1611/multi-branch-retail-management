/*
  04_edge_case_harness.sql
  Retail Core 021 - Kiem thu truong hop bien (fault-injection + rollback).
  Tac gia: Khanh Van (khvanng206) - Issue #4.
  CHI chay tren DB thu nghiem co lap ten bat dau bang RetailCore021_VanTest!
  TUYET DOI KHONG chay tren DB demo hoac production.
  Moi thay doi deu ROLLBACK o cuoi block; kiem tra lai so dong sau ROLLBACK.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() NOT LIKE N'RetailCore021[_]VanTest%'
    THROW 54000, 'Chi duoc phep chay tren DB thu nghiem co lap RetailCore021_VanTest*.', 1;

DECLARE @Results TABLE (CaseId varchar(12), CaseName nvarchar(120), Expected nvarchar(40), Actual nvarchar(40), Status varchar(8));

-- Case 1: Chu trinh da cap DANH_MUC (CYC1 -> CYC2 -> CYC1) qua DML truc tiep
-- Chung minh CK_DANHMUC_CHA KHONG chan chu trinh cap >= 2, va truy van de quy phat hien duoc.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.DANH_MUC (MaDanhMuc, TenDanhMuc, MaDanhMucCha) VALUES ('CYC1', N'Test A', NULL);
    INSERT INTO dbo.DANH_MUC (MaDanhMuc, TenDanhMuc, MaDanhMucCha) VALUES ('CYC2', N'Test B', 'CYC1');
    UPDATE dbo.DANH_MUC SET MaDanhMucCha = 'CYC2' WHERE MaDanhMuc = 'CYC1'; -- tao chu trinh 2 nut

    DECLARE @cycCnt int;
    ;WITH Walk AS (
        SELECT MaDanhMuc AS StartId, MaDanhMucCha AS ParentId, 0 AS Depth,
               CAST(N'/' + MaDanhMuc + N'/' AS nvarchar(max)) AS PathIds, CAST(0 AS bit) AS IsCycle
        FROM dbo.DANH_MUC
        UNION ALL
        SELECT w.StartId, p.MaDanhMucCha, w.Depth + 1,
               CAST(w.PathIds + p.MaDanhMuc + N'/' AS nvarchar(max)),
               CAST(CASE WHEN CHARINDEX(N'/' + p.MaDanhMuc + N'/', w.PathIds) > 0 THEN 1 ELSE 0 END AS bit)
        FROM Walk w JOIN dbo.DANH_MUC p ON p.MaDanhMuc = w.ParentId
        WHERE w.IsCycle = 0 AND w.Depth < 50
    )
    SELECT @cycCnt = COUNT(*) FROM Walk WHERE IsCycle = 1;
    ROLLBACK TRANSACTION;

    INSERT INTO @Results VALUES ('EC-01', N'CK_DANHMUC_CHA cho phep chu trinh 2 cap; CTE phat hien duoc',
        N'Cycles >= 2', N'Cycles = ' + CAST(@cycCnt AS nvarchar(10)), IIF(@cycCnt >= 2, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-01', N'Chu trinh 2 cap DANH_MUC', N'Cycles >= 2', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 2: Tu tham chieu truc tiep DANH_MUC (A -> A) phai bi CK_DANHMUC_CHA chan voi loi 547
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.DANH_MUC (MaDanhMuc, TenDanhMuc, MaDanhMucCha) VALUES ('SELF1', N'Self', 'SELF1');
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-02', N'DANH_MUC tu tro chinh no phai bi chan (547)', N'Error 547', N'Khong co loi', 'FAIL');
END TRY
BEGIN CATCH
    DECLARE @e2 int = ERROR_NUMBER();
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-02', N'DANH_MUC tu tro chinh no phai bi chan (547)', N'Error 547', N'Error ' + CAST(@e2 AS nvarchar(10)), IIF(@e2 = 547, 'PASS', 'FAIL'));
END CATCH;

-- Case 3: FK bi vo hieu hoa (NOCHECK) + chen dong mo coi -> detector phat hien, sau do CHECK lai & rollback
-- Luu y: ALTER TABLE NOCHECK la DDL transactional trong SQL Server, ROLLBACK khoi phuc nguyen trang.
BEGIN TRY
    BEGIN TRANSACTION;
    ALTER TABLE dbo.KHO_HANG NOCHECK CONSTRAINT FK_KHO_CHINHANH;
    INSERT INTO dbo.KHO_HANG (MaKho, MaChiNhanh, TenKho, TrangThai) VALUES ('KH_ORPH', 'CN_NOEXIST', N'Kho mo coi', 1);

    DECLARE @untrusted int = (SELECT COUNT(*) FROM sys.foreign_keys WHERE name = 'FK_KHO_CHINHANH' AND (is_disabled = 1 OR is_not_trusted = 1));
    DECLARE @orph int = (SELECT COUNT(*) FROM dbo.KHO_HANG k WHERE NOT EXISTS (SELECT 1 FROM dbo.CHI_NHANH c WHERE c.MaChiNhanh = k.MaChiNhanh));
    ROLLBACK TRANSACTION;

    INSERT INTO @Results VALUES ('EC-03', N'Phat hien FK disabled/untrusted va du lieu mo coi KHO_HANG',
        N'untrusted=1, orph=1', N'untrusted=' + CAST(@untrusted AS nvarchar(10)) + N', orph=' + CAST(@orph AS nvarchar(10)),
        IIF(@untrusted = 1 AND @orph = 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-03', N'Phat hien FK disabled va mo coi', N'untrusted=1, orph=1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 4: CHI_NHANH khong co KHO_HANG duoc phep o muc DDL (1-0..1, khong phai 1-1)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.CHI_NHANH (MaChiNhanh, TenChiNhanh, DiaChi, SoDienThoai) VALUES ('CN_NOKHO', N'CN Test', N'DC Test', '0909999999');
    DECLARE @noKhoCnt int = (
        SELECT COUNT(*) FROM dbo.CHI_NHANH c
        WHERE c.MaChiNhanh = 'CN_NOKHO' AND NOT EXISTS (SELECT 1 FROM dbo.KHO_HANG k WHERE k.MaChiNhanh = c.MaChiNhanh)
    );
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-04', N'CHI_NHANH khong co KHO_HANG hop le o DDL (1-0..1)',
        N'noKho = 1', N'noKho = ' + CAST(@noKhoCnt AS nvarchar(10)), IIF(@noKhoCnt = 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-04', N'CHI_NHANH khong co KHO_HANG', N'noKho = 1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 5: TAI_KHOAN vai tro VT05 khong co MaChiNhanh van lot qua DDL (chi sp_WebLuuDanhSach chan)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.TAI_KHOAN (MaNhanVien, HoTen, TenDangNhap, MatKhauHash, MaVaiTro, MaChiNhanh)
    VALUES ('NV_NULLCN', N'NV Test', N'nv_nullcn_test', N'fake_hash_only', 'VT05', NULL);
    DECLARE @badRole int = (SELECT COUNT(*) FROM dbo.TAI_KHOAN WHERE MaNhanVien = 'NV_NULLCN' AND MaVaiTro = 'VT05' AND MaChiNhanh IS NULL);
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-05', N'VT05 voi MaChiNhanh NULL lot qua DDL (can sp_WebLuuDanhSach)',
        N'badRole = 1', N'badRole = ' + CAST(@badRole AS nvarchar(10)), IIF(@badRole = 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-05', N'VT05 NULL chi nhanh', N'badRole = 1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 6: Ten chi nhanh rong / khoang trang lot qua DDL (thieu CHECK LEN(TRIM)>0)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.CHI_NHANH (MaChiNhanh, TenChiNhanh, DiaChi, SoDienThoai) VALUES ('CN_BLANK', N'   ', N'DC', '   ');
    DECLARE @blankCnt int = (SELECT COUNT(*) FROM dbo.CHI_NHANH WHERE MaChiNhanh = 'CN_BLANK' AND LEN(TRIM(TenChiNhanh)) = 0 AND LEN(TRIM(SoDienThoai)) = 0);
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-06', N'Chuoi khoang trang tren CHI_NHANH lot qua DDL',
        N'blankCnt = 1', N'blankCnt = ' + CAST(@blankCnt AS nvarchar(10)), IIF(@blankCnt = 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-06', N'Chuoi khoang trang', N'blankCnt = 1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 7: THANH_TOAN = 0 voi PhuongThucThanhToan NULL hop le theo CK_TT_PHUONGTHUC (BR-26 / DEC-41 vs CBR-18)
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @nv varchar(32) = (SELECT TOP 1 MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro = 'VT05' AND MaChiNhanh = 'CN01');
    INSERT INTO dbo.HOA_DON (MaHoaDon, MaChiNhanh, MaNhanVien, TrangThai) VALUES ('HD_ZERO', 'CN01', @nv, 'NHAP');
    INSERT INTO dbo.THANH_TOAN (MaHoaDon, PhuongThucThanhToan, SoTienThanhToan) VALUES ('HD_ZERO', NULL, 0);
    DECLARE @zeroPay int = (SELECT COUNT(*) FROM dbo.THANH_TOAN WHERE MaHoaDon = 'HD_ZERO' AND SoTienThanhToan = 0 AND PhuongThucThanhToan IS NULL);
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-07', N'THANH_TOAN = 0 & NULL phuong thuc hop le (doi chieu BR-26 vs CBR-18)',
        N'zeroPay = 1', N'zeroPay = ' + CAST(@zeroPay AS nvarchar(10)), IIF(@zeroPay = 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-07', N'THANH_TOAN 0 dong', N'zeroPay = 1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 8: CHI_TIET_PHIEU_NHAP cho phep 2 dong trung (MaPhieuNhap, MaHangHoa) khac gia nhap (khong co UQ)
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @nvKho varchar(32) = (SELECT TOP 1 MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro = 'VT04' AND MaChiNhanh = 'CN01');
    DECLARE @ncc varchar(32) = (SELECT TOP 1 MaNhaCungCap FROM dbo.NHA_CUNG_CAP);
    DECLARE @hh varchar(32) = (SELECT TOP 1 MaHangHoa FROM dbo.HANG_HOA);
    INSERT INTO dbo.PHIEU_NHAP (MaPhieuNhap, MaKho, MaNhaCungCap, MaNhanVien) VALUES ('PN_DUPTEST', 'KH01', @ncc, @nvKho);
    INSERT INTO dbo.CHI_TIET_PHIEU_NHAP (MaPhieuNhap, MaHangHoa, SoLuongNhap, GiaNhap) VALUES ('PN_DUPTEST', @hh, 2, 10000);
    INSERT INTO dbo.CHI_TIET_PHIEU_NHAP (MaPhieuNhap, MaHangHoa, SoLuongNhap, GiaNhap) VALUES ('PN_DUPTEST', @hh, 3, 12000);
    DECLARE @dupLines int = (SELECT COUNT(*) FROM dbo.CHI_TIET_PHIEU_NHAP WHERE MaPhieuNhap = 'PN_DUPTEST' AND MaHangHoa = @hh);
    ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-08', N'CHI_TIET_PHIEU_NHAP cho phep 2 dong cung hang khac gia nhap',
        N'dupLines = 2', N'dupLines = ' + CAST(@dupLines AS nvarchar(10)), IIF(@dupLines = 2, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-08', N'CTPN 2 dong cung hang', N'dupLines = 2', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Case 9: HANG_HOA Temporal - 2 lan UPDATE trong CUNG 1 giao dich tao phien ban do dai 0
-- LUU Y: Can WAITFOR/COMMIT de sinh history row that; dung 1 ma tam khong anh huong seed va tu don dep sau.
BEGIN TRY
    DECLARE @tPrice decimal(18,0) = 15000;
    DECLARE @tmpHh varchar(32) = 'HH_TEMP_EC09';
    DECLARE @dm varchar(32) = (SELECT TOP 1 MaDanhMuc FROM dbo.DANH_MUC);

    INSERT INTO dbo.HANG_HOA (MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD)
    VALUES (@tmpHh, N'Temporal EC09', @dm, N'cai', @tPrice, 'KHONG_HSD');

    WAITFOR DELAY '00:00:00.050';
    BEGIN TRANSACTION;
    UPDATE dbo.HANG_HOA SET GiaBan = 16000 WHERE MaHangHoa = @tmpHh;
    UPDATE dbo.HANG_HOA SET GiaBan = 17000 WHERE MaHangHoa = @tmpHh;
    COMMIT TRANSACTION;

    DECLARE @zeroLen int = (SELECT COUNT(*) FROM dbo.HANG_HOA_HISTORY WHERE MaHangHoa = @tmpHh AND SysStartTime = SysEndTime);
    DECLARE @histCnt int = (SELECT COUNT(*) FROM dbo.HANG_HOA_HISTORY WHERE MaHangHoa = @tmpHh);

    -- Don dep sach se ban ghi tam (dung dynamic SQL de tranh loi compile-time Msg 13560)
    ALTER TABLE dbo.HANG_HOA SET (SYSTEM_VERSIONING = OFF);
    EXEC sys.sp_executesql N'DELETE FROM dbo.HANG_HOA_HISTORY WHERE MaHangHoa = @p;', N'@p varchar(32)', @p = @tmpHh;
    DELETE FROM dbo.HANG_HOA WHERE MaHangHoa = @tmpHh;
    DELETE FROM dbo.NHAT_KY_HE_THONG WHERE LoaiDoiTuong = N'HANG_HOA' AND MaDoiTuong = @tmpHh;
    ALTER TABLE dbo.HANG_HOA SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.HANG_HOA_HISTORY, DATA_CONSISTENCY_CHECK = ON));

    INSERT INTO @Results VALUES ('EC-09', N'2 UPDATE cung giao dich tren HANG_HOA tao history khoang rong (SysStart=SysEnd)',
        N'hist>=2, zeroLen>=1', N'hist=' + CAST(@histCnt AS nvarchar(10)) + N', zeroLen=' + CAST(@zeroLen AS nvarchar(10)),
        IIF(@histCnt >= 2 AND @zeroLen >= 1, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @Results VALUES ('EC-09', N'Temporal khoang rong cung giao dich', N'hist>=2, zeroLen>=1', N'ERR ' + CAST(ERROR_NUMBER() AS nvarchar(10)), 'FAIL');
END CATCH;

-- Xac minh DB quay ve dung trang thai sach sau test
SELECT CaseId, CaseName, Expected, Actual, Status FROM @Results ORDER BY CaseId;

SELECT
    'POST_CHECK_CLEAN' AS CheckCode,
    IIF(EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE MaDanhMuc IN ('CYC1','CYC2','SELF1'))
     OR EXISTS (SELECT 1 FROM dbo.KHO_HANG WHERE MaKho = 'KH_ORPH')
     OR EXISTS (SELECT 1 FROM dbo.CHI_NHANH WHERE MaChiNhanh IN ('CN_NOKHO','CN_BLANK'))
     OR EXISTS (SELECT 1 FROM dbo.TAI_KHOAN WHERE MaNhanVien = 'NV_NULLCN')
     OR EXISTS (SELECT 1 FROM dbo.HANG_HOA WHERE MaHangHoa = 'HH_TEMP_EC09')
     OR EXISTS (SELECT 1 FROM dbo.HANG_HOA_HISTORY WHERE MaHangHoa = 'HH_TEMP_EC09')
     OR EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1),
     'FAIL', 'PASS') AS Status,
    (SELECT COUNT(*) FROM dbo.DANH_MUC) AS DanhMucRows,
    (SELECT COUNT(*) FROM dbo.HANG_HOA) AS HangHoaRows,
    (SELECT COUNT(*) FROM dbo.HANG_HOA_HISTORY) AS HistoryRows;
