-- ============================================================================
-- Mạnh (Nhóm 9 · CSDL K75 · Issue #5)
-- Script kiểm tra trường hợp biên SQL cho Q01–Q20, 3 View, Function & 5 Index
-- Phạm vi: Chỉ chạy trên database thử nghiệm cô lập RetailCore_ManhTest_*
--          (đã cài migrations 001–010, 013 và Web SQL 014–021).
-- An toàn: Mọi dữ liệu giả lập đều nằm trong TRANSACTION và ROLLBACK cuối ca.
--          Không sửa schema, không sửa migration, không động DB demo.
-- ============================================================================
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

IF DB_NAME() NOT LIKE 'RetailCore[_]ManhTest[_]%'
    THROW 54000, N'Chỉ được chạy trên database thử nghiệm cô lập (RetailCore_ManhTest_*).', 1;

IF OBJECT_ID('dbo.vw_TonKho', 'V') IS NULL
   OR OBJECT_ID('dbo.vw_DoanhThuNgay', 'V') IS NULL
   OR OBJECT_ID('dbo.vw_DanhMucCongKhai', 'V') IS NULL
   OR OBJECT_ID('dbo.fn_TongTienHoaDon', 'FN') IS NULL
   OR OBJECT_ID('dbo.fn_GiaTaiThoiDiem', 'IF') IS NULL
    THROW 54001, N'Thiếu View hoặc Function của migration 008.', 1;

IF COL_LENGTH('dbo.LICH_SU_DIEM', 'LoaiBienDong') IS NOT NULL
    THROW 54002, N'Phát hiện cột LoaiBienDong trên LICH_SU_DIEM (cần nâng cấp Core 021).', 1;

PRINT N'=== BẮT ĐẦU KIỂM TRA TRƯỜNG HỢP BIÊN CORE 021 ===';
DECLARE @pass int = 0, @fail int = 0;

-- Biến dữ liệu nền lấy từ seed
DECLARE @cat varchar(32) = (SELECT TOP(1) MaDanhMuc FROM dbo.DANH_MUC ORDER BY MaDanhMuc);
DECLARE @branch varchar(32) = (SELECT TOP(1) MaChiNhanh FROM dbo.CHI_NHANH WHERE TrangThai = 1 ORDER BY MaChiNhanh);
DECLARE @kho varchar(32) = (SELECT TOP(1) MaKho FROM dbo.KHO_HANG WHERE MaChiNhanh = @branch);
DECLARE @seller varchar(32) = (SELECT TOP(1) MaNhanVien FROM dbo.TAI_KHOAN WHERE MaChiNhanh = @branch AND MaVaiTro = 'VT05' AND TrangThai = 1 ORDER BY MaNhanVien);
DECLARE @hh varchar(32) = (SELECT TOP(1) MaHangHoa FROM dbo.HANG_HOA WHERE TrangThai = 1 AND GiaBan >= 10000 ORDER BY MaHangHoa);

IF @cat IS NULL OR @branch IS NULL OR @kho IS NULL OR @seller IS NULL OR @hh IS NULL
    THROW 54003, N'Dữ liệu seed chưa đầy đủ.', 1;

-- ----------------------------------------------------------------------------
-- TC01: Q03 - Điều kiện TrangThai='HOAN_TAT' đặt trong ON so với WHERE
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai)
    VALUES ('TC_HH_DRAFT', N'Hàng chỉ có nháp', @cat, N'Cái', 10000, 'KHONG_HSD', 1);
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, MaKhachHang, TrangThai)
    VALUES ('TC_HD_DRAFT', @branch, @seller, NULL, 'NHAP');
    INSERT dbo.CHI_TIET_HOA_DON(MaHoaDon, MaHangHoa, SoLuongBan, DonGiaBan)
    VALUES ('TC_HD_DRAFT', 'TC_HH_DRAFT', 1, 10000);

    DECLARE @q03_on int = (
        SELECT COUNT(*) FROM (
            SELECT h.MaHangHoa
            FROM dbo.HANG_HOA h
            LEFT JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHangHoa = h.MaHangHoa
            LEFT JOIN dbo.HOA_DON a ON a.MaHoaDon = d.MaHoaDon AND a.TrangThai = 'HOAN_TAT'
            WHERE h.MaHangHoa = 'TC_HH_DRAFT'
            GROUP BY h.MaHangHoa
            HAVING COUNT(a.MaHoaDon) = 0
        ) x
    );
    DECLARE @q03_where int = (
        SELECT COUNT(*) FROM (
            SELECT h.MaHangHoa
            FROM dbo.HANG_HOA h
            LEFT JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHangHoa = h.MaHangHoa
            LEFT JOIN dbo.HOA_DON a ON a.MaHoaDon = d.MaHoaDon
            WHERE h.MaHangHoa = 'TC_HH_DRAFT' AND a.TrangThai = 'HOAN_TAT'
            GROUP BY h.MaHangHoa
            HAVING COUNT(a.MaHoaDon) = 0
        ) x
    );
    IF @q03_on = 1 AND @q03_where = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC01 Q03: ON giữ đúng hàng chỉ có hóa đơn NHAP (1), WHERE làm mất dòng (0).'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC01 Q03: on=', @q03_on, ', where=', @q03_where); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC01 Q03 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC02: Q04 - Hai chi nhánh trùng tên + một chi nhánh 0 hóa đơn hoàn tất
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.CHI_NHANH(MaChiNhanh, TenChiNhanh, DiaChi, SoDienThoai, TrangThai)
    VALUES ('TC_CN_A', N'Retail Trùng Tên', N'Addr A', '0901000001', 1),
           ('TC_CN_B', N'Retail Trùng Tên', N'Addr B', '0901000002', 1),
           ('TC_CN_C', N'Retail Chưa Bán', N'Addr C', '0901000003', 1);
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_Q04_1', 'TC_CN_A', @seller, '2026-06-01T10:00:00+07:00', '2026-06-01T10:05:00+07:00', 'HOAN_TAT'),
           ('TC_Q04_2', 'TC_CN_A', @seller, '2026-06-01T11:00:00+07:00', '2026-06-01T11:05:00+07:00', 'HOAN_TAT'),
           ('TC_Q04_3', 'TC_CN_A', @seller, '2026-06-01T12:00:00+07:00', NULL, 'NHAP'),
           ('TC_Q04_4', 'TC_CN_B', @seller, '2026-06-01T13:00:00+07:00', '2026-06-01T13:05:00+07:00', 'HOAN_TAT');
    INSERT dbo.THANH_TOAN(MaHoaDon, PhuongThucThanhToan, SoTienThanhToan)
    VALUES ('TC_Q04_1', 'TIEN_MAT', 10000),
           ('TC_Q04_2', 'TIEN_MAT', 5000),
           ('TC_Q04_3', 'TIEN_MAT', 800000),
           ('TC_Q04_4', 'CHUYEN_KHOAN', 30000);

    DECLARE @q04_old_rows int = (
        SELECT COUNT(*) FROM (
            SELECT c.TenChiNhanh
            FROM dbo.CHI_NHANH c JOIN dbo.HOA_DON h ON h.MaChiNhanh = c.MaChiNhanh JOIN dbo.THANH_TOAN t ON t.MaHoaDon = h.MaHoaDon
            WHERE h.TrangThai = 'HOAN_TAT' AND c.MaChiNhanh IN ('TC_CN_A','TC_CN_B','TC_CN_C')
            GROUP BY c.TenChiNhanh
        ) x
    );
    DECLARE @q04_fixed_rows int, @q04_a decimal(18,0), @q04_b decimal(18,0);
    SELECT @q04_fixed_rows = COUNT(*),
           @q04_a = MAX(CASE WHEN MaChiNhanh = 'TC_CN_A' THEN DoanhThu END),
           @q04_b = MAX(CASE WHEN MaChiNhanh = 'TC_CN_B' THEN DoanhThu END)
    FROM (
        SELECT c.MaChiNhanh, c.TenChiNhanh, SUM(t.SoTienThanhToan) AS DoanhThu
        FROM dbo.CHI_NHANH c JOIN dbo.HOA_DON h ON h.MaChiNhanh = c.MaChiNhanh JOIN dbo.THANH_TOAN t ON t.MaHoaDon = h.MaHoaDon
        WHERE h.TrangThai = 'HOAN_TAT' AND c.MaChiNhanh IN ('TC_CN_A','TC_CN_B','TC_CN_C')
        GROUP BY c.MaChiNhanh, c.TenChiNhanh
    ) x;
    DECLARE @q04_left_c decimal(18,0) = (
        SELECT COALESCE(SUM(t.SoTienThanhToan), 0)
        FROM dbo.CHI_NHANH c
        LEFT JOIN dbo.HOA_DON h ON h.MaChiNhanh = c.MaChiNhanh AND h.TrangThai = 'HOAN_TAT'
        LEFT JOIN dbo.THANH_TOAN t ON t.MaHoaDon = h.MaHoaDon
        WHERE c.MaChiNhanh = 'TC_CN_C'
    );
    IF @q04_old_rows = 1 AND @q04_fixed_rows = 2 AND @q04_a = 15000 AND @q04_b = 30000 AND @q04_left_c = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC02 Q04: GROUP BY cũ gộp còn 1 dòng; Q04 hiện tại tách đúng A=15000, B=30000; INNER JOIN ẩn C=0.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC02 Q04: old=', @q04_old_rows, ', fixed=', @q04_fixed_rows, ', A=', @q04_a, ', B=', @q04_b); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC02 Q04 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC03: Q06 - Hàng bằng giá TB bị loại; hàng ngừng bán kéo lệch TB danh mục
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.DANH_MUC(MaDanhMuc, TenDanhMuc, MaDanhMucCha) VALUES ('TC_DM_EQ', N'DM Đồng giá', NULL), ('TC_DM_IN', N'DM Có hàng ngừng', NULL);
    INSERT dbo.HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai)
    VALUES ('TC_EQ1', N'Đồng giá 1', 'TC_DM_EQ', N'Cái', 10000, 'KHONG_HSD', 1),
           ('TC_EQ2', N'Đồng giá 2', 'TC_DM_EQ', N'Cái', 10000, 'KHONG_HSD', 1),
           ('TC_IN1', N'Đang bán rẻ', 'TC_DM_IN', N'Cái', 10000, 'KHONG_HSD', 1),
           ('TC_IN2', N'Ngừng bán đắt', 'TC_DM_IN', N'Cái', 50000, 'KHONG_HSD', 0);

    DECLARE @q06_eq int = (SELECT COUNT(*) FROM dbo.HANG_HOA h WHERE h.MaDanhMuc = 'TC_DM_EQ' AND h.GiaBan > (SELECT AVG(x.GiaBan) FROM dbo.HANG_HOA x WHERE x.MaDanhMuc = h.MaDanhMuc));
    DECLARE @q06_in varchar(32) = (SELECT h.MaHangHoa FROM dbo.HANG_HOA h WHERE h.MaDanhMuc = 'TC_DM_IN' AND h.GiaBan > (SELECT AVG(x.GiaBan) FROM dbo.HANG_HOA x WHERE x.MaDanhMuc = h.MaDanhMuc));
    IF @q06_eq = 0 AND @q06_in = 'TC_IN2'
    BEGIN SET @pass += 1; PRINT N'PASS TC03 Q06: Đồng giá trả 0; hàng ngừng bán (50000) kéo TB=30000 và tự xuất hiện trong kết quả.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC03 Q06: eq=', @q06_eq, ', in=', COALESCE(@q06_in, 'NULL')); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC03 Q06 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC04: Q07 - Va chạm ký tự phân tách '/' trong DuongDan & chu trình mồ côi
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.DANH_MUC(MaDanhMuc, TenDanhMuc, MaDanhMucCha)
    VALUES ('TCA', N'Gốc A', NULL),
           ('TCB', N'Con B', 'TCA'),
           ('TCA/TCB', N'Cháu chứa dấu gạch chéo', 'TCB');
    INSERT dbo.DANH_MUC(MaDanhMuc, TenDanhMuc, MaDanhMucCha) VALUES ('CYC1', N'Chu trình 1', NULL), ('CYC2', N'Chu trình 2', 'CYC1');
    UPDATE dbo.DANH_MUC SET MaDanhMucCha = 'CYC2' WHERE MaDanhMuc = 'CYC1';

    DECLARE @q07_delim int, @q07_cyc int;
    ;WITH Tree AS (
        SELECT MaDanhMuc, MaDanhMucCha, 0 AS Cap, CAST('/' + MaDanhMuc + '/' AS varchar(max)) AS DuongDan
        FROM dbo.DANH_MUC WHERE MaDanhMucCha IS NULL
        UNION ALL
        SELECT d.MaDanhMuc, d.MaDanhMucCha, t.Cap + 1, CAST(t.DuongDan + d.MaDanhMuc + '/' AS varchar(max))
        FROM dbo.DANH_MUC d JOIN Tree t ON d.MaDanhMucCha = t.MaDanhMuc
        WHERE CHARINDEX('/' + d.MaDanhMuc + '/', t.DuongDan) = 0
    )
    SELECT @q07_delim = SUM(CASE WHEN MaDanhMuc = 'TCA/TCB' THEN 1 ELSE 0 END),
           @q07_cyc   = SUM(CASE WHEN MaDanhMuc IN ('CYC1','CYC2') THEN 1 ELSE 0 END)
    FROM Tree OPTION (MAXRECURSION 100);

    IF COALESCE(@q07_delim, 0) = 0 AND COALESCE(@q07_cyc, 0) = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC04 Q07 (phát hiện hạn chế thật): mã ''TCA/TCB'' bị lọc nhầm bởi CHARINDEX và chu trình mồ côi CYC1<->CYC2 bị bỏ sót.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC04 Q07: delim=', @q07_delim, ', cyc=', @q07_cyc); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC04 Q07 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC05: Q08 - DENSE_RANK xử lý đồng hạng không nhảy bậc
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai)
    VALUES ('TC_R1', N'Hạng 1a', @cat, N'Cái', 1000, 'KHONG_HSD', 1),
           ('TC_R2', N'Hạng 1b', @cat, N'Cái', 1000, 'KHONG_HSD', 1),
           ('TC_R3', N'Hạng 2',  @cat, N'Cái', 1000, 'KHONG_HSD', 1);
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_HD_R', @branch, @seller, '2026-06-02T10:00:00+07:00', '2026-06-02T10:01:00+07:00', 'HOAN_TAT');
    INSERT dbo.CHI_TIET_HOA_DON(MaHoaDon, MaHangHoa, SoLuongBan, DonGiaBan)
    VALUES ('TC_HD_R', 'TC_R1', 5, 1000), ('TC_HD_R', 'TC_R2', 5, 1000), ('TC_HD_R', 'TC_R3', 2, 1000);

    DECLARE @dr_r3 bigint, @rk_r3 bigint;
    SELECT @dr_r3 = MAX(CASE WHEN MaHangHoa = 'TC_R3' THEN DR END),
           @rk_r3 = MAX(CASE WHEN MaHangHoa = 'TC_R3' THEN RK END)
    FROM (
        SELECT d.MaHangHoa,
               DENSE_RANK() OVER (ORDER BY SUM(CONVERT(bigint, d.SoLuongBan)) DESC) AS DR,
               RANK()       OVER (ORDER BY SUM(CONVERT(bigint, d.SoLuongBan)) DESC) AS RK
        FROM dbo.CHI_TIET_HOA_DON d JOIN dbo.HOA_DON h ON h.MaHoaDon = d.MaHoaDon
        WHERE h.TrangThai = 'HOAN_TAT' AND d.MaHangHoa IN ('TC_R1','TC_R2','TC_R3')
        GROUP BY d.MaHangHoa
    ) x;
    IF @dr_r3 = 2 AND @rk_r3 = 3
    BEGIN SET @pass += 1; PRINT N'PASS TC05 Q08: Đồng hạng (5,5,2) cho DENSE_RANK=2 khác RANK=3.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC05 Q08: DR=', @dr_r3, ', RK=', @rk_r3); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC05 Q08 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC06: Q09 - NOT EXISTS an toàn với NULL MaKhachHang (so với bẫy NOT IN)
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.KHACH_HANG(MaKhachHang, HoTen, SoDienThoai) VALUES ('TC_KH_0', N'Khách chưa mua', '0909999001');
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, MaKhachHang, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_HD_NULL', @branch, @seller, NULL, '2026-06-03T10:00:00+07:00', '2026-06-03T10:01:00+07:00', 'HOAN_TAT');

    DECLARE @q09_ne int = (SELECT COUNT(*) FROM dbo.KHACH_HANG k WHERE k.MaKhachHang = 'TC_KH_0' AND NOT EXISTS (SELECT 1 FROM dbo.HOA_DON h WHERE h.MaKhachHang = k.MaKhachHang AND h.TrangThai = 'HOAN_TAT'));
    DECLARE @q09_ni int = (SELECT COUNT(*) FROM dbo.KHACH_HANG k WHERE k.MaKhachHang = 'TC_KH_0' AND k.MaKhachHang NOT IN (SELECT h.MaKhachHang FROM dbo.HOA_DON h WHERE h.TrangThai = 'HOAN_TAT'));
    IF @q09_ne = 1 AND @q09_ni = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC06 Q09: NOT EXISTS trả đúng 1 khi có khách lẻ NULL; NOT IN bị bẫy NULL trả 0.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC06 Q09: not_exists=', @q09_ne, ', not_in=', @q09_ni); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC06 Q09 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC07: Q10 - Chống chân lý rỗng (vacuous truth) khi 0 kho hoạt động
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    UPDATE dbo.KHO_HANG SET TrangThai = 0;
    DECLARE @q10_guard int = (
        SELECT COUNT(*) FROM dbo.HANG_HOA h
        WHERE EXISTS (SELECT 1 FROM dbo.KHO_HANG WHERE TrangThai = 1)
          AND NOT EXISTS (SELECT 1 FROM dbo.KHO_HANG k WHERE k.TrangThai = 1 AND NOT EXISTS (SELECT 1 FROM dbo.TON_KHO t WHERE t.MaKho = k.MaKho AND t.MaHangHoa = h.MaHangHoa AND t.SoLuongTon > 0))
    );
    DECLARE @q10_noguard int = (
        SELECT COUNT(*) FROM dbo.HANG_HOA h
        WHERE NOT EXISTS (SELECT 1 FROM dbo.KHO_HANG k WHERE k.TrangThai = 1 AND NOT EXISTS (SELECT 1 FROM dbo.TON_KHO t WHERE t.MaKho = k.MaKho AND t.MaHangHoa = h.MaHangHoa AND t.SoLuongTon > 0))
    );
    IF @q10_guard = 0 AND @q10_noguard > 0
    BEGIN SET @pass += 1; PRINT CONCAT(N'PASS TC07 Q10: Có chốt EXISTS trả 0; bỏ chốt bị chân lý rỗng trả nhầm ', @q10_noguard, N' mặt hàng.'); END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC07 Q10: guard=', @q10_guard, ', noguard=', @q10_noguard); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC07 Q10 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC08: Q15 & fn_TongTienHoaDon - Hóa đơn rỗng, mã không tồn tại & khớp tiền
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, TrangThai) VALUES ('TC_HD_EMPTY', @branch, @seller, 'NHAP');
    DECLARE @f_empty decimal(38,0) = dbo.fn_TongTienHoaDon('TC_HD_EMPTY');
    DECLARE @f_miss  decimal(38,0) = dbo.fn_TongTienHoaDon('KHONG_TON_TAI');
    IF @f_empty = 0 AND @f_miss = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC08 Q15/fn_TongTienHoaDon: Hóa đơn rỗng và mã không tồn tại đều trả 0 (không NULL).'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC08 Q15: empty=', @f_empty, ', miss=', @f_miss); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC08 Q15 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC09: Q16 & fn_GiaTaiThoiDiem - Tra giá lịch sử UTC qua Temporal Table
