-- PostgreSQL 17, database thử riêng đã nạp seed. Mặc định hoàn tác fixture.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_receipt_test(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_receipt_test.';
    END IF;
END $$;

\if :{?receipt_race_verify}
DO $$
BEGIN
    IF (SELECT "TrangThai" FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" = 'RC-RACE')
          IS DISTINCT FROM 'HOAN_TAT'
       OR (SELECT count(*) FROM public."TON_KHO" WHERE "MaChiTietChuyen" = 20606) <> 1
       OR (SELECT sum(b."SoLuongBienDong") FROM public."BIEN_DONG_KHO" AS b
           JOIN public."TON_KHO" AS t USING ("MaLanNhan")
           WHERE t."MaChiTietChuyen" = 20606) IS DISTINCT FROM 2::bigint
       OR (SELECT count(*) FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'RC-RACE'
           AND "LoaiHanhDong" = 'XAC_NHAN_NHAN_CHUYEN') <> 1 THEN
        RAISE EXCEPTION 'Sai kết quả hai phiên nhận cùng phiếu.';
    END IF;
END $$;
\echo OK - concurrent receipt applied exactly once
\else

BEGIN ISOLATION LEVEL READ COMMITTED;
SET LOCAL statement_timeout = '25s';

INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
VALUES ('HH086','RC-A',NULL), ('HH087','RC-B',current_date + 30);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('RC-SEED','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (20601,'RC-SEED','HH086','RC-A',2,1000),
       (20602,'RC-SEED','HH086','RC-A',30,1000),
       (20603,'RC-SEED','HH087','RC-B',20,1000);
CALL public.sp_xac_nhan_nhap_hang('RC-SEED','NV008');

INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","ThoiGianLap","TrangThai")
SELECT id,'KH01','KH02','NV008',clock_timestamp(),'DA_LAP'
FROM (VALUES ('RC-FULL'),('RC-MIX'),('RC-RACE')) AS v(id);
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau")
VALUES (20601,'RC-FULL','HH086','RC-A',3), (20602,'RC-FULL','HH087','RC-B',2),
       (20603,'RC-MIX','HH086','RC-A',4), (20604,'RC-MIX','HH087','RC-B',2),
       (20605,'RC-MIX','HH086','RC-A',3), (20606,'RC-RACE','HH086','RC-A',2);
CALL public.sp_xac_nhan_xuat_chuyen('RC-FULL','NV008');
CALL public.sp_xac_nhan_xuat_chuyen('RC-MIX','NV008');
CALL public.sp_xac_nhan_xuat_chuyen('RC-RACE','NV008');

\if :{?receipt_race_setup}
CALL public.sp_nhan_chuyen_kho('RC-RACE','NV010','KIEM_DEM','{"20606":2}');
COMMIT;
\echo OK - race fixture committed
\else

CREATE TEMP TABLE receipt_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));
CREATE TEMP VIEW receipt_latest AS
SELECT DISTINCT ON (k."MaChiTietChuyen")
       d."MaPhieuChuyen", k."MaChiTietChuyen", k."MaLanKiemDem"
FROM public."KIEM_DEM_CHUYEN_KHO" AS k
JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
WHERE d."MaPhieuChuyen" LIKE 'RC-%'
ORDER BY k."MaChiTietChuyen", k."ThoiGianKiemDem" DESC, k."MaLanKiemDem" DESC;

CREATE FUNCTION pg_temp.expect_error(sql text, state text, fragment text DEFAULT '')
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Lệnh đáng lẽ bị từ chối: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state OR strpos(SQLERRM, fragment) = 0 AND fragment <> '' THEN
        RAISE;
    END IF;
END $$;

INSERT INTO receipt_checks VALUES
('006, 35 tables, invoker, no PUBLIC', (
    SELECT NOT p.prosecdef AND p.prokind = 'p'
       AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl, acldefault('f',p.proowner))) WHERE grantee = 0)
       AND (SELECT count(*) FROM pg_tables WHERE schemaname = 'public') = 35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version = 6)
    FROM pg_proc AS p WHERE p.oid = 'public.sp_nhan_chuyen_kho(text,text,text,jsonb,jsonb)'::regprocedure
));

SELECT pg_temp.expect_error($q$CALL public.sp_nhan_chuyen_kho('RC-FULL','NV008','KIEM_DEM','{"20601":3,"20602":2}')$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_nhan_chuyen_kho('RC-FULL','NV004','KIEM_DEM','{"20601":3,"20602":2}')$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_nhan_chuyen_kho('RC-FULL','NV010','KIEM_DEM','{"20601":3}')$q$,'22023');
INSERT INTO receipt_checks VALUES ('Failed partial count is atomic', NOT EXISTS (SELECT 1 FROM receipt_latest));
CALL public.sp_nhan_chuyen_kho('RC-FULL','NV010','KIEM_DEM','{"20601":3,"20602":2}');
CALL public.sp_nhan_chuyen_kho('RC-MIX','NV010','KIEM_DEM','{"20603":2,"20604":0,"20605":4}');

