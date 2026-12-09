-- 20C-03A | psql, database thử riêng đã migration và nạp seed cơ bản.
\set ON_ERROR_STOP on

DO $$
BEGIN
    IF current_database() = 'multi_branch_retail' THEN
        RAISE EXCEPTION 'inventory_procedure_validation.sql requires a dedicated test database';
    END IF;
END $$;

\if :{?inventory_race_setup}
-- Chế độ này commit fixture để các phiên thật cùng nhìn thấy nó.
BEGIN;
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_inventory_race_test(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Use the disposable multi_branch_retail_inventory_race_test database';
    END IF;
END $$;

INSERT INTO public."LO_HANG" ("MaHangHoa", "MaLo", "HanSuDung")
SELECT v.item, v.lot, (clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + v.days
FROM (VALUES ('HH003','IP-RACE-LOT',30), ('HH004','IP-RACE-LATE',30), ('HH004','IP-RACE-NEAR',10))
     AS v(item,lot,days);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('IP-RACE-SEED','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP'),
       ('IP-RACE-PHANTOM','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (9851,'IP-RACE-SEED','HH003','IP-RACE-LOT',5,1000),
       (9852,'IP-RACE-SEED','HH004','IP-RACE-LATE',4,1000),
       (9853,'IP-RACE-PHANTOM','HH004','IP-RACE-NEAR',5,1000);
CALL public.sp_xac_nhan_nhap_hang('IP-RACE-SEED','NV008');

INSERT INTO public."PHIEU_XUAT" ("MaPhieuXuat","MaKho","MaNhanVien","ThoiGianLap","TrangThai","LyDoXuat")
VALUES ('IP-RACE-OUT','KH01','NV008',clock_timestamp(),'DA_LAP','Fixture manual stock removal');
INSERT INTO public."CHI_TIET_PHIEU_XUAT" ("MaChiTietXuat","MaPhieuXuat","MaHangHoa","MaLo","SoLuongXuat")
VALUES (9851,'IP-RACE-OUT','HH003','IP-RACE-LOT',4);
INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","ThoiGianLap","TrangThai")
VALUES ('IP-RACE-TRANSFER','KH01','KH02','NV008',clock_timestamp(),'DA_LAP'),
       ('IP-RACE-FEFO','KH01','KH02','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau")
VALUES (9851,'IP-RACE-TRANSFER','HH003','IP-RACE-LOT',3), (9852,'IP-RACE-FEFO','HH004','IP-RACE-LATE',2);
COMMIT;

\elif :{?inventory_race_verify}

DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_inventory_race_test(_[a-z0-9]+)?$'
       OR (SELECT "TrangThai" FROM public."PHIEU_XUAT" WHERE "MaPhieuXuat" = 'IP-RACE-OUT') IS DISTINCT FROM 'HOAN_TAT'
       OR (SELECT "TrangThai" FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" = 'IP-RACE-TRANSFER') IS DISTINCT FROM 'DA_LAP'
       OR EXISTS (SELECT 1 FROM public."PHAN_BO_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9851)
       OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9851) IS DISTINCT FROM 1
       OR (SELECT "TrangThai" FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" = 'IP-RACE-FEFO') IS DISTINCT FROM 'DANG_VAN_CHUYEN'
       OR (SELECT "MaLo" FROM public."CHI_TIET_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9852) IS DISTINCT FROM 'IP-RACE-NEAR'
       OR (SELECT count(*) FROM public."LICH_SU_DOI_LO_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9852) <> 1
       OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9852) IS DISTINCT FROM 4
       OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9853) IS DISTINCT FROM 3
       OR EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaKho" = 'KH02' AND "MaLo" LIKE 'IP-RACE-%')
       OR EXISTS (
           SELECT 1 FROM public."TON_KHO" AS t
           LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaLanNhan")
           WHERE t."MaLo" LIKE 'IP-RACE-%'
           GROUP BY t."MaLanNhan" HAVING sum(b."SoLuongBienDong") IS DISTINCT FROM t."SoLuongTon"::bigint
       )
    THEN
        RAISE EXCEPTION 'Concurrent inventory verification failed';
    END IF;
END $$;
\echo inventory concurrency: final stock and ledger match

\else

BEGIN ISOLATION LEVEL READ COMMITTED;
SET LOCAL statement_timeout = '25s';
CREATE TEMP TABLE inventory_checks (
    test_case text PRIMARY KEY,
    passed boolean CONSTRAINT inventory_expected_result CHECK (passed IS TRUE)
);
INSERT INTO inventory_checks VALUES
    ('005 version recorded', (SELECT count(*) = 1 FROM retail_migration.schema_version
                              WHERE version = 5 AND name = '005_add_inventory_procedures.psql')),
    ('All procedures are invoker, fixed path and no PUBLIC execution', (
        SELECT count(*) = 3 AND bool_and(p.prokind = 'p' AND NOT p.prosecdef
            AND COALESCE(p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp'], false)
            AND NOT EXISTS (
                SELECT 1 FROM aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) AS acl
                WHERE acl.grantee = 0
            ))
        FROM pg_proc AS p WHERE p.oid IN (
            'public.sp_xac_nhan_nhap_hang(text,text)'::regprocedure,
            'public.sp_xac_nhan_xuat_kho(text,text,text)'::regprocedure,
            'public.sp_xac_nhan_xuat_chuyen(text,text,jsonb)'::regprocedure)));

INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
SELECT v.item,v.lot,(clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + v.days
FROM (VALUES ('HH001','IP-NEAR',10), ('HH001','IP-LATE',30), ('HH001','IP-TODAY',0),
             ('HH001','IP-BAD',NULL), ('HH086','IP-FIFO-A',NULL), ('HH086','IP-FIFO-B',NULL),
             ('HH086','IP-FIFO-C',NULL)) AS v(item,lot,days);

INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
SELECT v.id,'KH01','NCC01','NV008',clock_timestamp() + v.delay,'DA_LAP'
FROM (VALUES ('IP-RECV',interval '0'),('IP-RECV-LATER',interval '0'),('IP-EMPTY',interval '0'),
             ('IP-BAD-RECV',interval '0'),('IP-RECV-ROLLBACK',interval '1 day')) AS v(id,delay);
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (9801,'IP-RECV','HH001','IP-NEAR',3,1000), (9802,'IP-RECV','HH001','IP-NEAR',4,1000),
       (9803,'IP-RECV','HH001','IP-LATE',8,1000), (9804,'IP-RECV','HH001','IP-TODAY',2,1000),
       (9805,'IP-RECV','HH086','IP-FIFO-A',2,1000), (9806,'IP-RECV','HH086','IP-FIFO-B',4,1000),
       (9807,'IP-RECV-LATER','HH001','IP-NEAR',2,1000), (9808,'IP-RECV-LATER','HH086','IP-FIFO-C',2,1000),
       (9809,'IP-BAD-RECV','HH001','IP-BAD',1,1000), (9810,'IP-RECV-ROLLBACK','HH001','IP-LATE',2,1000);

DO $$
BEGIN
    BEGIN
        INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
        VALUES (9811,'IP-BAD-RECV','HH001','IP-FIFO-A',1,1000);
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Composite lot FK accepted a lot of another product';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        CALL public.sp_xac_nhan_nhap_hang('IP-RECV','NV010');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Cross-branch actor was allowed';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        CALL public.sp_xac_nhan_nhap_hang('IP-EMPTY','NV008');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Empty receipt was accepted';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Phiếu nhập chưa có chi tiết%' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.sp_xac_nhan_nhap_hang('IP-BAD-RECV','NV008');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Receipt with missing expiry was accepted';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Hàng hóa, mã lô hoặc hạn sử dụng%' THEN RAISE; END IF;
    END;
    -- The header check fails after stock and movement writes inside P01.
    BEGIN
        CALL public.sp_xac_nhan_nhap_hang('IP-RECV-ROLLBACK','NV008');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Future-dated receipt was accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
END $$;

CALL public.sp_xac_nhan_nhap_hang('IP-RECV','NV008');
CALL public.sp_xac_nhan_nhap_hang('IP-RECV','NV008');
CALL public.sp_xac_nhan_nhap_hang('IP-RECV-LATER','NV008');

INSERT INTO inventory_checks VALUES
    ('P01 malformed lot, missing detail, actor scope and atomic header failure', (
        SELECT count(*) = 3 AND bool_and("TrangThai" = 'DA_LAP' AND "ThoiGianXacNhan" IS NULL)
        FROM public."PHIEU_NHAP" WHERE "MaPhieuNhap" IN ('IP-EMPTY','IP-BAD-RECV','IP-RECV-ROLLBACK')
    ) AND NOT EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaChiTietNhap" IN (9809,9810))),
    ('P01 multi-line receipts and retry', (
        SELECT count(*) = 8 AND sum("SoLuongTon") = 27
        FROM public."TON_KHO" WHERE "MaChiTietNhap" BETWEEN 9801 AND 9808
    ) AND (SELECT count(*) FROM public."NHAT_KY_HE_THONG"
           WHERE "MaDoiTuong" = 'IP-RECV' AND "LoaiHanhDong" = 'XAC_NHAN_NHAP') = 1),
    ('P01 expired lot is physical stock only', (
        SELECT "SoLuongTon" = 2 FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9804
    ) AND public.fn_ton_co_the_ban('CN01','HH001') = 17);

INSERT INTO public."PHIEU_XUAT" ("MaPhieuXuat","MaKho","MaNhanVien","ThoiGianLap","TrangThai","LyDoXuat")
SELECT v.id, 'KH01','NV008',clock_timestamp(),'DA_LAP','Fixture stock removal'
FROM (VALUES ('IP-OUT'),('IP-DISPOSE'),('IP-ZERO'),('IP-OUT-ROLLBACK'),('IP-DISPOSE-EARLY')) AS v(id);
INSERT INTO public."CHI_TIET_PHIEU_XUAT" ("MaChiTietXuat","MaPhieuXuat","MaHangHoa","MaLo","SoLuongXuat")
VALUES (9801,'IP-OUT','HH001','IP-LATE',2), (9802,'IP-DISPOSE','HH001','IP-TODAY',2),
       (9803,'IP-ZERO','HH001','IP-TODAY',1), (9804,'IP-OUT-ROLLBACK','HH001','IP-LATE',1),
       (9805,'IP-OUT-ROLLBACK','HH001','IP-NEAR',100), (9806,'IP-DISPOSE-EARLY','HH001','IP-LATE',1);

DO $$
BEGIN
    BEGIN
        CALL public.sp_xac_nhan_xuat_kho('IP-DISPOSE-EARLY','NV008','HUY_HET_HAN');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'In-date lot was accepted for expired disposal';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Lô không phù hợp%' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.sp_xac_nhan_xuat_kho('IP-OUT','NV008','BAN_HANG');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Manual removal accepted a sale purpose';
    EXCEPTION WHEN invalid_parameter_value THEN NULL;
    END;
END $$;

CALL public.sp_xac_nhan_xuat_kho('IP-OUT','NV008','XUAT_KHAC');
CALL public.sp_xac_nhan_xuat_kho('IP-OUT','NV008','XUAT_KHAC');
CALL public.sp_xac_nhan_xuat_kho('IP-DISPOSE','NV008','HUY_HET_HAN');

DO $$
BEGIN
    BEGIN
        CALL public.sp_xac_nhan_xuat_kho('IP-ZERO','NV008','HUY_HET_HAN');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Zero physical stock was consumed';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Không đủ tồn%' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.sp_xac_nhan_xuat_kho('IP-OUT-ROLLBACK','NV008','XUAT_KHAC');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'Overdraft was accepted';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Không đủ tồn%' THEN RAISE; END IF;
    END;
END $$;
INSERT INTO inventory_checks VALUES
    ('P02 correct withdrawal, expired disposal and retry', (
        SELECT count(*) = 2 AND sum("SoLuongPhanBo") = 4
        FROM public."PHAN_BO_XUAT_KHO" WHERE "MaChiTietXuat" IN (9801,9802)
    ) AND (SELECT "SoLuongTon" = 0 FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9804)
      AND (SELECT "LyDoXuat" = 'HUY_HET_HAN: Fixture stock removal'
           FROM public."PHIEU_XUAT" WHERE "MaPhieuXuat" = 'IP-DISPOSE')),
    ('P02 rejects zero, in-date expiry disposal and rolls back prior line on overdraft', (
        SELECT count(*) = 3 AND bool_and("TrangThai" = 'DA_LAP' AND "ThoiGianXacNhan" IS NULL)
        FROM public."PHIEU_XUAT" WHERE "MaPhieuXuat" IN ('IP-ZERO','IP-OUT-ROLLBACK','IP-DISPOSE-EARLY')
    ) AND NOT EXISTS (SELECT 1 FROM public."PHAN_BO_XUAT_KHO" WHERE "MaChiTietXuat" BETWEEN 9803 AND 9806)
      AND (SELECT "SoLuongTon" = 6 FROM public."TON_KHO" WHERE "MaChiTietNhap" = 9803));

INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","ThoiGianLap","TrangThai")
SELECT v.id,'KH01','KH02','NV008',clock_timestamp(),'DA_LAP'
FROM (VALUES ('IP-MOVE'),('IP-MOVE-FAIL'),('IP-MOVE-SPLIT'),('IP-FIFO-FAIL')) AS v(id);
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau")
VALUES (9801,'IP-MOVE','HH001','IP-LATE',4), (9802,'IP-MOVE','HH086','IP-FIFO-B',1),
       (9803,'IP-MOVE','HH086','IP-FIFO-A',2), (9804,'IP-MOVE-FAIL','HH001','IP-NEAR',1),
       (9805,'IP-MOVE-SPLIT','HH001','IP-LATE',2), (9806,'IP-MOVE-SPLIT','HH001','IP-NEAR',5),
       (9807,'IP-FIFO-FAIL','HH086','IP-FIFO-C',1);

DO $$
BEGIN
    BEGIN
        CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE-FAIL','NV008','{"9804":"IP-LATE"}');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'FEFO accepted a later lot';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Không đủ tồn FEFO/FIFO%' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.sp_xac_nhan_xuat_chuyen('IP-FIFO-FAIL','NV008');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'FIFO accepted a later receipt for a non-expiring product';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Không đủ tồn FEFO/FIFO%' THEN RAISE; END IF;
    END;
    BEGIN
        CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE','NV008','{"999999":"IP-NEAR"}');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'An adjustment for another line was accepted';
    EXCEPTION WHEN invalid_parameter_value THEN NULL;
    END;
END $$;

CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE','NV008','{"9801":"IP-NEAR"}');
CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE','NV008','{"9801":"IP-NEAR"}');
DO $$
BEGIN
    BEGIN
        CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE','NV008','{"9801":"IP-LATE"}');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'A sent lot could be changed';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Phiếu đã xuất chuyển%' THEN RAISE; END IF;
    END;
END $$;
CALL public.sp_xac_nhan_xuat_chuyen('IP-MOVE-SPLIT','NV008');

-- Mô phỏng một lần nhận bị ghi trực tiếp quá sớm. Thao tác xuất vẫn phải từ chối.
SAVEPOINT premature_receipt;
INSERT INTO public."TON_KHO"
    ("MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietChuyen")
VALUES ('KH02','HH001','IP-NEAR',clock_timestamp(),4,4,9801);
INSERT INTO public."PHIEU_XUAT" ("MaPhieuXuat","MaKho","MaNhanVien","ThoiGianLap","TrangThai","LyDoXuat")
VALUES ('IP-PREMATURE','KH02','NV010',clock_timestamp(),'DA_LAP','Fixture rejected inbound stock');
INSERT INTO public."CHI_TIET_PHIEU_XUAT" ("MaChiTietXuat","MaPhieuXuat","MaHangHoa","MaLo","SoLuongXuat")
VALUES (9812,'IP-PREMATURE','HH001','IP-NEAR',1);
DO $$
BEGIN
    BEGIN
        CALL public.sp_xac_nhan_xuat_kho('IP-PREMATURE','NV010','XUAT_KHAC');
        RAISE SQLSTATE 'XX000' USING MESSAGE = 'In-transit stock was available for removal';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Không đủ tồn%' THEN RAISE; END IF;
    END;
END $$;
ROLLBACK TO premature_receipt;
INSERT INTO inventory_checks VALUES ('P02 excludes prematurely recorded transfer receipt', true);

INSERT INTO inventory_checks VALUES
    ('P03 failed FEFO/FIFO rolls back lot, history and allocations', (
        SELECT "MaLo" = 'IP-NEAR' AND "SoLuongThucGui" IS NULL
        FROM public."CHI_TIET_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9804
    ) AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DOI_LO_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9804)
      AND NOT EXISTS (SELECT 1 FROM public."PHAN_BO_CHUYEN_KHO" WHERE "MaChiTietChuyen" IN (9804,9807))),
    ('P03 FEFO then FIFO and receipt ID tie-breaker', (
        SELECT array_agg(t."MaChiTietNhap" ORDER BY t."MaLanNhan") = ARRAY[9801,9802]::bigint[]
               AND array_agg(pb."SoLuongPhanBo" ORDER BY t."MaLanNhan") = ARRAY[3,1]
        FROM public."PHAN_BO_CHUYEN_KHO" AS pb JOIN public."TON_KHO" AS t USING ("MaLanNhan")
        WHERE pb."MaChiTietChuyen" = 9801
    ) AND (SELECT t."MaChiTietNhap" = 9805 FROM public."PHAN_BO_CHUYEN_KHO" AS pb
           JOIN public."TON_KHO" AS t USING ("MaLanNhan") WHERE pb."MaChiTietChuyen" = 9803)
      AND (SELECT t."MaChiTietNhap" = 9806 FROM public."PHAN_BO_CHUYEN_KHO" AS pb
           JOIN public."TON_KHO" AS t USING ("MaLanNhan") WHERE pb."MaChiTietChuyen" = 9802)),
    ('P03 split lots, one adjustment, no duplicated dispatch or receipt at destination', (
        SELECT count(*) = 2 AND bool_and("TrangThai" = 'DANG_VAN_CHUYEN'
            AND "ThoiGianNhan" IS NULL AND "MaNVXuat" = 'NV008')
        FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" IN ('IP-MOVE','IP-MOVE-SPLIT')
    ) AND (SELECT count(*) = 1 AND bool_and("MaLoTruoc" = 'IP-LATE' AND "MaLoSau" = 'IP-NEAR')
           FROM public."LICH_SU_DOI_LO_CHUYEN_KHO" WHERE "MaChiTietChuyen" = 9801)
      AND (SELECT count(*) = 5 AND sum("SoLuongThucGui") = 14 FROM public."CHI_TIET_CHUYEN_KHO"
           WHERE "MaPhieuChuyen" IN ('IP-MOVE','IP-MOVE-SPLIT'))
      AND NOT EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaKho" = 'KH02' AND "MaLo" LIKE 'IP-%')),
    ('Stock and signed movements agree per receipt', NOT EXISTS (
        SELECT 1 FROM public."TON_KHO" AS t LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaLanNhan")
        WHERE t."MaLo" LIKE 'IP-%' GROUP BY t."MaLanNhan"
        HAVING sum(b."SoLuongBienDong") IS DISTINCT FROM t."SoLuongTon"::bigint
    ));

SELECT test_case, passed FROM inventory_checks ORDER BY test_case;
ROLLBACK;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM public."PHIEU_NHAP" WHERE "MaPhieuNhap" LIKE 'IP-%')
       OR EXISTS (SELECT 1 FROM public."TON_KHO" WHERE "MaLo" LIKE 'IP-%')
       OR EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" LIKE 'IP-%')
    THEN
        RAISE EXCEPTION 'Fixtures remain after rollback';
    END IF;
END $$;
\echo inventory_procedure_validation complete: assertions passed and fixtures rolled back
\endif
