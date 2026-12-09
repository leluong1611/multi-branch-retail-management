-- PostgreSQL 17. Database thử mới, đã migration và nạp seed. Fixture được commit để kiểm thử DEC-52.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_return_test_completion(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_return_test_completion riêng.';
    END IF;
END $$;

\if :{?completion_verify}
DO $$
BEGIN
    IF (SELECT count(*) FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaPhieuTra" = 'CB-GUEST'
          AND "TrangThaiNghiepVu" = 'HOAN_TAT') <> 1
       OR (SELECT count(*) FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'CB-GUEST'
          AND "LoaiHanhDong" = 'HOAN_TAT_TRA_HANG') <> 1
       OR (SELECT count(*) FROM public."TON_KHO" AS t JOIN public."CHI_TIET_TRA_HANG" USING ("MaChiTietTra")
           WHERE "MaPhieuTra" = 'CB-GUEST') <> 2
       OR NOT EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaPhieuTra" = 'CB-LOW'
          AND "TrangThaiTien" = 'DA_THUC_HIEN' AND "TrangThaiNghiepVu" = 'CHO_DOI_SOAT')
       OR (SELECT "TrangThai" FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'CB-LOW') IS DISTINCT FROM 'CHO_QUAN_LY'
       OR EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaPhieuTra" = 'CB-LOW')
       OR (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'RT-LOW') IS DISTINCT FROM 0 THEN
        RAISE EXCEPTION 'Sai kết quả xác minh tranh chấp hai phiên.';
    END IF;
END $$;
\echo OK - concurrent refund, completion and cross-branch points race
\else

\set return_setup 1
\ir return_intake_validation.sql
\unset return_setup

CREATE FUNCTION pg_temp.cb_input(bill text) RETURNS jsonb LANGUAGE sql STABLE AS $$
    SELECT jsonb_agg(jsonb_build_object('dong_ban',pb."MaChiTietHoaDon",'lan_nhan_goc',pb."MaLanNhan",
        'so_luong',pb."SoLuongPhanBo",'tinh_trang','NGUYEN_VEN') ORDER BY pb."MaChiTietHoaDon",pb."MaLanNhan")
    FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
    WHERE d."MaHoaDon" = bill
$$;
CREATE FUNCTION pg_temp.expect_cb_error(sql text, state text, fragment text DEFAULT '') RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Expected failure: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state OR (fragment <> '' AND strpos(SQLERRM, fragment) = 0) THEN RAISE; END IF;
END $$;

