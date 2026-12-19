-- UC-23, BR-26–28, DEC-52 | Mỗi CALL thuộc giao dịch đối soát do bên gọi commit riêng.
CREATE OR REPLACE PROCEDURE public.sp_khoi_tao_thu_tien_ban(
    IN p_ma_hoa_don text, IN p_ma_nhan_vien text, IN p_ma_yeu_cau uuid,
    IN p_so_tien numeric, IN p_phuong_thuc text,
    OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hoa_don public."HOA_DON"%ROWTYPE;
    v_cu public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_khoa text;
    v_tong numeric;
    v_phai_tra numeric;
    v_thoi_gian timestamptz;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Đối soát yêu cầu READ COMMITTED.';
    END IF;
    SELECT * INTO v_hoa_don FROM public."HOA_DON"
    WHERE "MaHoaDon" = p_ma_hoa_don FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn không tồn tại.';
    END IF;
    PERFORM 1 FROM public."TAI_KHOAN"
    WHERE "MaNhanVien" = p_ma_nhan_vien AND "MaVaiTro" = 'VT05'
      AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = v_hoa_don."MaChiNhanh"
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên bán hàng đang hoạt động tại chi nhánh hóa đơn.';
    END IF;

    v_khoa := v_hoa_don."MaHoaDon" || ':NHAN';
    SELECT * INTO v_cu FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = p_ma_yeu_cau;
    IF FOUND THEN
        IF (v_cu."MaHoaDon", v_cu."MaChiNhanh", v_cu."MaNhanVien", v_cu."LoaiGiaoDich",
            v_cu."KhoaNghiaVu", v_cu."SoTienGiaoDich", v_cu."PhuongThucThanhToan")
           IS DISTINCT FROM (v_hoa_don."MaHoaDon", v_hoa_don."MaChiNhanh", p_ma_nhan_vien,
                             'NHAN_TIEN_BAN'::text, v_khoa, p_so_tien, p_phuong_thuc) THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'UUID đã được sử dụng với nội dung khác.';
        END IF;
        p_ket_qua := 'DA_TON_TAI';
        p_trang_thai_tien := v_cu."TrangThaiTien";
        RETURN;
    END IF;

    IF v_hoa_don."TrangThai" <> 'DA_LAP' OR EXISTS (
        SELECT 1 FROM public."THANH_TOAN" AS tt
        WHERE tt."MaHoaDon" = p_ma_hoa_don AND (
            tt."KetQuaThanhToan" <> 'THAT_BAI' OR NOT EXISTS (
                SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" AS ds
                WHERE ds."MaDoiSoat" = tt."MaDoiSoat" AND ds."MaHoaDon" = tt."MaHoaDon"
                  AND ds."LoaiGiaoDich" = 'NHAN_TIEN_BAN' AND ds."TrangThaiTien" = 'THAT_BAI'
                  AND ds."MaQuanLyXacMinh" IS NOT NULL AND ds."KetQuaXuLy" = 'XAC_MINH_KHONG_NHAN_TIEN'
                  AND ds."BangChungDoiSoat" IS NOT NULL AND ds."BangChungDoiSoat" <> 'null'::jsonb
            )
        )
    ) THEN
        RAISE EXCEPTION 'Hóa đơn chưa sẵn sàng tạo lượt thu tiền.';
    END IF;
    PERFORM 1 FROM public."CHI_TIET_HOA_DON"
    WHERE "MaHoaDon" = p_ma_hoa_don ORDER BY "MaChiTietHoaDon" FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn chưa có chi tiết.';
    END IF;
    SELECT sum("SoLuongBan" * "DonGiaBan") INTO v_tong FROM public."CHI_TIET_HOA_DON"
    WHERE "MaHoaDon" = p_ma_hoa_don;
    v_phai_tra := v_tong - v_hoa_don."SoDiemSuDung"::numeric * 100;
    IF v_hoa_don."SoDiemSuDung" > 0 THEN
        PERFORM 1 FROM public."KHACH_HANG"
        WHERE "MaKhachHang" = v_hoa_don."MaKhachHang"
          AND "SoDiemHienCo" >= v_hoa_don."SoDiemSuDung" FOR SHARE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Điểm đã chọn vượt số dư thành viên.';
        END IF;
    END IF;
    IF v_phai_tra < 0 OR v_phai_tra > 999999999999999999::numeric
       OR p_so_tien IS DISTINCT FROM v_phai_tra THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số tiền phải trả không hợp lệ hoặc không khớp hóa đơn.';
    END IF;

    -- Cả hồ sơ đã gắn hóa đơn bằng khóa cũ và hồ sơ giữ khóa chính tắc đều được kiểm tra.
    IF EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE ("KhoaNghiaVu" = v_khoa OR ("MaHoaDon" = p_ma_hoa_don AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN'))
          AND ("TrangThaiTien" <> 'THAT_BAI' OR "MaQuanLyXacMinh" IS NULL
               OR "BangChungDoiSoat" IS NULL OR "BangChungDoiSoat" = 'null'::jsonb
               OR "KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_NHAN_TIEN')
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Nghĩa vụ đã có lượt thu chưa được xác minh không nhận tiền.';
    END IF;

    IF v_phai_tra = 0 THEN
        IF p_phuong_thuc IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Hóa đơn 0 đồng không yêu cầu phương thức.';
        END IF;
        p_ket_qua := 'KHONG_THU';
        p_trang_thai_tien := NULL;
        RETURN;
    END IF;
    IF p_ma_yeu_cau IS NULL OR p_phuong_thuc IS NULL OR p_phuong_thuc NOT IN ('TIEN_MAT', 'CHUYEN_KHOAN') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Thu tiền cần UUID và phương thức hợp lệ.';
    END IF;
    v_thoi_gian := clock_timestamp();
    INSERT INTO public."DOI_SOAT_GIAO_DICH"
        ("MaYeuCau", "KhoaNghiaVu", "MaHoaDon", "MaChiNhanh", "MaNhanVien", "LoaiGiaoDich",
         "SoTienGiaoDich", "PhuongThucThanhToan", "TrangThaiTien", "TrangThaiNghiepVu",
         "ThoiGianKhoiTao", "ThoiGianCapNhat")
    VALUES (p_ma_yeu_cau, v_khoa, p_ma_hoa_don, v_hoa_don."MaChiNhanh", p_ma_nhan_vien, 'NHAN_TIEN_BAN',
            v_phai_tra, p_phuong_thuc, 'CHUA_THUC_HIEN', 'CHUA_XU_LY', v_thoi_gian, v_thoi_gian);
    p_ket_qua := 'KHOI_TAO_MOI';
    p_trang_thai_tien := 'CHUA_THUC_HIEN';
END;
$$;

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
       OR (p_trang_thai_tien = 'CHUA_XAC_DINH' AND
           (p_so_tien_thuc_nhan IS NOT NULL OR p_thoi_gian_thuc_hien IS NOT NULL)) THEN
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
    IF v_vai_tro <> 'VT03' AND v_hoso."TrangThaiTien" = 'CHUA_XAC_DINH'
       AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Quản lý chi nhánh phải xác minh lượt thu chưa xác định.';
    END IF;

    UPDATE public."DOI_SOAT_GIAO_DICH"
    SET "TrangThaiTien" = p_trang_thai_tien,
        "TrangThaiNghiepVu" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'DA_GIAI_QUYET' ELSE 'CHO_DOI_SOAT' END,
        "ThoiGianThucHien" = p_thoi_gian_thuc_hien,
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

REVOKE ALL ON PROCEDURE public.sp_khoi_tao_thu_tien_ban(text, text, uuid, numeric, text),
    public.sp_ghi_nhan_thu_tien_ban(text, uuid, text, text, numeric, timestamptz, jsonb) FROM PUBLIC;
