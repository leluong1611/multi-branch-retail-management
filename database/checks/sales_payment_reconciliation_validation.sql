-- PostgreSQL 17, database thử riêng đã nạp seed.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_payment_test(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_payment_test.';
    END IF;
END $$;

\if :{?payment_verify}
DO $$
BEGIN
    IF (SELECT count(*) FROM public."DOI_SOAT_GIAO_DICH" WHERE "KhoaNghiaVu" = 'PAY-RACE:NHAN') <> 1
       OR NOT EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
           WHERE "MaYeuCau" = '04000000-0000-0000-0000-000000000010' AND "TrangThaiTien" = 'CHUA_THUC_HIEN')
       OR NOT EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
           WHERE "MaHoaDon" = 'PAY-PERSIST' AND "TrangThaiTien" = 'DA_THUC_HIEN'
             AND "BangChungDoiSoat" -> 0 -> 'bang_chung' ->> 'tham_chieu' = 'FIXTURE-PERSIST')
       OR (SELECT "TrangThai" FROM public."HOA_DON" WHERE "MaHoaDon" = 'PAY-PERSIST') IS DISTINCT FROM 'DA_LAP'
       OR EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = 'PAY-PERSIST') THEN
        RAISE EXCEPTION 'Sai kết quả sau tranh chấp hoặc rollback nghiệp vụ.';
    END IF;
END $$;
\echo OK - one reservation and durable evidence after sale rollback
\else

BEGIN ISOLATION LEVEL READ COMMITTED;
SET LOCAL statement_timeout = '20s';
INSERT INTO public."KHACH_HANG" ("MaKhachHang","HoTen","SoDienThoai","NgayDangKy","SoDiemHienCo")
VALUES ('PAY-MEMBER','Thành viên kiểm thử','0000400407',clock_timestamp(),50);
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","SoDiemSuDung","TrangThai")
SELECT id,'CN01','NV018',member,clock_timestamp(),points,'DA_LAP'
FROM (VALUES ('PAY-OK','PAY-MEMBER',10), ('PAY-RETRY',NULL,0), ('PAY-ZERO','PAY-MEMBER',50),
             ('PAY-PERSIST',NULL,0), ('PAY-RACE',NULL,0)) AS v(id,member,points);
INSERT INTO public."CHI_TIET_HOA_DON" ("MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
SELECT id,'HH001',qty,price
FROM (VALUES ('PAY-OK',2,5000), ('PAY-OK',1,6000), ('PAY-RETRY',1,15000),
             ('PAY-ZERO',1,5000), ('PAY-PERSIST',1,15000), ('PAY-RACE',1,15000)) AS v(id,qty,price);

\if :{?payment_setup}
INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
VALUES ('HH001','PAY-PERSIST-LOT',(clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + 30);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('PAY-PERSIST-IN','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES ('PAY-PERSIST-IN','HH001','PAY-PERSIST-LOT',1,1000);
CALL public.sp_xac_nhan_nhap_hang('PAY-PERSIST-IN','NV008');
COMMIT;
CALL public.sp_khoi_tao_thu_tien_ban('PAY-PERSIST','NV018','04000000-0000-0000-0000-000000000009',15000,'TIEN_MAT',NULL,NULL);
CALL public.sp_ghi_nhan_thu_tien_ban('PAY-PERSIST','04000000-0000-0000-0000-000000000009','NV018',
    'DA_THUC_HIEN',15000,clock_timestamp(),'{"tham_chieu":"FIXTURE-PERSIST"}');
-- Hoàn tất qua đường nghiệp vụ thật, sau đó rollback để đối chiếu bằng chứng.
BEGIN;
CALL public.sp_hoan_tat_ban_hang('PAY-PERSIST','NV018','04000000-0000-0000-0000-000000000009');
ROLLBACK;
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE "MaHoaDon" = 'PAY-PERSIST' AND "TrangThaiTien" = 'DA_THUC_HIEN'
          AND "TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
    ) OR EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = 'PAY-PERSIST')
      OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaLo" = 'PAY-PERSIST-LOT') IS DISTINCT FROM 1
      OR (SELECT "TrangThai" FROM public."HOA_DON" WHERE "MaHoaDon" = 'PAY-PERSIST') IS DISTINCT FROM 'DA_LAP' THEN
        RAISE EXCEPTION 'Bằng chứng hoặc nghiệp vụ sau rollback không đúng.';
    END IF;
END $$;
\echo OK - fixture and evidence committed, simulated sale rolled back
\else

CREATE FUNCTION pg_temp.expect_error(sql text, state text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Expected failure: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state THEN RAISE; END IF;
END $$;
CREATE TEMP TABLE payment_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));

SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000001',16000,'TIEN_MAT',NULL,NULL)$q$,'22023');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000001',15000,'INVALID',NULL,NULL)$q$,'22023');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV019','04000000-0000-0000-0000-000000000001',15000,'TIEN_MAT',NULL,NULL)$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV003','04000000-0000-0000-0000-000000000001',15000,'TIEN_MAT',NULL,NULL)$q$,'42501');
CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000001',15000,'TIEN_MAT',NULL,NULL) \gset
INSERT INTO payment_checks VALUES ('Correct amount and initial status', :'p_ket_qua' = 'KHOI_TAO_MOI' AND :'p_trang_thai_tien' = 'CHUA_THUC_HIEN');
CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000001',15000,'TIEN_MAT',NULL,NULL) \gset
INSERT INTO payment_checks VALUES ('Same UUID resumes lookup only', :'p_ket_qua' = 'DA_TON_TAI' AND :'p_trang_thai_tien' = 'CHUA_THUC_HIEN');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000001',15000,'CHUYEN_KHOAN',NULL,NULL)$q$,'22023');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-RETRY','NV018','04000000-0000-0000-0000-000000000001',15000,'TIEN_MAT',NULL,NULL)$q$,'22023');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000002',15000,'TIEN_MAT',NULL,NULL)$q$,'55000');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-OK','04000000-0000-0000-0000-000000000001','NV018','DA_THUC_HIEN',14000,clock_timestamp(),'{"tham_chieu":"WRONG"}')$q$,'22023');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-OK','04000000-0000-0000-0000-000000000001','NV018','DA_THUC_HIEN',15000,clock_timestamp(),NULL)$q$,'22023');
SELECT clock_timestamp() AS received_at \gset
CALL public.sp_ghi_nhan_thu_tien_ban('PAY-OK','04000000-0000-0000-0000-000000000001','NV018',
    'DA_THUC_HIEN',15000,:'received_at','{"tham_chieu":"FIXTURE-OK"}');
CALL public.sp_ghi_nhan_thu_tien_ban('PAY-OK','04000000-0000-0000-0000-000000000001','NV018',
    'DA_THUC_HIEN',15000,:'received_at','{"tham_chieu":"FIXTURE-OK"}');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018','04000000-0000-0000-0000-000000000002',15000,'TIEN_MAT',NULL,NULL)$q$,'55000');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-OK','04000000-0000-0000-0000-000000000001','NV003','THAT_BAI',0,NULL,'{"tham_chieu":"MUST-NOT-OVERRIDE"}')$q$,'55000');
INSERT INTO payment_checks VALUES ('Evidence recorded once and success terminal', (
    SELECT count(*) = 1 AND bool_and("TrangThaiTien" = 'DA_THUC_HIEN' AND "TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
      AND jsonb_array_length("BangChungDoiSoat") = 1 AND "ThoiGianThucHien" = :'received_at'::timestamptz)
    FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaHoaDon" = 'PAY-OK'
));

CALL public.sp_khoi_tao_thu_tien_ban('PAY-RETRY','NV018','04000000-0000-0000-0000-000000000003',15000,'CHUYEN_KHOAN',NULL,NULL);
CALL public.sp_ghi_nhan_thu_tien_ban('PAY-RETRY','04000000-0000-0000-0000-000000000003','NV018',
    'CHUA_XAC_DINH',NULL,NULL,'{"tham_chieu":"FIXTURE-UNKNOWN"}');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-RETRY','NV018','04000000-0000-0000-0000-000000000004',15000,'TIEN_MAT',NULL,NULL)$q$,'55000');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-RETRY','04000000-0000-0000-0000-000000000003','NV018','DA_THUC_HIEN',15000,clock_timestamp(),'{"tham_chieu":"NEEDS-MANAGER"}')$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-RETRY','04000000-0000-0000-0000-000000000003','NV018','THAT_BAI',0,NULL,'{"tham_chieu":"NEEDS-MANAGER"}')$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('PAY-RETRY','04000000-0000-0000-0000-000000000003','NV004','THAT_BAI',0,NULL,'{"tham_chieu":"WRONG-BRANCH"}')$q$,'42501');