BEGIN;
-- Tạo kho hàng cho lần bán cạnh tranh ở CN02.
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('CB-CN02','KH02','NCC01','NV010',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES ('CB-CN02','HH086','RT-LOT-A',2,1000);
CALL public.sp_xac_nhan_nhap_hang('CB-CN02','NV010');
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","SoDiemSuDung","TrangThai")
VALUES ('CB-POINT-SPEND','CN02','NV019','RT-LOW',clock_timestamp(),3,'DA_LAP');
INSERT INTO public."CHI_TIET_HOA_DON" ("MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES ('CB-POINT-SPEND','HH086',1,300);
-- Khôi phục hạn trong fixture trước khi tiếp nhận và cho lô đến hạn sau tiếp nhận.
UPDATE public."LO_HANG" SET "HanSuDung" = (clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + 1
WHERE "MaLo" = 'RT-LOT-B';
CALL public.sp_tiep_nhan_tra_hang('CB-GUEST','RT-GUEST','NV018','Fixture nguyên vẹn và lỗi',
    jsonb_set(pg_temp.cb_input('RT-GUEST'),'{0,so_luong}','1') ||
    jsonb_build_array(pg_temp.cb_input('RT-GUEST')->0 || '{"so_luong":1,"tinh_trang":"LOI_XAC_NHAN"}'::jsonb));
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public."CHI_TIET_TRA_HANG" AS d JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
        WHERE d."MaPhieuTra" = 'CB-GUEST' AND d."MaChiTietHoaDonGoc" = 20902 AND pb."SoLuongNhapLai" = 1) THEN
        RAISE EXCEPTION 'Fixture lô phải còn hạn lúc tiếp nhận.';
    END IF;
END $$;
UPDATE public."LO_HANG" SET "HanSuDung" = (clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date
WHERE "MaLo" = 'RT-LOT-B';
CALL public.sp_tiep_nhan_tra_hang('CB-MEMBER','RT-MEMBER','NV018','Fixture thành viên',pg_temp.cb_input('RT-MEMBER'));
CALL public.sp_tiep_nhan_tra_hang('CB-ZERO','RT-ZERO','NV018','Fixture 0 đồng',pg_temp.cb_input('RT-ZERO'));
CALL public.sp_tiep_nhan_tra_hang('CB-LOW','RT-LOW','NV018','Fixture giờ 71 thiếu điểm',pg_temp.cb_input('RT-LOW'));
CALL public.sp_tiep_nhan_tra_hang('CB-ENDED','RT-ENDED','NV018','Fixture 0 đồng',pg_temp.cb_input('RT-ENDED'));
UPDATE public."HANG_HOA" SET "TrangThai" = 'NGUNG_KINH_DOANH' WHERE "MaHangHoa" = 'HH086';
COMMIT;

-- Riêng ca CB-ENDED xác nhận hàng ngừng kinh doanh không nhập lại.
CALL public.sp_hoan_tat_tra_hang('CB-ENDED','NV018');
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."TON_KHO" JOIN public."CHI_TIET_TRA_HANG" USING ("MaChiTietTra") WHERE "MaPhieuTra" = 'CB-ENDED') THEN
        RAISE EXCEPTION 'Hàng ngừng kinh doanh đã nhập lại.';
    END IF;
END $$;
UPDATE public."HANG_HOA" SET "TrangThai" = 'HOAT_DONG' WHERE "MaHangHoa" = 'HH086';

SELECT pg_temp.expect_cb_error($q$CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-LOW','NV003','10000000-0000-0000-0000-000000000003',NULL,NULL)$q$,'55000','Số dư điểm');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-LOW','NV018','10000000-0000-0000-0000-000000000003',NULL,NULL)$q$,'42501');
UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = 3 WHERE "MaKhachHang" = 'RT-LOW';
-- Mô phỏng hai giờ trôi qua sau tiếp nhận; chỉ dịch các mốc fixture liên quan.
BEGIN;
ALTER TABLE public."HOA_DON" DISABLE TRIGGER trg_bao_ve_hoa_don;
UPDATE public."HOA_DON" SET "ThoiGianLap"="ThoiGianLap"-interval '2 hours',"ThoiGianHoanTat"="ThoiGianHoanTat"-interval '2 hours'
WHERE "MaHoaDon"='RT-LOW';
ALTER TABLE public."HOA_DON" ENABLE TRIGGER trg_bao_ve_hoa_don;
ALTER TABLE public."PHIEU_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phieu_tra;
UPDATE public."PHIEU_TRA_HANG" SET "ThoiGianTiepNhan"="ThoiGianTiepNhan"-interval '2 hours' WHERE "MaPhieuTra"='CB-LOW';
ALTER TABLE public."PHIEU_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phieu_tra;
UPDATE public."THANH_TOAN" SET "ThoiGianThanhToan"="ThoiGianThanhToan"-interval '2 hours' WHERE "MaHoaDon"='RT-LOW';
UPDATE public."NHAT_KY_HE_THONG" SET "ThoiGianThaoTac"="ThoiGianThaoTac"-interval '2 hours'
WHERE "MaDoiTuong"='CB-LOW' AND "LoaiHanhDong"='TIEP_NHAN_TRA_HANG';
COMMIT;
CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-LOW','NV003','10000000-0000-0000-0000-000000000003',NULL,NULL);
CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-LOW','10000000-0000-0000-0000-000000000003','NV003',
    'DA_THUC_HIEN',30000,clock_timestamp(),'{"tham_chieu":"FIXTURE-LOW"}');