-- ----------------------------------------------------------------------------
BEGIN TRY
    DECLARE @oldPrice decimal(18,0) = (SELECT GiaBan FROM dbo.HANG_HOA WHERE MaHangHoa = @hh);
    DECLARE @tBefore datetime2 = SYSUTCDATETIME();
    WAITFOR DELAY '00:00:00.050';
    BEGIN TRAN;
    UPDATE dbo.HANG_HOA SET GiaBan = @oldPrice + 1000 WHERE MaHangHoa = @hh;
    DECLARE @histPrice decimal(18,0) = (SELECT GiaBan FROM dbo.fn_GiaTaiThoiDiem(@hh, @tBefore));
    DECLARE @verCount int = (SELECT COUNT(*) FROM dbo.HANG_HOA FOR SYSTEM_TIME ALL WHERE MaHangHoa = @hh);
    DECLARE @curPrice decimal(18,0) = (SELECT GiaBan FROM dbo.HANG_HOA WHERE MaHangHoa = @hh);
    ROLLBACK TRAN;
    IF @histPrice = @oldPrice AND @curPrice = @oldPrice + 1000 AND @verCount >= 2
    BEGIN SET @pass += 1; PRINT CONCAT(N'PASS TC09 Q16/fn_GiaTaiThoiDiem: Giá tại mốc UTC=', @oldPrice, N', giá mới=', @curPrice, N', số phiên bản=', @verCount, N'.'); END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC09 Q16: hist=', @histPrice, ', cur=', @curPrice, ', vers=', @verCount); END
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC09 Q16 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC10: vw_DoanhThuNgay - Đổi ngày theo múi giờ +07:00 (18:30Z -> hôm sau)
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_HD_TZ', @branch, @seller, '2026-06-15T18:00:00+00:00', '2026-06-15T18:30:00+00:00', 'HOAN_TAT');
    INSERT dbo.THANH_TOAN(MaHoaDon, PhuongThucThanhToan, SoTienThanhToan)
    VALUES ('TC_HD_TZ', 'TIEN_MAT', 20000);
    DECLARE @tz_ok int = (SELECT COUNT(*) FROM dbo.vw_DoanhThuNgay WHERE MaChiNhanh = @branch AND Ngay = '2026-06-16' AND DoanhThu >= 20000);
    DECLARE @tz_utc int = (SELECT COUNT(*) FROM dbo.vw_DoanhThuNgay WHERE MaChiNhanh = @branch AND Ngay = '2026-06-15');
    IF @tz_ok = 1 AND @tz_utc = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC10 vw_DoanhThuNgay: 2026-06-15 18:30 UTC được quy đúng sang ngày VN 2026-06-16.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC10 vw_DoanhThuNgay: ok=', @tz_ok, ', utc=', @tz_utc); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC10 vw_DoanhThuNgay EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC11: Q18 - Đối soát tồn kho: cân bằng vs lệch giả lập vs tồn 0 không biến động
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai)
    VALUES ('TC_S_ZERO', N'Tồn 0', @cat, N'Cái', 1000, 'KHONG_HSD', 1),
           ('TC_S_DRFT', N'Lệch tồn', @cat, N'Cái', 1000, 'KHONG_HSD', 1);
    INSERT dbo.TON_KHO(MaKho, MaHangHoa, SoLuongTon) VALUES (@kho, 'TC_S_ZERO', 0), (@kho, 'TC_S_DRFT', 5);

    DECLARE @q18_zero int, @q18_drift int;
    SELECT @q18_zero  = SUM(CASE WHEN MaHangHoa = 'TC_S_ZERO' THEN 1 ELSE 0 END),
           @q18_drift = SUM(CASE WHEN MaHangHoa = 'TC_S_DRFT' THEN 1 ELSE 0 END)
    FROM (
        SELECT t.MaKho, t.MaHangHoa, t.SoLuongTon, COALESCE(SUM(CONVERT(bigint, b.SoLuongBienDong)), 0) AS SoLuongSoCai
        FROM dbo.TON_KHO t
        LEFT JOIN dbo.BIEN_DONG_KHO b ON b.MaKho = t.MaKho AND b.MaHangHoa = t.MaHangHoa
        WHERE t.MaHangHoa IN ('TC_S_ZERO','TC_S_DRFT')
        GROUP BY t.MaKho, t.MaHangHoa, t.SoLuongTon
        HAVING t.SoLuongTon <> COALESCE(SUM(CONVERT(bigint, b.SoLuongBienDong)), 0)
    ) x;
    IF COALESCE(@q18_zero, 0) = 0 AND @q18_drift = 1
    BEGIN SET @pass += 1; PRINT N'PASS TC11 Q18: Tồn 0 không báo giả; tồn 5 thiếu biến động bị phát hiện (1 dòng lệch).'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC11 Q18: zero=', @q18_zero, ', drift=', @q18_drift); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC11 Q18 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC12: Q19 - Phát hiện lệch số dư & điểm mù khi INSERT trực tiếp HOAN_TAT
