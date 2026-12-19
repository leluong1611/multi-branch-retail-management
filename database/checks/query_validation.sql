-- 20C-01B | Dùng psql ở thư mục gốc repo, trên database thử riêng đã nạp seed cơ bản.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL statement_timeout = '20s';

DO $$
BEGIN
    IF current_database() = 'multi_branch_retail' THEN
        RAISE EXCEPTION 'query_validation.sql requires a dedicated test database';
    END IF;
END $$;

-- Nạp nguyên văn các truy vấn từ máy chạy psql và lưu kết quả vào bảng tạm.
CREATE TEMP TABLE query_source (
    line_number bigint GENERATED ALWAYS AS IDENTITY,
    line text NOT NULL
);
\copy query_source (line) FROM 'database/queries/01-master-data.sql'
\copy query_source (line) FROM 'database/queries/02-inventory.sql'
\copy query_source (line) FROM 'database/queries/03-sales-and-members.sql'
\copy query_source (line) FROM 'database/queries/04-advanced-analysis.sql'

CREATE TEMP TABLE query_commands AS
WITH marked AS (
    SELECT line_number, line,
           max(substring(line FROM '^-- (Q[0-9]{2}) ')) OVER (ORDER BY line_number) AS code
    FROM query_source
)
SELECT code, format('CREATE TEMP TABLE %I AS %s',
                    lower(code), string_agg(line, chr(10) ORDER BY line_number)) AS command
FROM marked
WHERE code IS NOT NULL AND line !~ '^--'
GROUP BY code;

CREATE TEMP TABLE query_checks (
    test_case text PRIMARY KEY,
    passed boolean CONSTRAINT expected_result CHECK (passed IS TRUE)
);

SAVEPOINT baseline;
SELECT command FROM query_commands ORDER BY code \gexec

INSERT INTO query_checks VALUES
    ('Q01-Q20 codes', (SELECT array_agg(code ORDER BY code) FROM query_commands) =
        ARRAY(SELECT 'Q' || lpad(i::text, 2, '0') FROM generate_series(1,20) AS i)),
    ('Q01 category tree', (SELECT count(*) = 10 AND count(*) FILTER (WHERE "Cap" = 0) = 3
                            AND sum("SoMatHangTrucTiep") = 100 FROM q01)),
    ('Q02 category threshold', (SELECT count(*) = 7 AND min("SoMatHang") >= 10 FROM q02)),
    ('Q03 accounts', (SELECT count(*) = 17 AND sum("SoTaiKhoanHoatDong") = 30 FROM q03)),
    ('Q04 configured seed', (SELECT count(*) = 0 FROM q04)),
    ('Q05 lots', (SELECT sum("SoLo") = 300 AND sum("SoLoCoHanSuDung") = 270 FROM q05)),
    ('Q06 thresholds without stock', (SELECT count(*) = 500 AND bool_and("DuoiDinhMuc")
                                      AND sum("TonThucTe") = 0 FROM q06)),
    ('Q07-Q14 empty seed', NOT EXISTS (
        SELECT 1 FROM q07 UNION ALL SELECT 1 FROM q08 UNION ALL SELECT 1 FROM q09
        UNION ALL SELECT 1 FROM q10 UNION ALL SELECT 1 FROM q11 UNION ALL SELECT 1 FROM q12
        UNION ALL SELECT 1 FROM q13 UNION ALL SELECT 1 FROM q14)),
    ('Q15 initial points', (SELECT count(*) = 500 AND sum("SoBienDong") = 0
                            AND bool_and("ChenhLechSoDu" = 0) FROM q15)),
    ('Q16 peer price', (SELECT count(*) = 41 FROM q16)),
    ('Q17-Q20 empty seed', NOT EXISTS (
        SELECT 1 FROM q17 UNION ALL SELECT 1 FROM q18 UNION ALL SELECT 1 FROM q19
        UNION ALL SELECT 1 FROM q20));
TABLE query_checks;
ROLLBACK TO baseline;