\if :{?completion_setup}
\echo OK - committed fixture for two-session refund and points races
\else
CREATE TEMP TABLE completion_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));
SELECT pg_temp.expect_cb_error($q$CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-GUEST','NV019','10000000-0000-0000-0000-000000000001',NULL,NULL)$q$,'42501');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-GUEST','NV008','10000000-0000-0000-0000-000000000001')$q$,'42501');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000001')$q$,'P0001','bằng chứng');
SELECT pg_temp.expect_cb_error($q$INSERT INTO public."PHIEU_TRA_HANG"
    ("MaPhieuTra","MaHoaDonGoc","MaNVTiepNhan","ThoiGianTiepNhan","ThoiGianHoanTat","LyDoTraHang","SoTienHoanLai","TrangThai")
    VALUES ('CB-DIRECT','RT-DRAFT','NV018',clock_timestamp(),clock_timestamp(),'Fixture',0,'HOAN_TAT')$q$,'55000');
SELECT pg_temp.expect_cb_error($q$UPDATE public."PHIEU_TRA_HANG" SET "TrangThai"='HOAN_TAT',"ThoiGianHoanTat"=clock_timestamp()
    WHERE "MaPhieuTra"='CB-GUEST'$q$,'P0001','bằng chứng');
SELECT pg_temp.expect_cb_error($q$UPDATE public."PHIEU_TRA_HANG" SET "TrangThai"='HOAN_TAT',"ThoiGianHoanTat"=clock_timestamp()
    WHERE "MaPhieuTra"='CB-ZERO'$q$,'P0001','Lần nhận');
BEGIN;
SELECT clock_timestamp() AS direct_moc \gset
SELECT format('UPDATE public."PHIEU_TRA_HANG" SET "TrangThai"=''HOAN_TAT'',"ThoiGianHoanTat"=%L WHERE "MaPhieuTra"=''CB-ZERO''',
    :'direct_moc') AS direct_finish \gset
INSERT INTO public."TON_KHO" ("MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietTra","MaLanNhanGoc")
SELECT t."MaKho",t."MaHangHoa",t."MaLo",:'direct_moc',1,1,d."MaChiTietTra",t."MaLanNhan"
FROM public."CHI_TIET_TRA_HANG" AS d JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
JOIN public."TON_KHO" AS t ON t."MaLanNhan"=pb."MaLanNhanGoc" WHERE d."MaPhieuTra"='CB-ZERO';
SELECT pg_temp.expect_cb_error(:'direct_finish','P0001','biến động');
INSERT INTO public."BIEN_DONG_KHO" ("MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong")
SELECT t."MaLanNhan",'NHAP_LAI_TRA_HANG',1,:'direct_moc'
FROM public."TON_KHO" AS t JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra") WHERE d."MaPhieuTra"='CB-ZERO';
SELECT pg_temp.expect_cb_error(:'direct_finish','P0001','Lịch sử điểm');
ROLLBACK;
SELECT pg_temp.expect_cb_error($q$UPDATE public."PHIEU_TRA_HANG" SET "ThoiGianTiepNhan"="ThoiGianTiepNhan"-interval '1 hour'
    WHERE "MaPhieuTra"='CB-GUEST'$q$,'55000','chốt');
SELECT pg_temp.expect_cb_error($q$UPDATE public."CHI_TIET_TRA_HANG" SET "TinhTrangHangHoa"='LOI_XAC_NHAN'
    WHERE "MaPhieuTra"='CB-ZERO'$q$,'55000','chốt');
SELECT pg_temp.expect_cb_error($q$UPDATE public."PHAN_BO_TRA_HANG" SET "SoLuongNhapLai"=0
    WHERE "MaChiTietTra" IN (SELECT "MaChiTietTra" FROM public."CHI_TIET_TRA_HANG" WHERE "MaPhieuTra"='CB-ZERO')$q$,'55000','chốt');
