-- 20C-02 | Chạy bằng psql từ thư mục gốc trên database thử riêng đã migration và nạp seed.
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF current_database() = 'multi_branch_retail' THEN
        RAISE EXCEPTION 'view_function_validation.sql requires a dedicated test database';
    END IF;
END $$;

CREATE TEMP TABLE reporting_checks (
    test_case text PRIMARY KEY,
    passed boolean CONSTRAINT reporting_expected_result CHECK (passed IS TRUE)
);

INSERT INTO reporting_checks VALUES
    ('004 version recorded once', (SELECT count(*) = 1 FROM retail_migration.schema_version
                                    WHERE version = 4 AND name = '004_add_reporting_objects.psql')),
    ('V01 seeded items and parent category', (
        SELECT count(*) = 100 AND count(*) FILTER (
            WHERE "MaHangHoa" = 'HH001' AND "MaDanhMuc" = 'DM02' AND "MaDanhMucCha" = 'DM01'
        ) = 1 FROM public.v_mat_hang_dang_kinh_doanh)),
    ('V02 seeded thresholds and zero stock', (
        SELECT count(*) = 500 AND bool_and("TonThucTe" = 0 AND "TonCoTheBan" = 0 AND "DuoiDinhMuc")
        FROM public.v_tong_hop_ton_kho)),
    ('V03 no events on seed', NOT EXISTS (SELECT 1 FROM public.v_doanh_thu_chi_nhanh)),
    ('F01 valid zero on seed', public.fn_ton_co_the_ban('CN01', 'HH001') = 0),
    ('F02 award thresholds and exact quotient',
        public.fn_tinh_diem_thuong(0) = 0
        AND public.fn_tinh_diem_thuong(9999) = 0
        AND public.fn_tinh_diem_thuong(10000) = 1
        AND public.fn_tinh_diem_thuong(25999) = 2
        AND public.fn_tinh_diem_thuong(9999.9999999999999999) = 0);

INSERT INTO reporting_checks VALUES
    ('Views use invoker permissions and revoke PUBLIC', (
        SELECT count(*) = 3 AND bool_and(c.relkind = 'v'
            AND COALESCE(c.reloptions @> ARRAY['security_invoker=true'], false)
            AND NOT EXISTS (
                SELECT 1 FROM aclexplode(COALESCE(c.relacl, acldefault('r', c.relowner))) AS a
                WHERE a.grantee = 0
            ))
        FROM pg_class AS c WHERE c.oid IN (
            'public.v_mat_hang_dang_kinh_doanh'::regclass, 'public.v_tong_hop_ton_kho'::regclass,
            'public.v_doanh_thu_chi_nhanh'::regclass))),
    ('Functions use invoker, fixed search_path and revoke PUBLIC', (
        SELECT count(*) = 2 AND bool_and(NOT p.prosecdef AND NOT p.proisstrict
            AND COALESCE(p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp'], false)
            AND NOT EXISTS (
                SELECT 1 FROM aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) AS a
                WHERE a.grantee = 0
            ))
        FROM pg_proc AS p WHERE p.oid IN (
            'public.fn_ton_co_the_ban(text,text)'::regprocedure,
            'public.fn_tinh_diem_thuong(numeric)'::regprocedure)));

DO $$
DECLARE
    bad_pair record;
    bad_amount numeric;
