\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    v_count bigint;
    v_price numeric;
BEGIN
    IF current_database() <> 'multi_branch_retail_audit_final_test' THEN
        RAISE EXCEPTION 'Wrong test database';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public."NHAT_KY_HE_THONG";

    SELECT "GiaBan" INTO STRICT v_price
    FROM public."HANG_HOA"
    WHERE "MaHangHoa" = 'HH001';

    -- TEST 1: UPDATE
    UPDATE public."HANG_HOA"
    SET "GiaBan" = "GiaBan" + 1000
    WHERE "MaHangHoa" = 'HH001';

    IF NOT EXISTS (
        SELECT 1
        FROM public."NHAT_KY_HE_THONG"
        WHERE "LoaiDoiTuong" = 'HANG_HOA'
          AND "MaDoiTuong" = 'HH001'
          AND "LoaiHanhDong" = 'UPDATE'
          AND ("DuLieuTruoc"->>'GiaBan')::numeric = v_price
          AND ("DuLieuSau"->>'GiaBan')::numeric = v_price + 1000
    ) THEN
        RAISE EXCEPTION 'FAIL: UPDATE audit';
    END IF;

    RAISE NOTICE 'PASS 1: UPDATE audit';

    -- TEST 2: No-op UPDATE
    UPDATE public."HANG_HOA"
    SET "GiaBan" = "GiaBan"
    WHERE "MaHangHoa" = 'HH001';

    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG")
       <> v_count + 1 THEN
        RAISE EXCEPTION 'FAIL: No-op UPDATE';
    END IF;

    RAISE NOTICE 'PASS 2: No-op UPDATE';

    -- TEST 3: Password change
    UPDATE public."TAI_KHOAN"
    SET "MatKhauHash" = public.crypt(
        'AuditTestOnly2026',
        public.gen_salt('bf', 12)
    )
    WHERE "MaNhanVien" = 'NV001';

    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG")
       <> v_count + 2 THEN
        RAISE EXCEPTION 'FAIL: Password audit missing';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public."NHAT_KY_HE_THONG"
        WHERE "DuLieuTruoc" ? 'MatKhauHash'
           OR "DuLieuSau" ? 'MatKhauHash'
    ) THEN
        RAISE EXCEPTION 'FAIL: Password exposed';
    END IF;

    RAISE NOTICE 'PASS 3: Password audit without hash';

    -- TEST 4: INSERT and DELETE
    INSERT INTO public."VAI_TRO" (
        "MaVaiTro", "TenVaiTro", "MoTa"
    )
    VALUES (
        'VTTEST', 'AUDIT_TEST_ROLE', 'Temporary test'
    );

    DELETE FROM public."VAI_TRO"
    WHERE "MaVaiTro" = 'VTTEST';

    IF (SELECT COUNT(*)
        FROM public."NHAT_KY_HE_THONG"
        WHERE "LoaiDoiTuong" = 'VAI_TRO'
          AND "MaDoiTuong" = 'VTTEST'
          AND (
              ("LoaiHanhDong" = 'INSERT'
               AND "DuLieuTruoc" IS NULL
               AND "DuLieuSau" IS NOT NULL)
              OR
              ("LoaiHanhDong" = 'DELETE'
               AND "DuLieuTruoc" IS NOT NULL
               AND "DuLieuSau" IS NULL)
          )
    ) <> 2 THEN
        RAISE EXCEPTION 'FAIL: INSERT/DELETE audit';
    END IF;

    RAISE NOTICE 'PASS 4: INSERT and DELETE audit';

    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG")
       <> v_count + 4 THEN
        RAISE EXCEPTION 'FAIL: Unexpected audit count';
    END IF;

    RAISE NOTICE 'PASS 5: Exact audit count';
END;
$$;

ROLLBACK;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG") <> 140
       OR EXISTS (
           SELECT 1 FROM public."VAI_TRO"
           WHERE "MaVaiTro" = 'VTTEST'
       ) THEN
        RAISE EXCEPTION 'FAIL: Rollback validation';
    END IF;

    RAISE NOTICE 'PASS 6: Rollback validation';
END;
$$;