SELECT pg_temp.expect_cb_error($q$DELETE FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra"='CB-ZERO'$q$,'55000','xóa');

CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000001',NULL,NULL) \gset
INSERT INTO completion_checks VALUES ('New reservation only once', :'p_ket_qua' = 'KHOI_TAO_MOI' AND :'p_trang_thai_tien' = 'CHUA_THUC_HIEN');
CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000001',NULL,NULL) \gset
INSERT INTO completion_checks VALUES ('Same UUID is lookup only', :'p_ket_qua' = 'DA_TON_TAI');
CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-GUEST','10000000-0000-0000-0000-000000000001','NV018',
    'CHUA_XAC_DINH',NULL,NULL,'{"tham_chieu":"FIXTURE-UNKNOWN"}');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000011',NULL,NULL)$q$,'55000','đã có lượt');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-GUEST','10000000-0000-0000-0000-000000000001','NV018','THAT_BAI',0,NULL,'{"tham_chieu":"Fixture"}')$q$,'42501');
CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-GUEST','10000000-0000-0000-0000-000000000001','NV003',
    'THAT_BAI',0,NULL,'{"tham_chieu":"FIXTURE-NO-MONEY"}');
CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000011',NULL,NULL);
SELECT pg_temp.expect_cb_error($q$CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-GUEST','10000000-0000-0000-0000-000000000011','NV018','DA_THUC_HIEN',19000,clock_timestamp(),'{"tham_chieu":"Fixture"}')$q$,'22023','Số tiền');
CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-GUEST','10000000-0000-0000-0000-000000000011','NV018',
    'DA_THUC_HIEN',20000,clock_timestamp(),'{"tham_chieu":"FIXTURE-REFUND"}');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000001')$q$,'P0001','bằng chứng');