BEGIN
    FOR bad_pair IN SELECT * FROM (VALUES (NULL::text, 'HH001'), ('CN01', ' '),
        ('CN01', NULL), (repeat('X', 33), 'HH001'), ('VF-MISSING', 'HH001'), ('CN01', 'VF-MISSING')
    ) AS pairs(branch, item) LOOP
        BEGIN
            PERFORM public.fn_ton_co_the_ban(bad_pair.branch, bad_pair.item);
            RAISE EXCEPTION 'F01 accepted an invalid code';
        EXCEPTION WHEN invalid_parameter_value THEN
            NULL;
        END;
    END LOOP;

    FOREACH bad_amount IN ARRAY ARRAY[-1::numeric, NULL, 'NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]
    LOOP
        BEGIN
            PERFORM public.fn_tinh_diem_thuong(bad_amount);
            RAISE EXCEPTION 'F02 accepted an invalid payment amount';
        EXCEPTION WHEN invalid_parameter_value THEN
            NULL;
        END;
    END LOOP;
END $$;
INSERT INTO reporting_checks VALUES ('F01 rejects invalid or unknown codes', true),
                                   ('F02 rejects negative, null and non-finite amounts', true);

-- Dữ liệu thử dùng một kho nguồn, một chuyến hàng đang đi và một hóa đơn trả toàn bộ.
CREATE TEMP TABLE fixture_clock AS
SELECT date_trunc('month', CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')
           AT TIME ZONE 'Asia/Ho_Chi_Minh' AS month_start,
       (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS today;

UPDATE public."HANG_HOA" SET "TrangThai" = 'NGUNG_KINH_DOANH' WHERE "MaHangHoa" = 'HH002';
INSERT INTO public."HANG_HOA" ("MaHangHoa","TenHangHoa","MaDanhMuc","DonViTinh","GiaBan","LoaiQuanLyHSD","TrangThai")
VALUES ('VF-ROOT','Fixture root item','DM01','Goi',1000,'KHONG_HSD','HOAT_DONG');
INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
SELECT v.item, v.lot, c.today + v.days
FROM fixture_clock AS c CROSS JOIN (
    VALUES ('HH001','VF-LIVE',30), ('HH001','VF-EXPIRED',0), ('HH002','VF-LIVE',30)
) AS v(item,lot,days);

INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","ThoiGianXacNhan","TrangThai")
SELECT 'VF-RECEIPT','KH01','NCC01','NV008',month_start - interval '2 days',
       month_start - interval '2 days','HOAN_TAT'
FROM fixture_clock;

INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (9701,'VF-RECEIPT','HH001','VF-LIVE',15,5000), (9702,'VF-RECEIPT','HH001','VF-EXPIRED',2,5000),
       (9703,'VF-RECEIPT','HH002','VF-LIVE',4,5000);

INSERT INTO public."TON_KHO" ("MaLanNhan","MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietNhap")
SELECT d."MaChiTietNhap", p."MaKho", d."MaHangHoa", d."MaLo", p."ThoiGianXacNhan", d."SoLuongNhap",
       CASE WHEN d."MaChiTietNhap" = 9701 THEN 10 ELSE d."SoLuongNhap" END, d."MaChiTietNhap"
FROM public."CHI_TIET_PHIEU_NHAP" AS d
JOIN public."PHIEU_NHAP" AS p USING ("MaPhieuNhap")
WHERE p."MaPhieuNhap" = 'VF-RECEIPT';

INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","MaNVXuat","ThoiGianLap","ThoiGianXuat","TrangThai")
SELECT 'VF-IN-TRANSIT','KH01','KH02','NV008','NV008',month_start - interval '3 hours',
       month_start - interval '2 hours','DA_XUAT'
FROM fixture_clock;
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau","SoLuongThucGui")
VALUES (9701,'VF-IN-TRANSIT','HH001','VF-LIVE',3,3);
INSERT INTO public."PHAN_BO_CHUYEN_KHO" ("MaChiTietChuyen","MaLanNhan","SoLuongPhanBo") VALUES (9701,9701,3);

-- Nạp ảnh chụp lịch sử theo mốc cố định để thử báo cáo tháng trong giao dịch hoàn tác.
SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public."HOA_DON"'::regclass AND tgname = 'trg_bao_ve_hoa_don') AS report_sale_guard \gset
\if :report_sale_guard
ALTER TABLE public."HOA_DON" DISABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","ThoiGianLap","ThoiGianHoanTat","TrangThai")
SELECT 'VF-SALE','CN01','NV018',month_start - interval '90 minutes',month_start - interval '1 hour','HOAN_TAT'
FROM fixture_clock
UNION ALL
SELECT 'VF-FAILED','CN01','NV018',month_start - interval '2 hours',NULL,'MOI_LAP' FROM fixture_clock;
\if :report_sale_guard
ALTER TABLE public."HOA_DON" ENABLE TRIGGER trg_bao_ve_hoa_don;
\endif
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (9701,'VF-SALE','HH001',1,12500), (9702,'VF-SALE','HH001',1,12500);
INSERT INTO public."PHAN_BO_BAN_HANG" ("MaChiTietHoaDon","MaLanNhan","SoLuongPhanBo")
VALUES (9701,9701,1), (9702,9701,1);

INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong")
SELECT 10000 + "MaLanNhan","MaLanNhan",'NHAP_KHO',"SoLuongNhan","ThoiGianNhan"
FROM public."TON_KHO" WHERE "MaLanNhan" IN (9701,9702,9703);
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong","MaChiTietChuyen")
SELECT 19704,9701,'XUAT_CHUYEN',-3,month_start - interval '2 hours',9701 FROM fixture_clock;
INSERT INTO public."BIEN_DONG_KHO" ("MaBienDong","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong","MaChiTietHoaDon")
SELECT 19704 + v.detail - 9700,9701,'XUAT_BAN',-1,month_start - interval '1 hour',v.detail
FROM fixture_clock CROSS JOIN (VALUES (9701),(9702)) AS v(detail);

-- Ảnh chụp lịch sử theo mốc tháng, chỉ nạp trong giao dịch thử.
SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public."PHIEU_TRA_HANG"'::regclass AND tgname = 'trg_bao_ve_phieu_tra') AS return_guards \gset
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phieu_tra;
ALTER TABLE public."CHI_TIET_TRA_HANG" DISABLE TRIGGER trg_bao_ve_chi_tiet_tra;
ALTER TABLE public."PHAN_BO_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phan_bo_tra;
\endif
INSERT INTO public."PHIEU_TRA_HANG" ("MaPhieuTra","MaHoaDonGoc","MaNVTiepNhan","MaQuanLyDuyet","ThoiGianTiepNhan",
                                     "ThoiGianHoanTat","LyDoTraHang","SoTienHoanLai","TrangThai")
SELECT 'VF-RETURN','VF-SALE','NV018','NV003',month_start + interval '30 minutes',
       month_start + interval '1 hour','Fixture full return',25000,'HOAN_TAT' FROM fixture_clock;
INSERT INTO public."CHI_TIET_TRA_HANG" ("MaChiTietTra","MaPhieuTra","MaChiTietHoaDonGoc","SoLuongTra","TinhTrangHangHoa")
VALUES (9701,'VF-RETURN',9701,1,'Fixture damaged'), (9702,'VF-RETURN',9702,1,'Fixture damaged');
INSERT INTO public."PHAN_BO_TRA_HANG" ("MaChiTietTra","MaLanNhanGoc","SoLuongTra","SoLuongNhapLai")
VALUES (9701,9701,1,0), (9702,9701,1,0);
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phieu_tra;
ALTER TABLE public."CHI_TIET_TRA_HANG" ENABLE TRIGGER trg_bao_ve_chi_tiet_tra;
ALTER TABLE public."PHAN_BO_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phan_bo_tra;
\endif

INSERT INTO public."DOI_SOAT_GIAO_DICH" (
    "MaDoiSoat","MaYeuCau","KhoaNghiaVu","MaHoaDon","MaPhieuTra","MaChiNhanh","MaNhanVien","LoaiGiaoDich",
    "SoTienGiaoDich","PhuongThucThanhToan","ThoiGianThucHien","TrangThaiTien","TrangThaiNghiepVu",
    "BangChungDoiSoat","ThoiGianKhoiTao","ThoiGianCapNhat","MaDoiSoatGoc")
SELECT v.id,gen_random_uuid(),v.obligation,'VF-SALE',v.refund,'CN01','NV018',v.kind,25000,
       'TIEN_MAT',c.month_start + v.event_delta,'DA_THUC_HIEN','HOAN_TAT','{"fixture":true}',
       c.month_start + v.event_delta,c.month_start + v.event_delta,v.original
FROM fixture_clock AS c CROSS JOIN (
    VALUES (9701,'VF-RECEIVE-MONEY',NULL,'NHAN_TIEN_BAN',interval '-1 hour',NULL::bigint),
           (9702,'VF-REFUND-MONEY','VF-RETURN','HOAN_TIEN_TRA_HANG',interval '1 hour',9701)
) AS v(id,obligation,refund,kind,event_delta,original);

INSERT INTO public."THANH_TOAN" ("MaThanhToan","MaHoaDon","PhuongThucThanhToan","SoTienThanhToan",
                                 "ThoiGianThanhToan","KetQuaThanhToan","MaDoiSoat")
SELECT v.id,v.bill,'TIEN_MAT',v.amount,c.month_start + v.event_delta,v.outcome,v.reconciliation
FROM fixture_clock AS c CROSS JOIN (
    VALUES (9701,'VF-SALE',25000,interval '-75 minutes','THAT_BAI',NULL::bigint),
           (9702,'VF-SALE',25000,interval '-1 hour','THANH_CONG',9701),
           (9703,'VF-FAILED',32000,interval '-2 hours','THAT_BAI',NULL)
) AS v(id,bill,amount,event_delta,outcome,reconciliation);

-- Nạp trực tiếp Q06/Q11 từ mã nguồn để đối chiếu cả hai chiều, kể cả số lần xuất hiện của dòng.
CREATE TEMP TABLE reporting_query_source (
    line_number bigint GENERATED ALWAYS AS IDENTITY,
    line text NOT NULL
);
\copy reporting_query_source (line) FROM 'database/queries/02-inventory.sql'
\copy reporting_query_source (line) FROM 'database/queries/03-sales-and-members.sql'
WITH marked AS (
    SELECT line_number, line,
           max(substring(line FROM '^-- (Q[0-9]{2}) ')) OVER (ORDER BY line_number) AS code
    FROM reporting_query_source
)
SELECT format('CREATE TEMP TABLE expected_%s AS %s', lower(code), string_agg(line, chr(10) ORDER BY line_number))
FROM marked
WHERE code IN ('Q06', 'Q11') AND line !~ '^--'
GROUP BY code
ORDER BY code \gexec

INSERT INTO reporting_checks VALUES
    ('V01 inactive excluded and root retained', (
        SELECT count(*) = 100 AND count(*) FILTER (WHERE "MaHangHoa" = 'HH002') = 0
            AND count(*) FILTER (WHERE "MaHangHoa" = 'VF-ROOT' AND "MaDanhMuc" = 'DM01'
                AND "MaDanhMucCha" IS NULL AND "TenDanhMucCha" IS NULL) = 1
        FROM public.v_mat_hang_dang_kinh_doanh)),
    ('V02 physical and sellable stock diverge', (
        SELECT count(*) = 3
            AND count(*) FILTER (WHERE "MaChiNhanh" = 'CN01' AND "MaHangHoa" = 'HH001'
                AND "TonThucTe" = 12 AND "TonCoTheBan" = 10) = 1
            AND count(*) FILTER (WHERE "MaChiNhanh" = 'CN01' AND "MaHangHoa" = 'HH002'
                AND "TonThucTe" = 4 AND "TonCoTheBan" = 0) = 1
            AND count(*) FILTER (WHERE "MaChiNhanh" = 'CN02' AND "MaHangHoa" = 'HH001'
                AND "TonThucTe" = 0 AND "TonCoTheBan" = 0 AND "SoLuongTonToiThieu" IS NOT NULL) = 1
        FROM public.v_tong_hop_ton_kho
        WHERE ("MaChiNhanh", "MaHangHoa") IN (('CN01','HH001'),('CN01','HH002'),('CN02','HH001')))),
    ('V02 matches Q06', NOT EXISTS (
        (SELECT * FROM public.v_tong_hop_ton_kho EXCEPT ALL SELECT * FROM expected_q06)
        UNION ALL
        (SELECT * FROM expected_q06 EXCEPT ALL SELECT * FROM public.v_tong_hop_ton_kho))),
    ('V03 failed payments ignored and full refund in next period', (
        SELECT count(*) = 2 AND bool_and("MaChiNhanh" = 'CN01')
            AND array_agg("SoHoaDon" ORDER BY "Thang") = ARRAY[1,0]::bigint[]
            AND array_agg("SoPhieuTra" ORDER BY "Thang") = ARRAY[0,1]::bigint[]
            AND array_agg("ThucThu" ORDER BY "Thang") = ARRAY[25000,0]::numeric[]
            AND array_agg("HoanTien" ORDER BY "Thang") = ARRAY[0,25000]::numeric[]
            AND array_agg("DoanhThuThuan" ORDER BY "Thang") = ARRAY[25000,-25000]::numeric[]
        FROM public.v_doanh_thu_chi_nhanh)),
    ('V03 matches Q11', NOT EXISTS (
        (SELECT * FROM public.v_doanh_thu_chi_nhanh EXCEPT ALL SELECT * FROM expected_q11)
        UNION ALL
        (SELECT * FROM expected_q11 EXCEPT ALL SELECT * FROM public.v_doanh_thu_chi_nhanh))),
    ('F01 positive, inactive, in-transit and absent pair',
        public.fn_ton_co_the_ban('CN01', 'HH001') = 10
        AND public.fn_ton_co_the_ban('CN01', 'HH002') = 0
        AND public.fn_ton_co_the_ban('CN02', 'HH001') = 0
        AND public.fn_ton_co_the_ban('CN01', 'VF-ROOT') = 0);

SELECT test_case, passed FROM reporting_checks ORDER BY test_case;
ROLLBACK;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'VF-%')
       OR EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaLo" LIKE 'VF-%')
       OR EXISTS (SELECT 1 FROM public."HANG_HOA" WHERE "MaHangHoa" LIKE 'VF-%')
       OR NOT EXISTS (SELECT 1 FROM public."HANG_HOA"
                      WHERE "MaHangHoa" = 'HH002' AND "TrangThai" = 'HOAT_DONG')
    THEN
        RAISE EXCEPTION 'fixture state remains after rollback';
    END IF;
END $$;
\echo view_function_validation complete: assertions passed and fixtures rolled back
