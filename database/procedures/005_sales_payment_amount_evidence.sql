-- 008 thay thế procedure ghi nhận của 007 để lưu thực nhận sai số tiền.
CREATE OR REPLACE PROCEDURE public.sp_ghi_nhan_thu_tien_ban(
    p_ma_hoa_don text, p_ma_yeu_cau uuid, p_ma_nhan_vien text,
    p_trang_thai_tien text, p_so_tien_thuc_nhan numeric,
    p_thoi_gian_thuc_hien timestamptz, p_bang_chung jsonb
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_chi_nhanh text;
    v_vai_tro text;
    v_hoso public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_su_kien jsonb;
    v_thoi_gian timestamptz;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Đối soát yêu cầu READ COMMITTED.';
    END IF;
    IF p_trang_thai_tien IS NULL OR p_trang_thai_tien NOT IN ('DA_THUC_HIEN', 'CHUA_XAC_DINH', 'THAT_BAI')
       OR (p_bang_chung IS NOT NULL AND jsonb_typeof(p_bang_chung) <> 'object')
       OR (p_trang_thai_tien <> 'CHUA_XAC_DINH' AND (p_bang_chung IS NULL OR p_bang_chung = '{}'::jsonb)) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Kết quả hoặc bằng chứng đối soát không hợp lệ.';
    END IF;
    SELECT "MaChiNhanh" INTO v_chi_nhanh FROM public."HOA_DON"
    WHERE "MaHoaDon" = p_ma_hoa_don FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn không tồn tại.';
    END IF;
    SELECT "MaVaiTro" INTO v_vai_tro FROM public."TAI_KHOAN"
    WHERE "MaNhanVien" = p_ma_nhan_vien AND "MaVaiTro" IN ('VT03', 'VT05')
      AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = v_chi_nhanh
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Tài khoản không có quyền tại chi nhánh hóa đơn.';
    END IF;
    SELECT * INTO v_hoso FROM public."DOI_SOAT_GIAO_DICH"
    WHERE "MaYeuCau" = p_ma_yeu_cau AND "MaHoaDon" = p_ma_hoa_don AND "MaChiNhanh" = v_chi_nhanh
      AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN' AND "KhoaNghiaVu" = p_ma_hoa_don || ':NHAN'
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy lượt thu tương ứng với hóa đơn và UUID.';
    END IF;
    IF v_vai_tro = 'VT05' AND (v_hoso."MaNhanVien" <> p_ma_nhan_vien OR p_trang_thai_tien = 'THAT_BAI') THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Nhân viên chỉ được báo kết quả lượt thu của mình.';
    END IF;

    v_thoi_gian := clock_timestamp();
    IF (p_trang_thai_tien = 'DA_THUC_HIEN' AND
        (p_so_tien_thuc_nhan IS DISTINCT FROM v_hoso."SoTienGiaoDich" OR p_thoi_gian_thuc_hien IS NULL
         OR p_thoi_gian_thuc_hien < v_hoso."ThoiGianKhoiTao" OR p_thoi_gian_thuc_hien > v_thoi_gian))
       OR (p_trang_thai_tien = 'THAT_BAI' AND
           (p_so_tien_thuc_nhan IS DISTINCT FROM 0::numeric OR p_thoi_gian_thuc_hien IS NOT NULL))
       OR (p_trang_thai_tien = 'CHUA_XAC_DINH' AND (
           (p_so_tien_thuc_nhan IS NULL AND p_thoi_gian_thuc_hien IS NOT NULL)
           OR (p_so_tien_thuc_nhan IS NOT NULL AND (
               NOT p_so_tien_thuc_nhan BETWEEN 1 AND 999999999999999999::numeric
               OR p_so_tien_thuc_nhan <> trunc(p_so_tien_thuc_nhan)
               OR p_thoi_gian_thuc_hien IS NULL OR p_thoi_gian_thuc_hien < v_hoso."ThoiGianKhoiTao"
               OR p_thoi_gian_thuc_hien > v_thoi_gian OR p_bang_chung IS NULL OR p_bang_chung = '{}'::jsonb
           ))
       )) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số tiền thực nhận hoặc thời điểm giao nhận không hợp lệ.';
    END IF;

    v_su_kien := jsonb_build_object(
        'trang_thai_tien', p_trang_thai_tien, 'ma_nhan_vien', p_ma_nhan_vien,
        'so_tien_thuc_nhan', p_so_tien_thuc_nhan, 'thoi_gian_thuc_hien_utc', p_thoi_gian_thuc_hien AT TIME ZONE 'UTC',
        'bang_chung', p_bang_chung
    );
    IF (v_hoso."BangChungDoiSoat" -> -1) - 'thoi_gian_ghi_utc' = v_su_kien THEN
        RETURN;
    END IF;
    IF v_hoso."TrangThaiTien" IN ('DA_THUC_HIEN', 'THAT_BAI') THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Lượt thu đã có kết quả cuối.';
    END IF;
    IF p_trang_thai_tien = 'THAT_BAI' AND EXISTS (
        SELECT 1 FROM jsonb_array_elements(
            CASE WHEN jsonb_typeof(v_hoso."BangChungDoiSoat") = 'array'
                 THEN v_hoso."BangChungDoiSoat" ELSE '[]'::jsonb END
        ) AS su_kien(noi_dung)
        WHERE jsonb_typeof(noi_dung -> 'so_tien_thuc_nhan') = 'number'
          AND (noi_dung -> 'so_tien_thuc_nhan') > '0'::jsonb
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hồ sơ đã lưu bằng chứng thực nhận dương, cần tiếp tục đối soát.';
    END IF;
    IF v_vai_tro <> 'VT03' AND v_hoso."TrangThaiTien" = 'CHUA_XAC_DINH'
       AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Quản lý chi nhánh phải xác minh lượt thu chưa xác định.';
    END IF;

    UPDATE public."DOI_SOAT_GIAO_DICH"
    SET "TrangThaiTien" = p_trang_thai_tien,
        "TrangThaiNghiepVu" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'DA_GIAI_QUYET' ELSE 'CHO_DOI_SOAT' END,
        "ThoiGianThucHien" = CASE WHEN p_trang_thai_tien = 'DA_THUC_HIEN' THEN p_thoi_gian_thuc_hien END,
        "BangChungDoiSoat" = (
            CASE WHEN v_hoso."BangChungDoiSoat" IS NULL THEN '[]'::jsonb
                 WHEN jsonb_typeof(v_hoso."BangChungDoiSoat") = 'array' THEN v_hoso."BangChungDoiSoat"
                 ELSE jsonb_build_array(v_hoso."BangChungDoiSoat") END
        ) || jsonb_build_array(v_su_kien || jsonb_build_object('thoi_gian_ghi_utc', v_thoi_gian AT TIME ZONE 'UTC')),
        "MaQuanLyXacMinh" = CASE WHEN v_vai_tro = 'VT03' AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN p_ma_nhan_vien END,
        "ThoiGianXacMinh" = CASE WHEN v_vai_tro = 'VT03' AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN v_thoi_gian END,
        "KetQuaXuLy" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'XAC_MINH_KHONG_NHAN_TIEN' END,
        "ThoiGianCapNhat" = v_thoi_gian
    WHERE "MaDoiSoat" = v_hoso."MaDoiSoat";
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_ghi_nhan_thu_tien_ban(text, uuid, text, text, numeric, timestamptz, jsonb) FROM PUBLIC;