SAVEPOINT categories;
INSERT INTO public."DANH_MUC" ("MaDanhMuc", "TenDanhMuc")
VALUES ('TEST-CYCLE-A','Fixture A'),('TEST-CYCLE-B','Fixture B'),('TEST-SOLO','Fixture singleton');
UPDATE public."DANH_MUC"
SET "MaDanhMucCha" = CASE "MaDanhMuc" WHEN 'TEST-CYCLE-A' THEN 'TEST-CYCLE-B' ELSE 'TEST-CYCLE-A' END
WHERE "MaDanhMuc" IN ('TEST-CYCLE-A','TEST-CYCLE-B');
INSERT INTO public."HANG_HOA" ("MaHangHoa","TenHangHoa","MaDanhMuc","DonViTinh","GiaBan","LoaiQuanLyHSD","TrangThai")
VALUES ('TEST-SOLO-HH','Fixture singleton','TEST-SOLO','Goi',1000,'KHONG_HSD','HOAT_DONG');

SELECT command FROM query_commands WHERE code IN ('Q01','Q04','Q16') ORDER BY code \gexec

-- Đối chứng riêng đi theo cha từ thành viên của chu trình và đánh dấu lần lặp đầu tiên.
WITH RECURSIVE parent_walk AS (
    SELECT "MaDanhMuc", "MaDanhMucCha", ARRAY["MaDanhMuc"::text] AS path, false AS is_cycle
    FROM public."DANH_MUC" WHERE "MaDanhMuc" = 'TEST-CYCLE-A'
    UNION ALL
    SELECT dm."MaDanhMuc", dm."MaDanhMucCha", array_append(w.path, dm."MaDanhMuc"::text),
           dm."MaDanhMuc" = ANY(w.path)
    FROM parent_walk AS w JOIN public."DANH_MUC" AS dm ON dm."MaDanhMuc" = w."MaDanhMucCha"
    WHERE NOT w.is_cycle
)
INSERT INTO query_checks
SELECT 'Q01 disconnected cycle', count(*) = 3 AND bool_or(is_cycle)
       AND (SELECT count(*) = 11 AND count(*) FILTER (WHERE "MaDanhMuc" LIKE 'TEST-CYCLE-%') = 0 FROM q01)
FROM parent_walk;
INSERT INTO query_checks VALUES
    ('Q04 missing threshold', (SELECT count(*) = 5 AND bool_and("MaHangHoa" = 'TEST-SOLO-HH') FROM q04)),
    ('Q16 singleton without peers', NOT EXISTS (SELECT 1 FROM q16 WHERE "MaHangHoa" = 'TEST-SOLO-HH'));
TABLE query_checks;
ROLLBACK TO categories;

SAVEPOINT inventory;