CALL public.sp_ghi_nhan_thu_tien_ban('PAY-RETRY','04000000-0000-0000-0000-000000000003','NV003',
    'THAT_BAI',0,NULL,'{"tham_chieu":"FIXTURE-NO-MONEY"}');
SELECT pg_temp.expect_error($q$UPDATE public."HOA_DON" SET "ThoiGianLap" = "ThoiGianLap" - interval '1 minute'
    WHERE "MaHoaDon" = 'PAY-RETRY'$q$,'55000');
SELECT pg_temp.expect_error($q$UPDATE public."CHI_TIET_HOA_DON" SET "DonGiaBan" = 1
    WHERE "MaHoaDon" = 'PAY-RETRY'$q$,'55000');
CALL public.sp_khoi_tao_thu_tien_ban('PAY-RETRY','NV018','04000000-0000-0000-0000-000000000004',15000,'TIEN_MAT',NULL,NULL) \gset
INSERT INTO payment_checks VALUES ('Retry uses new UUID only after verification', :'p_ket_qua' = 'KHOI_TAO_MOI' AND (
    SELECT "TrangThaiTien" = 'THAT_BAI' AND "KetQuaXuLy" = 'XAC_MINH_KHONG_NHAN_TIEN'
       AND "MaQuanLyXacMinh" = 'NV003' AND "ThoiGianXacMinh" IS NOT NULL
       AND "BangChungDoiSoat" -> 0 -> 'bang_chung' ->> 'tham_chieu' = 'FIXTURE-UNKNOWN'
       AND "BangChungDoiSoat" -> 1 -> 'bang_chung' ->> 'tham_chieu' = 'FIXTURE-NO-MONEY'
    FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = '04000000-0000-0000-0000-000000000003'
));
CALL public.sp_khoi_tao_thu_tien_ban('PAY-ZERO','NV018',NULL,0,NULL,NULL,NULL) \gset
INSERT INTO payment_checks VALUES ('Zero total creates no obligation', :'p_ket_qua' = 'KHONG_THU' AND NOT EXISTS (
    SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaHoaDon" = 'PAY-ZERO'));
INSERT INTO payment_checks VALUES ('No sale, inventory, or points side effects', (
    SELECT NOT EXISTS (SELECT 1 FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'PAY-%' AND "TrangThai" <> 'DA_LAP')
       AND NOT EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" LIKE 'PAY-%')
       AND NOT EXISTS (SELECT 1 FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" USING ("MaChiTietHoaDon")
                       WHERE "MaHoaDon" LIKE 'PAY-%')
       AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" LIKE 'PAY-%')
       AND (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'PAY-MEMBER') = 50
));
INSERT INTO payment_checks VALUES ('Migration and ACLs, 35 tables', (
    SELECT count(*) = 2 AND bool_and(p.prokind = 'p' AND NOT p.prosecdef
       AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl, acldefault('f',p.proowner))) WHERE grantee = 0))
       AND (SELECT count(*) FROM pg_tables WHERE schemaname = 'public') = 35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version = 7)
    FROM pg_proc AS p WHERE p.oid IN (
        'public.sp_khoi_tao_thu_tien_ban(text,text,uuid,numeric,text)'::regprocedure,
        'public.sp_ghi_nhan_thu_tien_ban(text,uuid,text,text,numeric,timestamptz,jsonb)'::regprocedure)
));
INSERT INTO public."THANH_TOAN" ("MaHoaDon","ThoiGianThanhToan","KetQuaThanhToan")
VALUES ('PAY-RACE',clock_timestamp(),'THAT_BAI');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('PAY-RACE','NV018','04000000-0000-0000-0000-000000000010',15000,'TIEN_MAT',NULL,NULL)$q$,'P0001');
TABLE payment_checks;
ROLLBACK;

BEGIN ISOLATION LEVEL REPEATABLE READ;
DO $$
DECLARE
    result text;
    money_state text;
BEGIN
    CALL public.sp_khoi_tao_thu_tien_ban('PAY-OK','NV018',NULL,0,NULL,result,money_state);
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Procedure accepted REPEATABLE READ';
EXCEPTION WHEN SQLSTATE '25000' THEN NULL;
END $$;
ROLLBACK;
\echo OK - negative cases and transaction rollback checked
\endif
\endif
