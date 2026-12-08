-- F01 | Tồn có thể bán theo cặp chi nhánh và mặt hàng | V02, FR-06, DEC-53
CREATE OR REPLACE FUNCTION public.fn_ton_co_the_ban(p_ma_chi_nhanh text, p_ma_hang_hoa text)
RETURNS bigint
LANGUAGE plpgsql
STABLE
CALLED ON NULL INPUT
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF p_ma_chi_nhanh IS NULL OR btrim(p_ma_chi_nhanh) = '' OR length(p_ma_chi_nhanh) > 32 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã chi nhánh phải có từ 1 đến 32 ký tự.';
    END IF;
    IF p_ma_hang_hoa IS NULL OR btrim(p_ma_hang_hoa) = '' OR length(p_ma_hang_hoa) > 32 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã hàng hóa phải có từ 1 đến 32 ký tự.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public."CHI_NHANH" WHERE "MaChiNhanh" = p_ma_chi_nhanh) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã chi nhánh không tồn tại.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public."HANG_HOA" WHERE "MaHangHoa" = p_ma_hang_hoa) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã hàng hóa không tồn tại.';
    END IF;

    RETURN COALESCE((
        SELECT v."TonCoTheBan"
        FROM public.v_tong_hop_ton_kho AS v
        WHERE v."MaChiNhanh" = p_ma_chi_nhanh AND v."MaHangHoa" = p_ma_hang_hoa
    ), 0::bigint);
END;
$$;

-- F02 | Số điểm tính theo tiền thực trả, sau giảm điểm | BR-26, BR-31, FR-27
CREATE OR REPLACE FUNCTION public.fn_tinh_diem_thuong(p_tien_thuc_tra numeric)
RETURNS numeric
LANGUAGE plpgsql
IMMUTABLE
CALLED ON NULL INPUT
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF p_tien_thuc_tra IS NULL OR p_tien_thuc_tra < 0
       OR p_tien_thuc_tra IN ('Infinity'::numeric, 'NaN'::numeric) THEN
        RAISE EXCEPTION USING ERRCODE = '22023',
            MESSAGE = 'Tiền thực trả phải là số hữu hạn, không âm và khác NULL.';
    END IF;

    -- Với tiền không âm, thương nguyên chính là floor(tiền / 10000), kể cả sát ngưỡng.
    RETURN div(p_tien_thuc_tra, 10000);
END;
$$;

REVOKE ALL ON FUNCTION public.fn_ton_co_the_ban(text, text),
    public.fn_tinh_diem_thuong(numeric) FROM PUBLIC;