INSERT INTO receipt_checks VALUES ('Counts and discrepancy do not affect destination stock', (
    SELECT count(*) = 5
       AND NOT EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaKho" = 'KH02' AND "MaLo" LIKE 'RC-%')
       AND (SELECT "TrangThai" FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" = 'RC-MIX') = 'CHO_XU_LY_CHENH_LECH'
    FROM receipt_latest
));

SELECT jsonb_object_agg("MaChiTietChuyen","MaLanKiemDem") AS full_ids FROM receipt_latest
WHERE "MaPhieuChuyen" = 'RC-FULL' \gset
SAVEPOINT before_confirmation;
CALL public.sp_nhan_chuyen_kho('RC-FULL','NV010','XAC_NHAN', :'full_ids');
INSERT INTO receipt_checks VALUES ('Receipt visible before rollback', (
    SELECT count(*) = 2 FROM public."TON_KHO" WHERE "MaChiTietChuyen" IN (20601,20602)
));
ROLLBACK TO before_confirmation;
INSERT INTO receipt_checks VALUES ('Rollback undoes entire receipt', (
    SELECT NOT EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaChiTietChuyen" IN (20601,20602))
       AND NOT EXISTS (SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" WHERE "MaChiTietChuyen" IN (20601,20602)
                       AND num_nonnulls("SoLuongThucNhan","MaLanKiemDemChot") > 0)
       AND NOT EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'RC-FULL'
                       AND "LoaiHanhDong" = 'XAC_NHAN_NHAN_CHUYEN')
));
CALL public.sp_nhan_chuyen_kho('RC-FULL','NV010','XAC_NHAN', :'full_ids');
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L)',
    'RC-FULL','NV010','XAC_NHAN', :'full_ids'), 'P0001', 'đã nhận');

SELECT jsonb_object_agg("MaChiTietChuyen","MaLanKiemDem") AS mix_old_ids FROM receipt_latest
WHERE "MaPhieuChuyen" = 'RC-MIX' \gset
\set loss '{"20603":{"that_thoat":2,"ly_do":"Thiếu sau đối chiếu"},"20604":{"that_thoat":2,"ly_do":"Thiếu toàn bộ dòng"}}'
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV010','XAC_NHAN', :'mix_old_ids', :'loss'), '42501');
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV003','XAC_NHAN', :'mix_old_ids', :'loss'), '42501');
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV004','XAC_NHAN', :'mix_old_ids', :'loss'), 'P0001', 'nhận thừa');
INSERT INTO receipt_checks VALUES ('Overage rolls back earlier line resolutions', NOT EXISTS (
    SELECT 1 FROM public."CHENH_LECH_CHUYEN_KHO" WHERE "MaChiTietChuyen" BETWEEN 20603 AND 20605
      AND ("TrangThaiXuLy" <> 'CHO_XU_LY' OR "SoLuongThatThoat" <> 0)
));
CALL public.sp_nhan_chuyen_kho('RC-MIX','NV010','KIEM_DEM','{"20603":2,"20604":0,"20605":2}');
SELECT jsonb_object_agg("MaChiTietChuyen","MaLanKiemDem") AS mix_recount_ids FROM receipt_latest
WHERE "MaPhieuChuyen" = 'RC-MIX' \gset
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV004','XAC_NHAN', :'mix_recount_ids', :'loss'), 'P0001', 'nhận thừa');
CALL public.sp_nhan_chuyen_kho('RC-MIX','NV010','KIEM_DEM','{"20603":2,"20604":0,"20605":3}');
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV004','XAC_NHAN', :'mix_old_ids', :'loss'), 'P0001', 'mới nhất');
SELECT jsonb_object_agg("MaChiTietChuyen","MaLanKiemDem") AS mix_ids FROM receipt_latest
WHERE "MaPhieuChuyen" = 'RC-MIX' \gset
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV004','XAC_NHAN', :'mix_ids', '{"20603":{"that_thoat":1,"ly_do":"Sai"}}'), 'P0001', 'thất thoát');
SELECT pg_temp.expect_error(format('CALL public.sp_nhan_chuyen_kho(%L,%L,%L,%L,%L)',
    'RC-MIX','NV004','XAC_NHAN', :'mix_ids', '{"20603":{"that_thoat":2,"ly_do":" "}}'), 'P0001', 'lý do');
CALL public.sp_nhan_chuyen_kho('RC-MIX','NV004','XAC_NHAN', :'mix_ids', :'loss');
CALL public.sp_xac_nhan_xuat_chuyen('RC-MIX','NV008');