--       (trigger trg_HoaDon_TichDiem chỉ khai báo AFTER UPDATE)
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.KHACH_HANG(MaKhachHang, HoTen, SoDienThoai, SoDiemHienCo)
    VALUES ('TC_KH_DRFT', N'Lệch điểm', '0909999011', 5),
           ('TC_KH_MISS', N'Sót tích điểm', '0909999012', 0);
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, MaKhachHang, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_HD_MISS', @branch, @seller, 'TC_KH_MISS', '2026-06-16T10:00:00+07:00', '2026-06-16T10:01:00+07:00', 'HOAN_TAT');
    INSERT dbo.THANH_TOAN(MaHoaDon, PhuongThucThanhToan, SoTienThanhToan)
    VALUES ('TC_HD_MISS', 'TIEN_MAT', 25000);

    DECLARE @q19_drft int, @q19_miss int;
    SELECT @q19_drft = SUM(CASE WHEN MaKhachHang = 'TC_KH_DRFT' THEN 1 ELSE 0 END),
           @q19_miss = SUM(CASE WHEN MaKhachHang = 'TC_KH_MISS' THEN 1 ELSE 0 END)
    FROM (
        SELECT k.MaKhachHang
        FROM dbo.KHACH_HANG k LEFT JOIN dbo.LICH_SU_DIEM l ON l.MaKhachHang = k.MaKhachHang
        WHERE k.MaKhachHang IN ('TC_KH_DRFT','TC_KH_MISS')
        GROUP BY k.MaKhachHang, k.SoDiemHienCo
        HAVING k.SoDiemHienCo <> COALESCE(SUM(CONVERT(bigint, l.SoDiemThayDoi)), 0)
    ) x;
    -- Truy vấn đối soát đề xuất bắt được hóa đơn 25.000đ thiếu dòng LICH_SU_DIEM
    DECLARE @proposed_miss int = (
        SELECT COUNT(*)
        FROM dbo.HOA_DON h
        JOIN dbo.THANH_TOAN t ON t.MaHoaDon = h.MaHoaDon
        LEFT JOIN dbo.LICH_SU_DIEM l ON l.MaHoaDon = h.MaHoaDon
        WHERE h.MaHoaDon = 'TC_HD_MISS'
          AND h.TrangThai = 'HOAN_TAT'
          AND h.MaKhachHang IS NOT NULL
          AND t.SoTienThanhToan >= 10000
          AND (l.MaLichSuDiem IS NULL OR l.SoDiemThayDoi <> CONVERT(int, FLOOR(t.SoTienThanhToan / 10000.0)))
    );
    IF @q19_drft = 1 AND COALESCE(@q19_miss, 0) = 0 AND @proposed_miss = 1
    BEGIN SET @pass += 1; PRINT N'PASS TC12 Q19 (điểm mù thật): Q19 bắt được DRFT=1 nhưng bỏ sót hóa đơn 25k INSERT thẳng HOAN_TAT (0=0); truy vấn đề xuất bắt được 1.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC12 Q19: drft=', @q19_drft, ', miss=', @q19_miss, ', proposed=', @proposed_miss); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC12 Q19 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC13: Q20 - Hóa đơn hoàn tất 0 đồng tạo nhóm PhuongThucThanhToan IS NULL
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, ThoiGianLap, ThoiGianHoanTat, TrangThai)
    VALUES ('TC_HD_0', @branch, @seller, '2026-06-17T10:00:00+07:00', '2026-06-17T10:01:00+07:00', 'HOAN_TAT');
    INSERT dbo.THANH_TOAN(MaHoaDon, PhuongThucThanhToan, SoTienThanhToan)
    VALUES ('TC_HD_0', NULL, 0);
    DECLARE @q20_null int = (
        SELECT COUNT(*) FROM (
            SELECT t.PhuongThucThanhToan
            FROM dbo.THANH_TOAN t JOIN dbo.HOA_DON h ON h.MaHoaDon = t.MaHoaDon
            WHERE h.TrangThai = 'HOAN_TAT' AND h.MaHoaDon = 'TC_HD_0'
            GROUP BY t.PhuongThucThanhToan
            HAVING t.PhuongThucThanhToan IS NULL AND SUM(t.SoTienThanhToan) = 0 AND COUNT_BIG(*) = 1
        ) x
    );
    IF @q20_null = 1
    BEGIN SET @pass += 1; PRINT N'PASS TC13 Q20: Hóa đơn 0 đồng được gom vào nhóm PhuongThucThanhToan IS NULL.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC13 Q20: null_group=', @q20_null); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC13 Q20 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC14: 3 View & phân quyền db_readonly / db_app (migration 008 & 010)