SELECT pg_temp.expect_cb_error($q$DELETE FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau"='10000000-0000-0000-0000-000000000011'$q$,'P0001','xóa');
SELECT pg_temp.expect_cb_error($q$UPDATE public."DOI_SOAT_GIAO_DICH" SET "BangChungDoiSoat"='[]'
    WHERE "MaYeuCau"='10000000-0000-0000-0000-000000000011'$q$,'P0001','đã chốt');
CALL public.sp_hoan_tat_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000011');
CALL public.sp_hoan_tat_tra_hang('CB-GUEST','NV018','10000000-0000-0000-0000-000000000011');

CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-MEMBER','NV018','10000000-0000-0000-0000-000000000002',NULL,NULL);
BEGIN;
CALL public.sp_ghi_nhan_hoan_tien_tra_hang('CB-MEMBER','10000000-0000-0000-0000-000000000002','NV018',
    'DA_THUC_HIEN',21000,clock_timestamp(),'{"tham_chieu":"FIXTURE-MEMBER"}');
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-MEMBER','NV018','10000000-0000-0000-0000-000000000002')$q$,'P0001','bằng chứng');
COMMIT;

BEGIN;
CREATE FUNCTION pg_temp.cb_fail_audit() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW."MaDoiTuong"='CB-MEMBER' AND NEW."LoaiHanhDong"='HOAN_TAT_TRA_HANG' THEN
        RAISE EXCEPTION 'Fixture late audit error';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER cb_test_fail_audit BEFORE INSERT ON public."NHAT_KY_HE_THONG"
FOR EACH ROW EXECUTE FUNCTION pg_temp.cb_fail_audit();
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-MEMBER','NV018','10000000-0000-0000-0000-000000000002')$q$,'P0001','Fixture late audit error');
ROLLBACK;
INSERT INTO completion_checks VALUES ('Late error rolled back all effects but preserved committed evidence', (
    SELECT p."TrangThai" = 'DA_TIEP_NHAN' AND ds."TrangThaiTien" = 'DA_THUC_HIEN' AND ds."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
       AND NOT EXISTS (SELECT 1 FROM public."TON_KHO" JOIN public."CHI_TIET_TRA_HANG" USING ("MaChiTietTra") WHERE "MaPhieuTra"='CB-MEMBER')
       AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaPhieuTra"='CB-MEMBER')
       AND (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang"='RT-MEMBER')=0
    FROM public."PHIEU_TRA_HANG" AS p JOIN public."DOI_SOAT_GIAO_DICH" AS ds USING ("MaPhieuTra")
    WHERE p."MaPhieuTra"='CB-MEMBER'));
CALL public.sp_hoan_tat_tra_hang('CB-MEMBER','NV018','10000000-0000-0000-0000-000000000002');
BEGIN;
UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = 2147483647 WHERE "MaKhachHang" = 'RT-MEMBER';
SELECT pg_temp.expect_cb_error($q$CALL public.sp_hoan_tat_tra_hang('CB-ZERO','NV018')$q$,'22003','giới hạn');
ROLLBACK;
CALL public.sp_khoi_tao_hoan_tien_tra_hang('CB-ZERO','NV018',NULL,NULL,NULL);
CALL public.sp_hoan_tat_tra_hang('CB-ZERO','NV018');
CALL public.sp_hoan_tat_tra_hang('CB-LOW','NV003','10000000-0000-0000-0000-000000000003');

INSERT INTO completion_checks VALUES
('Guest returns two good units only; expired in wait and defective stay out', (
    SELECT sum(pb."SoLuongNhapLai")=2 AND sum(t."SoLuongNhan")=2
       AND bool_and(CASE WHEN d."TinhTrangHangHoa"='LOI_XAC_NHAN' OR d."MaChiTietHoaDonGoc"=20902
                       THEN t."MaLanNhan" IS NULL ELSE t."ThoiGianNhan"=p."ThoiGianHoanTat"
                        AND b."SoLuongBienDong"=t."SoLuongNhan" AND b."ThoiGianBienDong"=p."ThoiGianHoanTat" END)
    FROM public."PHIEU_TRA_HANG" AS p JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaPhieuTra")
    JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
    LEFT JOIN public."TON_KHO" AS t USING ("MaChiTietTra","MaLanNhanGoc")
    LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaLanNhan")
    WHERE p."MaPhieuTra"='CB-GUEST')),
('Member restores used points and removes awarded points; 0 refund has no obligation', (
    SELECT jsonb_object_agg("LoaiBienDong","SoDiemThayDoi")='{"HOAN_DIEM":10,"THU_HOI_DIEM":-2}'::jsonb
       AND (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang"='RT-MEMBER')=28
       AND NOT EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaPhieuTra"='CB-ZERO')
    FROM public."LICH_SU_DIEM" WHERE "MaPhieuTra"='CB-MEMBER')),
('Hour 71 request completed after 72 hours by manager once points suffice', (
    SELECT (p."ThoiGianTiepNhan"-h."ThoiGianHoanTat") BETWEEN interval '71 hours' AND interval '72 hours'
       AND p."ThoiGianHoanTat"-h."ThoiGianHoanTat" >= interval '73 hours'
       AND p."MaQuanLyDuyet"='NV003' AND p."TrangThai"='HOAN_TAT'
    FROM public."PHIEU_TRA_HANG" AS p JOIN public."HOA_DON" AS h ON h."MaHoaDon"=p."MaHoaDonGoc"
    WHERE p."MaPhieuTra"='CB-LOW')),
('Failed refund retains evidence and successful retry is final', (
    SELECT count(*)=2 AND count(*) FILTER (WHERE "TrangThaiTien"='THAT_BAI' AND jsonb_array_length("BangChungDoiSoat")=2)=1
       AND count(*) FILTER (WHERE "TrangThaiNghiepVu"='HOAN_TAT' AND "TrangThaiTien"='DA_THUC_HIEN')=1
       AND (SELECT count(*) FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong"='CB-GUEST' AND "LoaiHanhDong"='HOAN_TAT_TRA_HANG')=1
    FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaPhieuTra"='CB-GUEST')),
('010, 35 tables, SECURITY INVOKER and no PUBLIC', (
    SELECT count(*)=3 AND bool_and(p.prokind='p' AND NOT p.prosecdef AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) WHERE grantee=0))
       AND (SELECT count(*) FROM pg_tables WHERE schemaname='public')=35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version=10)
    FROM pg_proc AS p WHERE p.oid IN (
       'public.sp_khoi_tao_hoan_tien_tra_hang(text,text,uuid)'::regprocedure,
       'public.sp_ghi_nhan_hoan_tien_tra_hang(text,uuid,text,text,numeric,timestamptz,jsonb)'::regprocedure,
       'public.sp_hoan_tat_tra_hang(text,text,uuid)'::regprocedure)));
TABLE completion_checks;
\echo OK - refund, return completion, evidence rollback and direct-write checks
\endif
\endif
