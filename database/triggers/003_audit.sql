
CREATE OR REPLACE FUNCTION public.fn_ghi_nhat_ky_thay_doi()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_truoc jsonb;
    v_sau jsonb;
    v_doi_tuong jsonb;
    v_ma text;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        v_truoc := to_jsonb(OLD);
    END IF;

    IF TG_OP <> 'DELETE' THEN
        v_sau := to_jsonb(NEW);
    END IF;

    -- Khong ghi nhat ky neu du lieu khong thay doi.
    IF TG_OP = 'UPDATE'
       AND v_truoc IS NOT DISTINCT FROM v_sau THEN
        RETURN NEW;
    END IF;

    -- Loai bo mat khau khoi du lieu audit.
    v_truoc := v_truoc - 'MatKhauHash';
    v_sau := v_sau - 'MatKhauHash';

    v_doi_tuong := COALESCE(v_sau, v_truoc);

    IF TG_TABLE_NAME = 'VAI_TRO_QUYEN' THEN
        v_ma := jsonb_build_array(v_doi_tuong ->> 'MaVaiTro', v_doi_tuong ->> 'MaQuyen')::text;
    ELSE
        v_ma := v_doi_tuong ->> TG_ARGV[0];
    END IF;

    INSERT INTO public."NHAT_KY_HE_THONG" (
        "MaNhanVien",
        "NguonThaoTac",
        "ThoiGianThaoTac",
        "LoaiHanhDong",
        "LoaiDoiTuong",
        "MaDoiTuong",
        "DuLieuTruoc",
        "DuLieuSau"
    )
    VALUES (
        NULL,
        'TRIGGER',
        clock_timestamp(),
        TG_OP,
        TG_TABLE_NAME,
        v_ma,
        v_truoc,
        v_sau
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION
public.fn_ghi_nhat_ky_thay_doi()
FROM PUBLIC;

CREATE TRIGGER trg_audit_hang_hoa
AFTER INSERT OR UPDATE OR DELETE
ON public."HANG_HOA"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaHangHoa');

CREATE TRIGGER trg_audit_tai_khoan
AFTER INSERT OR UPDATE OR DELETE
ON public."TAI_KHOAN"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaNhanVien');

CREATE TRIGGER trg_audit_vai_tro
AFTER INSERT OR UPDATE OR DELETE
ON public."VAI_TRO"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaVaiTro');

CREATE TRIGGER trg_audit_quyen_han
AFTER INSERT OR UPDATE OR DELETE
ON public."QUYEN_HAN"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaQuyen');

CREATE TRIGGER trg_audit_vai_tro_quyen
AFTER INSERT OR UPDATE OR DELETE
ON public."VAI_TRO_QUYEN"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaVaiTro');

CREATE TRIGGER trg_audit_chi_nhanh
AFTER INSERT OR UPDATE OR DELETE
ON public."CHI_NHANH"
FOR EACH ROW
EXECUTE FUNCTION public.fn_ghi_nhat_ky_thay_doi('MaChiNhanh');