INSERT INTO public."LO_HANG" ("MaHangHoa", "MaLo", "HanSuDung")
SELECT 'HH001', 'TEST-' || days, (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + days
FROM (VALUES (0), (1), (7), (8)) AS x(days);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap", "MaKho", "MaNhaCungCap", "MaNhanVien", "ThoiGianLap", "ThoiGianXacNhan", "TrangThai")
SELECT id, 'KH01', 'NCC01', 'NV008', CURRENT_TIMESTAMP - age, CURRENT_TIMESTAMP - age, 'HOAN_TAT'
FROM (VALUES ('TEST-EARLY', interval '2 days'), ('TEST-LATE', interval '1 day')) AS x(id, age);
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap", "MaPhieuNhap", "MaHangHoa", "MaLo", "SoLuongNhap", "GiaNhap")
VALUES (9201, 'TEST-EARLY', 'HH001', 'TEST-0', 2, 10),
       (9202, 'TEST-EARLY', 'HH001', 'TEST-1', 3, 10),
       (9203, 'TEST-EARLY', 'HH001', 'TEST-1', 4, 20),
       (9204, 'TEST-EARLY', 'HH001', 'TEST-7', 5, 10),
       (9205, 'TEST-EARLY', 'HH001', 'TEST-8', 6, 10),
       (9206, 'TEST-LATE', 'HH086', 'LO01', 7, 20),
       (9207, 'TEST-EARLY', 'HH086', 'LO02', 8, 20);
INSERT INTO public."TON_KHO" ("MaLanNhan", "MaKho", "MaHangHoa", "MaLo", "ThoiGianNhan", "SoLuongNhan", "SoLuongTon", "MaChiTietNhap")
SELECT ct."MaChiTietNhap", pn."MaKho", ct."MaHangHoa", ct."MaLo", pn."ThoiGianXacNhan",
       ct."SoLuongNhap", ct."SoLuongNhap", ct."MaChiTietNhap"
FROM public."CHI_TIET_PHIEU_NHAP" AS ct JOIN public."PHIEU_NHAP" AS pn USING ("MaPhieuNhap");
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong", "MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong")
SELECT 10000 + "MaLanNhan", "MaLanNhan", 'NHAP_KHO', "SoLuongNhan", "ThoiGianNhan"
FROM public."TON_KHO" WHERE "MaLanNhan" <> 9201;

SELECT command FROM query_commands WHERE code IN ('Q06','Q07','Q08','Q10','Q17') ORDER BY code \gexec

INSERT INTO query_checks VALUES
    ('Q06 expired stock', (SELECT "TonThucTe" = 20 AND "TonCoTheBan" = 18 AND "DuoiDinhMuc"
                          FROM q06 WHERE "MaChiNhanh" = 'CN01' AND "MaHangHoa" = 'HH001')),
    ('Q07 expiry days 0, 1, 7, 8', (SELECT array_agg("SoNgayConLai" ORDER BY "SoNgayConLai") = ARRAY[1,7]
                                     AND array_agg("SoLuongCon" ORDER BY "SoNgayConLai") = ARRAY[7,5]::bigint[] FROM q07)),
    ('Q08 FEFO ties and FIFO', (SELECT array_agg("MaLanNhan" ORDER BY "MaHangHoa", "ThuTuDeXuat") =
                                 ARRAY[9202,9203,9204,9205,9207,9206]::bigint[] FROM q08)),
    ('Q10 missing movement', (SELECT array_agg("MaLanNhan") = ARRAY[9201]::bigint[] FROM q10)),
    ('Q17 weighted cost', (SELECT "SoPhieuNhap" = 1 AND "TongLuongNhap" = 20 AND "DonGiaNhapBinhQuan" = 12
                           FROM q17 WHERE "MaNhaCungCap" = 'NCC01' AND "MaHangHoa" = 'HH001'));
-- Mẫu số bằng 0 không phát sinh với các dòng hợp lệ do CHECK > 0. Kiểm tra trực tiếp ràng buộc.
DO $$
BEGIN
    BEGIN
        INSERT INTO public."CHI_TIET_PHIEU_NHAP"
            ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
        VALUES (9299,'TEST-EARLY','HH001','TEST-1',0,10);
        RAISE EXCEPTION 'zero purchase quantity was accepted';
    EXCEPTION WHEN check_violation THEN
        INSERT INTO query_checks
        VALUES ('Q17 zero quantity rejected', true);
    END;
END $$;
TABLE query_checks;
ROLLBACK TO inventory;

SAVEPOINT sales;

INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
VALUES ('HH001','TEST-SALES-LOT',DATE '2027-03-01'),('HH002','TEST-SALES-LOT',DATE '2027-04-01');
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","ThoiGianXacNhan","TrangThai")
VALUES ('TEST-RECEIPT','KH01','NCC01','NV008','2026-12-30 12:00+07','2026-12-30 12:00+07','HOAN_TAT');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (9500,'TEST-RECEIPT','HH001','TEST-SALES-LOT',6,2000);
INSERT INTO public."TON_KHO" ("MaLanNhan","MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietNhap")
VALUES (9500,'KH01','HH001','TEST-SALES-LOT','2026-12-30 12:00+07',6,0,9500);
-- Nạp ảnh chụp lịch sử cho báo cáo trong giao dịch hoàn tác. Ca bảo vệ ghi mới nằm ở sales_completion_validation.sql.
SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public."HOA_DON"'::regclass AND tgname = 'trg_bao_ve_hoa_don') AS report_sale_guard \gset
\if :report_sale_guard
ALTER TABLE public."HOA_DON" DISABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","ThoiGianHoanTat","SoDiemSuDung","TrangThai")
VALUES ('TEST-SALE-A','CN01','NV018','KH0001','2026-12-31 22:00+07','2026-12-31 22:00+07',0,'HOAN_TAT'),
       ('TEST-SALE-B','CN01','NV018','KH0001','2026-12-31 23:00+07','2026-12-31 23:00+07',1,'HOAN_TAT'),
       ('TEST-SALE-C','CN01','NV018','KH0001','2026-12-31 23:30+07','2026-12-31 23:30+07',1,'HOAN_TAT');
\if :report_sale_guard
ALTER TABLE public."HOA_DON" ENABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (9501,'TEST-SALE-A','HH001',2,10000), (9502,'TEST-SALE-B','HH001',1,4500),
       (9503,'TEST-SALE-B','HH001',2,4500), (9504,'TEST-SALE-C','HH001',1,100);
INSERT INTO public."PHAN_BO_BAN_HANG" VALUES (9501,9500,2),(9502,9500,1),(9503,9500,2),(9504,9500,1);
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong","MaChiTietHoaDon")
VALUES (19500,9500,'NHAP_KHO',6,'2026-12-30 12:00+07',NULL),
       (19501,9500,'XUAT_BAN',-2,'2026-12-31 22:00+07',9501),
       (19502,9500,'XUAT_BAN',-1,'2026-12-31 23:00+07',9502),
       (19503,9500,'XUAT_BAN',-2,'2026-12-31 23:00+07',9503),
       (19504,9500,'XUAT_BAN',-1,'2026-12-31 23:30+07',9504);
-- Ảnh chụp lịch sử dùng cho hồi quy báo cáo, trong giao dịch hoàn tác.
SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public."PHIEU_TRA_HANG"'::regclass AND tgname = 'trg_bao_ve_phieu_tra') AS return_guards \gset
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phieu_tra;
ALTER TABLE public."CHI_TIET_TRA_HANG" DISABLE TRIGGER trg_bao_ve_chi_tiet_tra;
ALTER TABLE public."PHAN_BO_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phan_bo_tra;
\endif
INSERT INTO public."PHIEU_TRA_HANG" ("MaPhieuTra","MaHoaDonGoc","MaNVTiepNhan","MaQuanLyDuyet","ThoiGianTiepNhan","ThoiGianHoanTat","LyDoTraHang","SoTienHoanLai","SoDiemHoanLai","SoDiemThuHoi","TrangThai")
VALUES ('TEST-RETURN','TEST-SALE-B','NV018','NV003','2027-01-03 23:00+07','2027-01-04 10:00+07','Damaged',13400,1,1,'HOAN_TAT'),
       ('TEST-LATE','TEST-SALE-A','NV018',NULL,'2027-01-03 22:00:01+07',NULL,'Out of window',0,0,0,'MOI_LAP');
INSERT INTO public."CHI_TIET_TRA_HANG" ("MaChiTietTra","MaPhieuTra","MaChiTietHoaDonGoc","SoLuongTra","TinhTrangHangHoa")
VALUES (9503,'TEST-RETURN',9502,1,'Damaged'),(9504,'TEST-RETURN',9503,2,'Damaged');
INSERT INTO public."PHAN_BO_TRA_HANG" VALUES (9503,9500,1,0),(9504,9500,2,0);
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phieu_tra;
ALTER TABLE public."CHI_TIET_TRA_HANG" ENABLE TRIGGER trg_bao_ve_chi_tiet_tra;
ALTER TABLE public."PHAN_BO_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phan_bo_tra;
\endif
INSERT INTO public."DOI_SOAT_GIAO_DICH" ("MaDoiSoat","MaYeuCau","KhoaNghiaVu","MaHoaDon","MaPhieuTra","MaChiNhanh","MaNhanVien","LoaiGiaoDich","SoTienGiaoDich","PhuongThucThanhToan","ThoiGianThucHien","TrangThaiTien","TrangThaiNghiepVu","BangChungDoiSoat","ThoiGianKhoiTao","ThoiGianCapNhat","MaDoiSoatGoc")
SELECT id, gen_random_uuid(), 'TEST-MONEY-' || id, bill, refund, 'CN01', 'NV018', kind, amount, 'TIEN_MAT',
       CASE WHEN money = 'DA_THUC_HIEN' THEN stamp END, money, operation,
       CASE WHEN money = 'DA_THUC_HIEN' THEN '{"fixture":true}'::jsonb END,
       stamp, stamp, original
FROM (VALUES
    (9501,'TEST-SALE-A',NULL,'NHAN_TIEN_BAN',20000,TIMESTAMPTZ '2026-12-31 22:00+07','DA_THUC_HIEN','HOAN_TAT',NULL),
    (9502,'TEST-SALE-B',NULL,'NHAN_TIEN_BAN',13400,TIMESTAMPTZ '2026-12-31 23:00+07','DA_THUC_HIEN','HOAN_TAT',NULL),
    (9503,'TEST-SALE-B','TEST-RETURN','HOAN_TIEN_TRA_HANG',13400,TIMESTAMPTZ '2027-01-04 10:00+07','DA_THUC_HIEN','HOAN_TAT',9502),
    (9504,NULL,NULL,'NHAN_TIEN_BAN',5000,TIMESTAMPTZ '2026-12-31 23:00+07','CHUA_XAC_DINH','CHUA_XU_LY',NULL),
    (9505,NULL,NULL,'NHAN_TIEN_BAN',6000,TIMESTAMPTZ '2026-12-31 23:00+07','DA_THUC_HIEN','DANG_XU_LY',NULL),
    (9506,NULL,NULL,'NHAN_TIEN_BAN',7000,TIMESTAMPTZ '2026-12-31 23:00+07','CHUA_THUC_HIEN','CHO_DOI_SOAT',NULL),
    (9507,NULL,NULL,'NHAN_TIEN_BAN',8000,TIMESTAMPTZ '2026-12-31 23:00+07','THAT_BAI','DA_GIAI_QUYET',NULL)
) AS v(id,bill,refund,kind,amount,stamp,money,operation,original);
INSERT INTO public."THANH_TOAN" ("MaThanhToan","MaHoaDon","PhuongThucThanhToan","SoTienThanhToan","ThoiGianThanhToan","KetQuaThanhToan","MaDoiSoat")
VALUES (19500,'TEST-SALE-A','TIEN_MAT',20000,'2026-12-31 22:00+07','THANH_CONG',9501),
       (19501,'TEST-SALE-B','TIEN_MAT',13400,'2026-12-31 22:50+07','THAT_BAI',NULL),
       (19502,'TEST-SALE-B','TIEN_MAT',13400,'2026-12-31 23:00+07','THANH_CONG',9502),
       (19503,'TEST-SALE-C',NULL,0,'2026-12-31 23:30+07','THANH_CONG',NULL);
INSERT INTO public."LICH_SU_DIEM" ("MaLichSuDiem","MaKhachHang","MaHoaDon","MaPhieuTra","LoaiBienDong","SoDiemThayDoi","ThoiGianBienDong")
VALUES (19500,'KH0001','TEST-SALE-A',NULL,'TICH_DIEM',2,'2026-12-31 22:00+07'),
       (19501,'KH0001','TEST-SALE-B',NULL,'SU_DUNG_DIEM',-1,'2026-12-31 23:00+07'),
       (19502,'KH0001','TEST-SALE-C',NULL,'SU_DUNG_DIEM',-1,'2026-12-31 23:30+07'),
       (19503,'KH0001',NULL,'TEST-RETURN','HOAN_DIEM',1,'2027-01-04 10:00+07'),
       (19504,'KH0001',NULL,'TEST-RETURN','THU_HOI_DIEM',-1,'2027-01-04 10:00+07');

-- Cố ý tạo dữ liệu sai để thử bộ lọc báo cáo. Lược đồ cho phép các liên kết cục bộ này.
\if :report_sale_guard
ALTER TABLE public."HOA_DON" DISABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","ThoiGianLap","ThoiGianHoanTat","TrangThai")
VALUES ('TEST-NO-PAYMENT','CN01','NV018','2026-12-31 21:00+07','2026-12-31 21:00+07','HOAN_TAT');
\if :report_sale_guard
ALTER TABLE public."HOA_DON" ENABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (9509,'TEST-NO-PAYMENT','HH001',99,4500);
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phieu_tra;
\endif
INSERT INTO public."PHIEU_TRA_HANG" ("MaPhieuTra","MaHoaDonGoc","MaNVTiepNhan","ThoiGianTiepNhan",
                                     "ThoiGianHoanTat","LyDoTraHang","SoTienHoanLai","TrangThai")
VALUES ('TEST-NO-PAYMENT-RETURN','TEST-NO-PAYMENT','NV018','2027-01-01 09:00+07',
        '2027-01-01 09:00+07','Invalid fixture',999,'HOAN_TAT');
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phieu_tra;
ALTER TABLE public."CHI_TIET_TRA_HANG" DISABLE TRIGGER trg_bao_ve_chi_tiet_tra;
\endif
INSERT INTO public."CHI_TIET_TRA_HANG" ("MaChiTietTra","MaPhieuTra","MaChiTietHoaDonGoc","SoLuongTra","TinhTrangHangHoa")
VALUES (9509,'TEST-RETURN',9501,2,'Wrong invoice fixture');
\if :return_guards
ALTER TABLE public."CHI_TIET_TRA_HANG" ENABLE TRIGGER trg_bao_ve_chi_tiet_tra;
\endif

SELECT command FROM query_commands WHERE code IN ('Q11','Q12','Q13','Q14','Q18','Q19') ORDER BY code \gexec

INSERT INTO query_checks VALUES
    ('Q11 discounted and zero payment, cross-month refund', (
        SELECT array_agg("DoanhThuThuan" ORDER BY "Thang") = ARRAY[33400,-13400]::numeric[]
               AND sum("SoHoaDon") = 3 AND sum("SoPhieuTra") = 1 FROM q11)),
    ('Q12 full return across multiple lines', (
        SELECT count(*) = 1 AND bool_and("LuongBan" = 6 AND "LuongTra" = 3 AND "LuongBanThuan" = 3) FROM q12)),
    ('Q13 exact 72 hours and late request', (
        SELECT count(*) = 3
               AND count(*) FILTER (WHERE "MaPhieuTra" = 'TEST-RETURN' AND "TiepNhanTrongHan" AND "DaHoanTien" = 13400) = 1
               AND count(*) FILTER (WHERE "MaPhieuTra" = 'TEST-LATE' AND NOT "TiepNhanTrongHan" AND "DaHoanTien" IS NULL) = 1
               AND count(*) FILTER (WHERE "MaPhieuTra" = 'TEST-NO-PAYMENT-RETURN' AND "TiepNhanTrongHan" IS NULL) = 1
        FROM q13)),
    ('Q14 missing award after point discount', (
        SELECT count(*) = 1 AND bool_and("MaHoaDon" = 'TEST-SALE-B' AND "DiemPhaiTich" = 1) FROM q14)),
    ('Q18 composite lot key', (
        SELECT count(*) = 4 AND sum("SoLuongPhanBo") = 6
               AND bool_and("MaLanNhan" = 9500 AND "HanSuDung" = DATE '2027-03-01') FROM q18)),
    ('Q19 money and operation statuses', (
        SELECT array_agg("MaDoiSoat" ORDER BY "MaDoiSoat") = ARRAY[9504,9505,9506]::bigint[] FROM q19));

INSERT INTO public."LICH_SU_DIEM" ("MaLichSuDiem","MaKhachHang","MaHoaDon","LoaiBienDong","SoDiemThayDoi","ThoiGianBienDong")
VALUES (19505,'KH0001','TEST-SALE-B','TICH_DIEM',1,'2026-12-31 23:00+07');
UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = 1 WHERE "MaKhachHang" = 'KH0001';

DROP TABLE q14;
SELECT command FROM query_commands WHERE code IN ('Q14','Q15') ORDER BY code \gexec
INSERT INTO query_checks VALUES
    ('Q14 correct award and zero payment', NOT EXISTS (SELECT 1 FROM q14)),
    ('Q15 earned, used, refunded, reversed', (SELECT "DiemTich" = 3 AND "DiemDung" = 2
        AND "DiemHoan" = 1 AND "DiemThuHoi" = 1 AND "ChenhLechSoDu" = 0 FROM q15 WHERE "MaKhachHang" = 'KH0001'));
TABLE query_checks;
ROLLBACK TO sales;

SAVEPOINT transfer;

INSERT INTO public."HANG_HOA" ("MaHangHoa","TenHangHoa","MaDanhMuc","DonViTinh","GiaBan","LoaiQuanLyHSD","TrangThai")
VALUES ('TEST-HH','Fixture product','DM02','Goi',1000,'KHONG_HSD','HOAT_DONG');
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","ThoiGianXacNhan","TrangThai")
VALUES ('TEST-RECEIPT','KH01','NCC01','NV008','2026-12-01 12:00+07','2026-12-01 12:00+07','HOAN_TAT');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (9600,'TEST-RECEIPT','HH001','LO02',5,2000);
INSERT INTO public."TON_KHO" ("MaLanNhan","MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietNhap")
VALUES (9600,'KH01','HH001','LO02','2026-12-01 12:00+07',5,0,9600);
INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","MaNVXuat","ThoiGianLap","ThoiGianXuat","TrangThai")
VALUES ('TEST-TRANSFER','KH01','KH02','NV008','NV008','2026-12-03 08:00+07','2026-12-03 09:00+07','CHO_XU_LY_CHENH_LECH'),
       ('TEST-DRAFT','KH01','KH03','NV008',NULL,'2026-12-03 08:00+07',NULL,'MOI_LAP');
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau","SoLuongThucGui")
VALUES (9600,'TEST-TRANSFER','HH001','LO02',3,3),(9601,'TEST-DRAFT','HH001','LO02',1,NULL);
INSERT INTO public."PHAN_BO_CHUYEN_KHO" VALUES (9600,9600,3);
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong","MaChiTietChuyen")
VALUES (19600,9600,'NHAP_KHO',5,'2026-12-01 12:00+07',NULL),
       (19610,9600,'XUAT_CHUYEN',-3,'2026-12-03 09:00+07',9600);
INSERT INTO public."KIEM_DEM_CHUYEN_KHO" ("MaLanKiemDem","MaChiTietChuyen","MaNhanVien","SoLuongKiemDem","ThoiGianKiemDem")
VALUES (9600,9600,'NV010',4,'2026-12-03 10:00+07'),(9601,9600,'NV010',2,'2026-12-03 11:00+07');
INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","MaNVXuat","MaNVNhan","ThoiGianLap","ThoiGianXuat","ThoiGianNhan","TrangThai")
VALUES ('TEST-DONE','KH01','KH03','NV008','NV008','NV012','2026-12-04 08:00+07',
        '2026-12-04 09:00+07','2026-12-04 12:00+07','HOAN_TAT');
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau","SoLuongThucGui","SoLuongThucNhan")
VALUES (9602,'TEST-DONE','HH001','LO02',2,2,1);
INSERT INTO public."KIEM_DEM_CHUYEN_KHO" ("MaLanKiemDem","MaChiTietChuyen","MaNhanVien","SoLuongKiemDem","ThoiGianKiemDem")
VALUES (9602,9602,'NV012',1,'2026-12-04 10:00+07'),(9603,9602,'NV012',2,'2026-12-04 11:00+07');
UPDATE public."CHI_TIET_CHUYEN_KHO" SET "MaLanKiemDemChot" = 9602 WHERE "MaChiTietChuyen" = 9602;
INSERT INTO public."CHENH_LECH_CHUYEN_KHO" ("MaChenhLech","MaChiTietChuyen","SoLuongThatThoat","LyDoChenhLech","MaNVXuLy","ThoiGianXuLy","TrangThaiXuLy")
VALUES (19600,9602,1,'Fixture shortage','NV005','2026-12-04 12:00+07','DA_XU_LY');
INSERT INTO public."PHAN_BO_CHUYEN_KHO" VALUES (9602,9600,2);
INSERT INTO public."TON_KHO" ("MaLanNhan","MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietChuyen")
VALUES (9602,'KH03','HH001','LO02','2026-12-04 12:00+07',1,1,9602);
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong","MaChiTietChuyen")
VALUES (19601,9600,'XUAT_CHUYEN',-2,'2026-12-04 09:00+07',9602),
       (19602,9602,'NHAN_CHUYEN',1,'2026-12-04 12:00+07',NULL);

SELECT command FROM query_commands WHERE code IN ('Q06','Q09','Q10','Q20') ORDER BY code \gexec

INSERT INTO query_checks VALUES
    ('Q06 destination stock only after receipt', (
        SELECT count(*) = 2
               AND count(*) FILTER (WHERE "MaChiNhanh" = 'CN02' AND "TonThucTe" = 0 AND "TonCoTheBan" = 0) = 1
               AND count(*) FILTER (WHERE "MaChiNhanh" = 'CN03' AND "TonThucTe" = 1) = 1
        FROM q06 WHERE "MaHangHoa" = 'HH001' AND "MaChiNhanh" IN ('CN02','CN03'))),
    ('Q09 excludes received and draft transfers', (
        SELECT count(*) = 1 AND bool_and("MaChiNhanhNhan" = 'CN02' AND "SoLuongDaGui" = 3) FROM q09)),
    ('Q10 sums signed movements without duplication', NOT EXISTS (SELECT 1 FROM q10)),
    ('Q20 latest vs finalized count per line and lot', (
        SELECT count(*) = 2
               AND count(*) FILTER (WHERE "MaChiTietChuyen" = 9600 AND "MaLanKiemDem" = 9601
                                     AND NOT "DaChotLanDem" AND "ChenhLechLucDem" = -1 AND "MaLo" = 'LO02') = 1
               AND count(*) FILTER (WHERE "MaChiTietChuyen" = 9602 AND "MaLanKiemDem" = 9602
                                     AND "DaChotLanDem" AND "SoLuongThatThoat" = 1 AND "MaLo" = 'LO02') = 1
        FROM q20));
TABLE query_checks;
ROLLBACK TO transfer;
ROLLBACK;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."HOA_DON")
       OR EXISTS (SELECT 1 FROM public."TON_KHO")
       OR EXISTS (SELECT 1 FROM public."PHIEU_CHUYEN_KHO")
       OR EXISTS (SELECT 1 FROM public."DANH_MUC" WHERE "MaDanhMuc" LIKE 'TEST-%')
       OR EXISTS (SELECT 1 FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'KH0001' AND "SoDiemHienCo" <> 0)
    THEN
        RAISE EXCEPTION 'unexpected data remains after rollback';
    END IF;
END $$;
\echo query_validation complete: assertions passed and fixtures rolled back
