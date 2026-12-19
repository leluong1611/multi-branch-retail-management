-- PostgreSQL 17. Database thử mới đã migration và nạp seed. Fixture commit riêng để thử DEC-52.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_compensation_test(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_compensation_test.';
    END IF;
END $$;

\if :{?compensation_verify}
DO $$
BEGIN
    IF (SELECT count(*) FROM public."DOI_SOAT_GIAO_DICH"
        WHERE "MaHoaDon"='CP-BLOCK' AND "LoaiGiaoDich"='HOAN_TIEN_KHAC_PHUC') <> 1
       OR EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" IN ('CP-BLOCK','CP-HOLD') AND "KetQuaThanhToan"='THANH_CONG')
       OR (SELECT count(*) FROM public."DOI_SOAT_GIAO_DICH"
           WHERE "MaHoaDon"='CP-HOLD' AND "LoaiGiaoDich"='HOAN_TIEN_KHAC_PHUC') <> 1
       OR EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaHoaDon"='CP-SELL' AND "LoaiGiaoDich"='HOAN_TIEN_KHAC_PHUC')
       OR NOT EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon"='CP-SELL' AND "KetQuaThanhToan"='THANH_CONG')
       OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaChiTietNhap"=21101) IS DISTINCT FROM 5 THEN
        RAISE EXCEPTION 'Sai kết quả tranh chấp bán và hoàn bù trừ.';
    END IF;
END $$;
\echo OK - one compensation, no sale on blocked invoice, and only one stock deduction
\else

BEGIN;
INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo") VALUES ('HH086','CP-LOT');
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('CP-IN','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (21101,'CP-IN','HH086','CP-LOT',6,1000);
CALL public.sp_xac_nhan_nhap_hang('CP-IN','NV008');
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","TrangThai")
SELECT bill,'CN01','NV018','KH0001',clock_timestamp(),'DA_LAP'
FROM (VALUES ('CP-FAIL'),('CP-LECH'),('CP-UNKNOWN'),('CP-BLOCK'),('CP-SELL'),('CP-HOLD')) AS v(bill);
INSERT INTO public."CHI_TIET_HOA_DON" ("MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
SELECT bill,item,1,20000 FROM (VALUES ('CP-FAIL','HH087'),('CP-LECH','HH086'),('CP-UNKNOWN','HH086'),
                                     ('CP-BLOCK','HH086'),('CP-SELL','HH086'),('CP-HOLD','HH086')) AS v(bill,item);
COMMIT;

CREATE FUNCTION pg_temp.cp_uuid(n int) RETURNS uuid LANGUAGE sql IMMUTABLE
AS $$ SELECT ('11000000-0000-0000-0000-' || lpad(n::text,12,'0'))::uuid $$;
CREATE FUNCTION pg_temp.expect_cp_error(sql text, state text, fragment text DEFAULT '') RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Expected failure: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state OR (fragment <> '' AND strpos(SQLERRM,fragment)=0) THEN RAISE; END IF;
END $$;

SELECT format('CALL public.sp_khoi_tao_thu_tien_ban(%L,%L,%L,20000,%L,NULL,NULL);',bill,'NV018',pg_temp.cp_uuid(n),'TIEN_MAT')
FROM (VALUES ('CP-FAIL',1),('CP-LECH',2),('CP-UNKNOWN',3),('CP-BLOCK',4),('CP-SELL',5),('CP-HOLD',6)) AS v(bill,n) \gexec
SELECT format('CALL public.sp_ghi_nhan_thu_tien_ban(%L,%L,%L,%L,20000,clock_timestamp(),%L);',
    bill,pg_temp.cp_uuid(n),'NV018','DA_THUC_HIEN','{"tham_chieu":"FIXTURE-RECEIVED"}')
FROM (VALUES ('CP-FAIL',1),('CP-BLOCK',4),('CP-SELL',5),('CP-HOLD',6)) AS v(bill,n) \gexec
CALL public.sp_ghi_nhan_thu_tien_ban('CP-LECH',pg_temp.cp_uuid(2),'NV018',
    'CHUA_XAC_DINH',12000,clock_timestamp(),'{"tham_chieu":"FIXTURE-WRONG-AMOUNT"}');
CALL public.sp_ghi_nhan_thu_tien_ban('CP-UNKNOWN',pg_temp.cp_uuid(3),'NV018',
    'CHUA_XAC_DINH',NULL,NULL,'{"tham_chieu":"FIXTURE-UNKNOWN-RECEIPT"}');

\if :{?compensation_setup}
\echo OK - fixture committed for refund and sale races
\else

CREATE TEMP TABLE compensation_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));
CREATE TEMP TABLE compensation_snapshot AS
SELECT
    (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaLanNhan") FROM public."TON_KHO" AS t) AS stock,
    (SELECT jsonb_agg(to_jsonb(b) ORDER BY "MaBienDong") FROM public."BIEN_DONG_KHO" AS b) AS ledger,
    (SELECT jsonb_agg(to_jsonb(p) ORDER BY "MaThanhToan") FROM public."THANH_TOAN" AS p) AS payment,
    (SELECT jsonb_agg(to_jsonb(l) ORDER BY "MaLichSuDiem") FROM public."LICH_SU_DIEM" AS l) AS points,
    (SELECT jsonb_agg(to_jsonb(k) ORDER BY "MaKhachHang") FROM public."KHACH_HANG" AS k) AS members,
    (SELECT jsonb_agg(to_jsonb(h) ORDER BY "MaHoaDon") FROM public."HOA_DON" AS h) AS invoices,
    (SELECT jsonb_agg(to_jsonb(pb) ORDER BY "MaChiTietHoaDon","MaLanNhan") FROM public."PHAN_BO_BAN_HANG" AS pb) AS allocations,
    (SELECT jsonb_agg(to_jsonb(v) ORDER BY "MaChiNhanh","Thang") FROM public.v_doanh_thu_chi_nhanh AS v) AS revenue;

SELECT pg_temp.expect_cp_error($q$CALL public.sp_hoan_tat_ban_hang('CP-FAIL','NV018',pg_temp.cp_uuid(1))$q$,'P0001','Không đủ tồn');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV018',pg_temp.cp_uuid(1),pg_temp.cp_uuid(11),20000,'Thiếu tồn','{"tham_chieu":"XF"}',NULL,NULL)$q$,'42501');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV004',pg_temp.cp_uuid(1),pg_temp.cp_uuid(11),20000,'Thiếu tồn','{"tham_chieu":"XF"}',NULL,NULL)$q$,'42501');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-UNKNOWN','NV003',pg_temp.cp_uuid(3),pg_temp.cp_uuid(13),20000,'Chưa rõ tiền','{"tham_chieu":"XF"}',NULL,NULL)$q$,'22023','thực nhận');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-LECH','NV003',pg_temp.cp_uuid(2),pg_temp.cp_uuid(12),20000,'Sai tiền','{"tham_chieu":"XF"}',NULL,NULL)$q$,'22023','thực nhận');

CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV003',pg_temp.cp_uuid(1),pg_temp.cp_uuid(11),
    20000,'Thiếu tồn','{"tham_chieu":"FIXTURE-MANAGER"}',NULL,NULL) \gset
INSERT INTO compensation_checks VALUES ('New failure compensation reserves once', :'p_ket_qua' = 'KHOI_TAO_MOI');
CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV003',pg_temp.cp_uuid(1),pg_temp.cp_uuid(11),
    20000,'Thiếu tồn','{"tham_chieu":"FIXTURE-MANAGER"}',NULL,NULL) \gset
INSERT INTO compensation_checks VALUES ('Same UUID is only a lookup', :'p_ket_qua' = 'DA_TON_TAI' AND :'p_trang_thai_tien' = 'CHUA_THUC_HIEN');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV003',pg_temp.cp_uuid(1),pg_temp.cp_uuid(11),20000,'Nội dung khác','{"tham_chieu":"XF"}',NULL,NULL)$q$,'22023','UUID');
CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(11),'NV003','CHUA_XAC_DINH',NULL,NULL,'{"tham_chieu":"FIXTURE-UNKNOWN"}');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV003',pg_temp.cp_uuid(1),pg_temp.cp_uuid(21),20000,'Thiếu tồn','{"tham_chieu":"XF"}',NULL,NULL)$q$,'55000','đã có lượt');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(11),'NV003')$q$,'55000','bằng chứng');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(11),'NV018','THAT_BAI',0,NULL,'{"tham_chieu":"XF"}')$q$,'42501');
CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(11),'NV003','THAT_BAI',0,NULL,'{"tham_chieu":"FIXTURE-NO-REFUND"}');
CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-FAIL','NV003',pg_temp.cp_uuid(1),pg_temp.cp_uuid(21),
    20000,'Thiếu tồn','{"tham_chieu":"FIXTURE-RETRY"}',NULL,NULL);
CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(21),'NV003','DA_THUC_HIEN',20000,clock_timestamp(),'{"tham_chieu":"FIXTURE-REFUNDED"}');
CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-FAIL',pg_temp.cp_uuid(21),'NV003');

CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-LECH','NV003',pg_temp.cp_uuid(2),pg_temp.cp_uuid(12),
    12000,'Thực nhận khác giá hóa đơn','{"tham_chieu":"FIXTURE-VERIFY-12000"}',NULL,NULL);
SELECT pg_temp.expect_cp_error($q$CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003','DA_THUC_HIEN',20000,clock_timestamp(),'{"tham_chieu":"XF"}')$q$,'22023','Số tiền');
BEGIN;
CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003','DA_THUC_HIEN',12000,clock_timestamp(),'{"tham_chieu":"FIXTURE-REFUND-12000"}');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003')$q$,'55000','commit riêng');
COMMIT;
BEGIN;
CREATE FUNCTION pg_temp.cp_fail_audit() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW."MaDoiTuong"='CP-LECH' AND NEW."LoaiHanhDong"='HOAN_TAT_HOAN_BU_TRU' THEN
        RAISE EXCEPTION 'Fixture late audit error';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER cp_test_fail_audit BEFORE INSERT ON public."NHAT_KY_HE_THONG"
FOR EACH ROW EXECUTE FUNCTION pg_temp.cp_fail_audit();
SELECT pg_temp.expect_cp_error($q$CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003')$q$,'P0001','Fixture late audit error');
ROLLBACK;
INSERT INTO compensation_checks VALUES ('Late rollback preserves committed proof for both records', (
    SELECT ds."TrangThaiNghiepVu"='CHO_DOI_SOAT' AND ds."TrangThaiTien"='DA_THUC_HIEN'
      AND ds."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_hoan' = '12000'::jsonb
      AND g."TrangThaiNghiepVu"='CHO_DOI_SOAT' AND g."TrangThaiTien"='CHUA_XAC_DINH'
    FROM public."DOI_SOAT_GIAO_DICH" AS ds JOIN public."DOI_SOAT_GIAO_DICH" AS g ON g."MaDoiSoat"=ds."MaDoiSoatGoc"
    WHERE ds."MaYeuCau"=pg_temp.cp_uuid(12)
));
CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003');
CALL public.sp_hoan_tat_hoan_tien_bu_tru('CP-LECH',pg_temp.cp_uuid(12),'NV003');
SELECT pg_temp.expect_cp_error($q$DELETE FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau"=pg_temp.cp_uuid(12)$q$,'P0001','Không xóa');
SELECT pg_temp.expect_cp_error($q$UPDATE public."DOI_SOAT_GIAO_DICH" SET "BangChungDoiSoat"='[]' WHERE "MaYeuCau"=pg_temp.cp_uuid(2)$q$,'P0001','bù trừ');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_thu_tien_ban('CP-LECH','NV018',pg_temp.cp_uuid(32),20000,'TIEN_MAT',NULL,NULL)$q$,'55000');

CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-BLOCK','NV003',pg_temp.cp_uuid(4),pg_temp.cp_uuid(14),
    20000,'Không thể bán','{"tham_chieu":"FIXTURE-BLOCK"}',NULL,NULL);
SELECT pg_temp.expect_cp_error($q$CALL public.sp_hoan_tat_ban_hang('CP-BLOCK','NV018',pg_temp.cp_uuid(4))$q$,'55000','bù trừ');
SELECT pg_temp.expect_cp_error($q$INSERT INTO public."THANH_TOAN"
    ("MaHoaDon","SoTienThanhToan","PhuongThucThanhToan","ThoiGianThanhToan","KetQuaThanhToan")
    VALUES ('CP-BLOCK',20000,'TIEN_MAT',clock_timestamp(),'THANH_CONG')$q$,'55000','bù trừ');
SELECT pg_temp.expect_cp_error($q$INSERT INTO public."DOI_SOAT_GIAO_DICH"
    ("MaYeuCau","KhoaNghiaVu","MaHoaDon","MaChiNhanh","MaNhanVien","LoaiGiaoDich","SoTienGiaoDich",
     "PhuongThucThanhToan","TrangThaiTien","TrangThaiNghiepVu","ThoiGianKhoiTao","ThoiGianCapNhat")
    VALUES (pg_temp.cp_uuid(34),'CP-BLOCK:NEW','CP-BLOCK','CN01','NV018','NHAN_TIEN_BAN',20000,
       'TIEN_MAT','CHUA_THUC_HIEN','CHUA_XU_LY',statement_timestamp(),statement_timestamp())$q$,'55000','bù trừ');

CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-HOLD','NV003',pg_temp.cp_uuid(6),pg_temp.cp_uuid(16),
    20000,'Không thể bán','{"tham_chieu":"FIXTURE-PARTIAL"}',NULL,NULL);
CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-HOLD',pg_temp.cp_uuid(16),'NV003',
    'CHUA_XAC_DINH',7000,clock_timestamp(),'{"tham_chieu":"FIXTURE-PARTIAL-7000"}');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_ghi_nhan_hoan_tien_bu_tru('CP-HOLD',pg_temp.cp_uuid(16),'NV003','THAT_BAI',0,NULL,'{"tham_chieu":"XF"}')$q$,'55000','thực hoàn dương');
SELECT pg_temp.expect_cp_error($q$CALL public.sp_khoi_tao_hoan_tien_bu_tru('CP-HOLD','NV003',pg_temp.cp_uuid(6),pg_temp.cp_uuid(26),20000,'Không thể bán','{"tham_chieu":"XF"}',NULL,NULL)$q$,'55000','đã có lượt');

INSERT INTO compensation_checks VALUES
('Actual amount and origin preserved; no fabricated receipt success', (
    SELECT ds."SoTienGiaoDich"=12000 AND g."SoTienGiaoDich"=20000 AND g."TrangThaiTien"='CHUA_XAC_DINH'
      AND ds."TrangThaiNghiepVu"='DA_GIAI_QUYET' AND g."TrangThaiNghiepVu"='DA_GIAI_QUYET'
      AND g."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_nhan' = '12000'::jsonb
      AND ds."BangChungDoiSoat" -> 0 -> 'su_kien_nhan' = g."BangChungDoiSoat" -> -1
      AND (SELECT count(*) FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong"='CP-LECH' AND "LoaiHanhDong"='HOAN_TAT_HOAN_BU_TRU')=1
    FROM public."DOI_SOAT_GIAO_DICH" AS ds JOIN public."DOI_SOAT_GIAO_DICH" AS g ON g."MaDoiSoat"=ds."MaDoiSoatGoc"
    WHERE ds."MaYeuCau"=pg_temp.cp_uuid(12))),
('Only manager-confirmed no-refund opened retry; failed history retained', (
    SELECT count(*)=2 AND count(*) FILTER (WHERE "TrangThaiTien"='THAT_BAI' AND jsonb_array_length("BangChungDoiSoat")=3)=1
       AND count(*) FILTER (WHERE "TrangThaiTien"='DA_THUC_HIEN' AND "TrangThaiNghiepVu"='DA_GIAI_QUYET')=1
    FROM public."DOI_SOAT_GIAO_DICH" WHERE "LoaiGiaoDich"='HOAN_TIEN_KHAC_PHUC' AND "MaHoaDon"='CP-FAIL')),
('Original invoices, stock, sales ledger, revenue and points unchanged', (
    SELECT s.stock IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaLanNhan") FROM public."TON_KHO" AS t)
       AND s.ledger IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(b) ORDER BY "MaBienDong") FROM public."BIEN_DONG_KHO" AS b)
       AND s.payment IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(p) ORDER BY "MaThanhToan") FROM public."THANH_TOAN" AS p)
       AND s.points IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(l) ORDER BY "MaLichSuDiem") FROM public."LICH_SU_DIEM" AS l)
       AND s.members IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(k) ORDER BY "MaKhachHang") FROM public."KHACH_HANG" AS k)
       AND s.invoices IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(h) ORDER BY "MaHoaDon") FROM public."HOA_DON" AS h)
       AND s.allocations IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(pb) ORDER BY "MaChiTietHoaDon","MaLanNhan") FROM public."PHAN_BO_BAN_HANG" AS pb)
       AND s.revenue IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(v) ORDER BY "MaChiNhanh","Thang") FROM public.v_doanh_thu_chi_nhanh AS v)
    FROM compensation_snapshot AS s)),
('Migration 011, 35 tables, invoker, no PUBLIC', (
    SELECT count(*)=3 AND bool_and(p.prokind='p' AND NOT p.prosecdef AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) WHERE grantee=0))
       AND (SELECT count(*) FROM pg_tables WHERE schemaname='public')=35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version=11)
    FROM pg_proc AS p WHERE p.oid IN (
        'public.sp_khoi_tao_hoan_tien_bu_tru(text,text,uuid,uuid,numeric,text,jsonb)'::regprocedure,
        'public.sp_ghi_nhan_hoan_tien_bu_tru(text,uuid,text,text,numeric,timestamptz,jsonb)'::regprocedure,
        'public.sp_hoan_tat_hoan_tien_bu_tru(text,uuid,text)'::regprocedure)));
TABLE compensation_checks;
\echo OK - sale compensation, rollback, direct-write guards and duplicate checks
\endif
\endif