INSERT INTO receipt_checks VALUES
('Three counts preserved and chosen count matches final quantity', (
    SELECT count(*) = 3 AND bool_and(k."SoLuongKiemDem" = d."SoLuongThucNhan")
      AND (SELECT count(*) FROM public."KIEM_DEM_CHUYEN_KHO" WHERE "MaChiTietChuyen" BETWEEN 20603 AND 20605) = 9
    FROM public."CHI_TIET_CHUYEN_KHO" AS d
    JOIN public."KIEM_DEM_CHUYEN_KHO" AS k ON k."MaLanKiemDem" = d."MaLanKiemDemChot"
    WHERE d."MaPhieuChuyen" = 'RC-MIX'
)),
('Shortage and reconciled overage recorded by destination manager', (
    SELECT count(*) = 3 AND sum(c."SoLuongThatThoat") = 4
       AND bool_and(c."SoLuongThatThoat" + d."SoLuongThucNhan" = d."SoLuongThucGui"
                    AND c."MaNVXuLy" = 'NV004' AND c."TrangThaiXuLy" = 'DA_XU_LY'
                    AND (c."SoLuongThatThoat" = 0 OR c."LyDoChenhLech" IS NOT NULL))
    FROM public."CHENH_LECH_CHUYEN_KHO" AS c JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
    WHERE d."MaPhieuChuyen" = 'RC-MIX'
)),
('Full shortage creates no receipt; four positive lines preserve lots and FIFO time', (
    SELECT count(*) = 4 AND sum(t."SoLuongNhan") = 10
       AND bool_and(t."MaKho" = p."MaKhoDich" AND p."TrangThai" = 'HOAN_TAT'
                    AND t."ThoiGianNhan" = p."ThoiGianNhan" AND t."SoLuongTon" = d."SoLuongThucNhan"
                    AND (t."MaHangHoa", t."MaLo") = (d."MaHangHoa", d."MaLo"))
       AND NOT EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaChiTietChuyen" = 20604)
    FROM public."TON_KHO" AS t JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
    JOIN public."PHIEU_CHUYEN_KHO" AS p USING ("MaPhieuChuyen")
    WHERE p."MaPhieuChuyen" IN ('RC-FULL','RC-MIX')
)),
('Source stock decremented once, allocations and signed ledger reconcile', (
    SELECT (SELECT sum("SoLuongTon") FROM public."TON_KHO" WHERE "MaKho" = 'KH01' AND "MaLo" LIKE 'RC-%') = 36
       AND (SELECT count(*) FROM public."PHAN_BO_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 20601) = 2
       AND NOT EXISTS (
           SELECT 1 FROM public."TON_KHO" AS t LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaLanNhan")
           WHERE t."MaLo" LIKE 'RC-%' GROUP BY t."MaLanNhan"
           HAVING sum(b."SoLuongBienDong") IS DISTINCT FROM t."SoLuongTon"::bigint)
       AND (SELECT count(*) FROM public."BIEN_DONG_KHO" AS b JOIN public."TON_KHO" AS t USING ("MaLanNhan")
            WHERE t."MaLo" LIKE 'RC-%' AND b."LoaiBienDong" = 'NHAN_CHUYEN') = 4
));

INSERT INTO public."PHIEU_XUAT" ("MaPhieuXuat","MaKho","MaNhanVien","ThoiGianLap","TrangThai","LyDoXuat")
VALUES ('RC-OUT','KH02','NV010',clock_timestamp(),'DA_LAP','Fixture xuất sau nhận');
INSERT INTO public."CHI_TIET_PHIEU_XUAT" ("MaChiTietXuat","MaPhieuXuat","MaHangHoa","MaLo","SoLuongXuat")
VALUES (20601,'RC-OUT','HH086','RC-A',1);
CALL public.sp_xac_nhan_xuat_kho('RC-OUT','NV010','XUAT_KHAC');
INSERT INTO receipt_checks VALUES ('P02 consumes oldest completed destination receipt', (
    SELECT count(*) = 1 AND bool_and(pb."SoLuongPhanBo" = 1 AND t."MaChiTietChuyen" = 20601 AND t."SoLuongTon" = 2)
    FROM public."PHAN_BO_XUAT_KHO" AS pb JOIN public."TON_KHO" AS t USING ("MaLanNhan")
    WHERE pb."MaChiTietXuat" = 20601
));

TABLE receipt_checks;
ROLLBACK;

BEGIN ISOLATION LEVEL REPEATABLE READ;
CREATE FUNCTION pg_temp.expect_read_committed() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    CALL public.sp_nhan_chuyen_kho('RC-FULL','NV010','KIEM_DEM','{}');
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Procedure accepted REPEATABLE READ';
EXCEPTION WHEN SQLSTATE '25000' THEN NULL;
END $$;
SELECT pg_temp.expect_read_committed();
ROLLBACK;
\echo OK - authorization, bad input, stale and duplicate confirmation, isolation and rollback
\endif
\endif