-- ----------------------------------------------------------------------------
BEGIN TRY
    BEGIN TRAN;
    INSERT dbo.HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai)
    VALUES ('TC_HH_OFF', N'Ngừng KD', @cat, N'Cái', 10000, 'KHONG_HSD', 0);
    INSERT dbo.TON_KHO(MaKho, MaHangHoa, SoLuongTon) VALUES (@kho, 'TC_HH_OFF', 3);

    DECLARE @inPublic int = (SELECT COUNT(*) FROM dbo.vw_DanhMucCongKhai WHERE MaHangHoa = 'TC_HH_OFF');
    DECLARE @inTonKho int = (SELECT COUNT(*) FROM dbo.vw_TonKho WHERE MaHangHoa = 'TC_HH_OFF');

    CREATE USER tc_manh_ro WITHOUT LOGIN;
    ALTER ROLE db_readonly ADD MEMBER tc_manh_ro;
    EXECUTE AS USER = 'tc_manh_ro';
    DECLARE @ro_pub int = HAS_PERMS_BY_NAME('dbo.vw_DanhMucCongKhai', 'OBJECT', 'SELECT');
    DECLARE @ro_ton int = HAS_PERMS_BY_NAME('dbo.vw_TonKho', 'OBJECT', 'SELECT');
    DECLARE @ro_rev int = HAS_PERMS_BY_NAME('dbo.vw_DoanhThuNgay', 'OBJECT', 'SELECT');
    DECLARE @ro_hh  int = HAS_PERMS_BY_NAME('dbo.HANG_HOA', 'OBJECT', 'SELECT');
    REVERT;

    CREATE USER tc_manh_app WITHOUT LOGIN;
    ALTER ROLE db_app ADD MEMBER tc_manh_app;
    EXECUTE AS USER = 'tc_manh_app';
    DECLARE @app_fn1 int = HAS_PERMS_BY_NAME('dbo.fn_TongTienHoaDon', 'OBJECT', 'EXECUTE');
    DECLARE @app_fn2 int = HAS_PERMS_BY_NAME('dbo.fn_GiaTaiThoiDiem', 'OBJECT', 'SELECT');
    DECLARE @app_hd  int = HAS_PERMS_BY_NAME('dbo.HOA_DON', 'OBJECT', 'SELECT');
    REVERT;

    IF @inPublic = 0 AND @inTonKho = 1
       AND @ro_pub = 1 AND @ro_ton = 0 AND @ro_rev = 0 AND @ro_hh = 0
       AND @app_fn1 = 1 AND @app_fn2 = 1 AND @app_hd = 0
    BEGIN SET @pass += 1; PRINT N'PASS TC14 Views & Perms: vw_DanhMucCongKhai lọc hàng ngừng KD; db_readonly chỉ đọc view công khai; db_app không đọc trực tiếp HOA_DON.'; END
    ELSE
    BEGIN SET @fail += 1; PRINT CONCAT('FAIL TC14: pub=', @inPublic, ', tk=', @inTonKho, ', ro=', @ro_pub, @ro_ton, @ro_rev, @ro_hh, ', app=', @app_fn1, @app_fn2, @app_hd); END
    ROLLBACK TRAN;
