\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    v_role text := repeat('R', 31) || ':';
    v_permission text := ':' || repeat('Q', 31);
    v_key text;
    v_count bigint;
BEGIN
    IF current_database() <> 'multi_branch_retail_audit_final_test' THEN
        RAISE EXCEPTION 'Wrong test database';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public."NHAT_KY_HE_THONG";

    INSERT INTO public."VAI_TRO"
        ("MaVaiTro", "TenVaiTro", "MoTa")
    VALUES
        (v_role, 'AUDIT_MAX_ROLE', 'Test');

    INSERT INTO public."QUYEN_HAN"
        ("MaQuyen", "TenQuyen", "MoTa")
    VALUES
        (v_permission, 'AUDIT_MAX_PERMISSION', 'Test');

    INSERT INTO public."VAI_TRO_QUYEN"
        ("MaVaiTro", "MaQuyen")
    VALUES
        (v_role, v_permission);

    SELECT "MaDoiTuong" INTO STRICT v_key
    FROM public."NHAT_KY_HE_THONG"
    WHERE "LoaiDoiTuong" = 'VAI_TRO_QUYEN'
      AND "LoaiHanhDong" = 'INSERT'
      AND "DuLieuSau"->>'MaVaiTro' = v_role
      AND "DuLieuSau"->>'MaQuyen' = v_permission;

    IF v_key::jsonb IS DISTINCT FROM
       jsonb_build_array(v_role, v_permission) THEN
        RAISE EXCEPTION 'FAIL: Composite key encoding';
    END IF;

    RAISE NOTICE 'PASS 1: Maximum length composite key';

    IF length(v_key) <= 64 OR length(v_key) > 256 THEN
        RAISE EXCEPTION 'FAIL: Composite key length';
    END IF;

    RAISE NOTICE 'PASS 2: Key length = %', length(v_key);

    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG")
       <> v_count + 3 THEN
        RAISE EXCEPTION 'FAIL: Audit count';
    END IF;

    RAISE NOTICE 'PASS 3: Exact audit count';
END;
$$;

ROLLBACK;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM public."NHAT_KY_HE_THONG") <> 140 THEN
        RAISE EXCEPTION 'FAIL: Rollback';
    END IF;

    RAISE NOTICE 'PASS 4: Rollback';
END;
$$;
