\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    v_count bigint;
BEGIN
    IF current_database() <> 'multi_branch_retail_audit_final_test' THEN
        RAISE EXCEPTION 'Wrong test database';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public."NHAT_KY_HE_THONG";

    INSERT INTO public."QUYEN_HAN"
        ("MaQuyen", "TenQuyen", "MoTa")
    VALUES
        ('QTEST01', 'AUDIT_TEST_01', 'Test'),
        ('QTEST02', 'AUDIT_TEST_02', 'Test');

    INSERT INTO public."VAI_TRO_QUYEN"
        ("MaVaiTro", "MaQuyen")
    VALUES
        ('VT01', 'QTEST01'),
        ('VT01', 'QTEST02');

    IF (
        SELECT COUNT(DISTINCT "MaDoiTuong")
        FROM public."NHAT_KY_HE_THONG"
        WHERE "LoaiDoiTuong" = 'VAI_TRO_QUYEN'
          AND "LoaiHanhDong" = 'INSERT'
          AND "MaDoiTuong" IN (
              '["VT01", "QTEST01"]',
              '["VT01", "QTEST02"]'
          )
    ) <> 2 THEN
        RAISE EXCEPTION 'FAIL: Composite key';
    END IF;

    RAISE NOTICE 'PASS 1: Composite key';

    DELETE FROM public."VAI_TRO_QUYEN"
    WHERE "MaVaiTro" = 'VT01'
      AND "MaQuyen" = 'QTEST01';

    IF NOT EXISTS (
        SELECT 1
        FROM public."NHAT_KY_HE_THONG"
        WHERE "LoaiDoiTuong" = 'VAI_TRO_QUYEN'
          AND "MaDoiTuong" = '["VT01", "QTEST01"]'
          AND "LoaiHanhDong" = 'DELETE'
          AND "DuLieuTruoc"->>'MaQuyen' = 'QTEST01'
          AND "DuLieuSau" IS NULL
    ) THEN
        RAISE EXCEPTION 'FAIL: Composite key DELETE';
    END IF;

    RAISE NOTICE 'PASS 2: Composite key DELETE';

    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG")
       <> v_count + 5 THEN
        RAISE EXCEPTION 'FAIL: Audit count';
    END IF;

    RAISE NOTICE 'PASS 3: Exact audit count';
END;
$$;

ROLLBACK;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG") <> 140
       OR EXISTS (
           SELECT 1 FROM public."QUYEN_HAN"
           WHERE "MaQuyen" IN ('QTEST01', 'QTEST02')
       ) THEN
        RAISE EXCEPTION 'FAIL: Rollback';
    END IF;

    RAISE NOTICE 'PASS 4: Rollback';
END;
$$;