END TRY
BEGIN CATCH
    IF USER_NAME() IN ('tc_manh_ro', 'tc_manh_app') REVERT;
    IF XACT_STATE() <> 0 ROLLBACK TRAN;
    SET @fail += 1; PRINT 'FAIL TC14 EXCEPTION: ' + ERROR_MESSAGE();
END CATCH;

-- ----------------------------------------------------------------------------
-- TC15: Kiểm chứng đủ 5 Index của migration 009
-- ----------------------------------------------------------------------------
DECLARE @idxCount int = (
    SELECT COUNT(*)
    FROM sys.indexes
    WHERE name IN ('IX_HD_CN_TIME', 'IX_CTHD_HH', 'IX_BDK_KHO_HH_TIME', 'IX_PCK_DICH_STATUS', 'IX_PN_KHO_TIME')
);
IF @idxCount = 5
BEGIN SET @pass += 1; PRINT N'PASS TC15 Indexes: Đủ 5/5 nonclustered index của migration 009.'; END
ELSE
BEGIN SET @fail += 1; PRINT CONCAT(N'FAIL TC15 Indexes: tìm thấy ', @idxCount, N'/5.'); END

PRINT CONCAT(N'=== TỔNG KẾT: PASS=', @pass, N' | FAIL=', @fail, N' ===');
IF @fail > 0 THROW 54099, N'Có ca kiểm tra trường hợp biên thất bại.', 1;
