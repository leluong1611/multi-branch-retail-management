-- BR-28, DEC-52 | Một nghĩa vụ hoàn khắc phục cho hóa đơn bán chưa hoàn tất.
CREATE OR REPLACE FUNCTION public.fn_hoan_bu_tru_chan_ban(p_ma_hoa_don text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" AS ds
        LEFT JOIN public."DOI_SOAT_GIAO_DICH" AS goc ON goc."MaDoiSoat" = ds."MaDoiSoatGoc"
        WHERE ds."LoaiGiaoDich" = 'HOAN_TIEN_KHAC_PHUC'
          AND (ds."MaHoaDon" = p_ma_hoa_don OR goc."MaHoaDon" = p_ma_hoa_don
               OR ds."KhoaNghiaVu" = p_ma_hoa_don || ':HOAN_KHAC_PHUC')
          AND (ds."TrangThaiTien" <> 'THAT_BAI' OR ds."TrangThaiNghiepVu" <> 'DA_GIAI_QUYET'
               OR ds."MaQuanLyXacMinh" IS NULL OR ds."KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_HOAN_TIEN'
               OR ds."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_hoan' IS DISTINCT FROM '0'::jsonb
               OR jsonb_typeof(ds."BangChungDoiSoat" -> -1 -> 'bang_chung') IS DISTINCT FROM 'object')
    );
$$;

CREATE OR REPLACE FUNCTION public.fn_khoa_hoa_don_hoan_bu_tru(p_ma_hoa_don text, p_ma_nhan_vien text)
RETURNS public."HOA_DON"
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Hoàn tiền bù trừ yêu cầu READ COMMITTED.';
    END IF;
    SELECT * INTO v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Hóa đơn không tồn tại.'; END IF;
    PERFORM 1 FROM public."TAI_KHOAN"
    WHERE "MaNhanVien" = p_ma_nhan_vien AND "MaChiNhanh" = v_hd."MaChiNhanh"
      AND "MaVaiTro" = 'VT03' AND "TrangThai" = 'HOAT_DONG' FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần quản lý đang hoạt động tại chi nhánh hóa đơn.';
    END IF;
    IF v_hd."TrangThai" = 'HOAN_TAT' OR EXISTS (
        SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = p_ma_hoa_don AND "KetQuaThanhToan" = 'THANH_CONG'
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hóa đơn đã hoàn tất hoặc đã ghi thanh toán bán thành công.';
    END IF;
    RETURN v_hd;
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_khoi_tao_hoan_tien_bu_tru(
    IN p_ma_hoa_don text, IN p_ma_nhan_vien text, IN p_uuid_nhan_tien uuid, IN p_uuid_hoan uuid,
    IN p_so_tien_xac_minh numeric, IN p_ly_do text, IN p_bang_chung_xac_minh jsonb,
    OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
    v_goc public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_cu public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_nhan jsonb;
    v_xac_minh jsonb;
    v_moc timestamptz;
    v_gio_nhan timestamptz;
    v_khoa text := p_ma_hoa_don || ':HOAN_KHAC_PHUC';
BEGIN
    IF p_uuid_nhan_tien IS NULL OR p_uuid_hoan IS NULL OR p_so_tien_xac_minh IS NULL
       OR NOT p_so_tien_xac_minh BETWEEN 1 AND 999999999999999999::numeric
       OR p_so_tien_xac_minh <> trunc(p_so_tien_xac_minh) OR p_ly_do IS NULL OR p_ly_do !~ '[^[:space:]]'
       OR jsonb_typeof(p_bang_chung_xac_minh) IS DISTINCT FROM 'object' OR p_bang_chung_xac_minh = '{}'::jsonb THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Cần UUID, số thực nhận, lý do bán thất bại và bằng chứng xác minh.';
    END IF;
    v_hd := public.fn_khoa_hoa_don_hoan_bu_tru(p_ma_hoa_don, p_ma_nhan_vien);
    SELECT * INTO v_goc FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = p_uuid_nhan_tien
      AND "MaHoaDon" = p_ma_hoa_don AND "MaChiNhanh" = v_hd."MaChiNhanh"
      AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN' AND "KhoaNghiaVu" = p_ma_hoa_don || ':NHAN' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Không tìm thấy nghĩa vụ nhận tiền gốc.'; END IF;

    SELECT * INTO v_cu FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = p_uuid_hoan;
    IF FOUND THEN
        IF (v_cu."MaHoaDon",v_cu."MaDoiSoatGoc",v_cu."KhoaNghiaVu",v_cu."LoaiGiaoDich",v_cu."MaNhanVien",v_cu."SoTienGiaoDich",
            v_cu."BangChungDoiSoat" -> 0 ->> 'ly_do',v_cu."BangChungDoiSoat" -> 0 -> 'bang_chung')
           IS DISTINCT FROM (p_ma_hoa_don,v_goc."MaDoiSoat",v_khoa,'HOAN_TIEN_KHAC_PHUC'::text,p_ma_nhan_vien,
                             p_so_tien_xac_minh,p_ly_do,p_bang_chung_xac_minh) THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'UUID đã được dùng với nội dung khác.';
        END IF;
        p_ket_qua := 'DA_TON_TAI';
        p_trang_thai_tien := v_cu."TrangThaiTien";
        RETURN;
    END IF;
    IF public.fn_hoan_bu_tru_chan_ban(p_ma_hoa_don) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Nghĩa vụ bù trừ đã có lượt hoàn chưa được xác minh không hoàn tiền.';
    END IF;
    IF v_goc."TrangThaiTien" NOT IN ('DA_THUC_HIEN','CHUA_XAC_DINH') OR v_goc."TrangThaiNghiepVu" <> 'CHO_DOI_SOAT'
       OR v_goc."ThoiGianCapNhat" >= transaction_timestamp()
       OR EXISTS (
           SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
           WHERE "MaHoaDon" = p_ma_hoa_don AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN'
             AND "MaDoiSoat" <> v_goc."MaDoiSoat"
             AND ("TrangThaiTien" <> 'THAT_BAI' OR "MaQuanLyXacMinh" IS NULL
                  OR "KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_NHAN_TIEN')
       ) THEN RAISE EXCEPTION 'Kết quả nhận tiền gốc chưa đủ điều kiện đối soát hoàn bù trừ.'; END IF;
    -- 008 lưu thực nhận lệch trong sự kiện CHUA_XAC_DINH, giữ nguyên cột số dự kiến.
    SELECT evt INTO v_nhan
    FROM jsonb_array_elements(CASE WHEN jsonb_typeof(v_goc."BangChungDoiSoat") = 'array'
                                  THEN v_goc."BangChungDoiSoat" ELSE '[]'::jsonb END) WITH ORDINALITY AS b(evt,stt)
    WHERE evt ->> 'trang_thai_tien' = v_goc."TrangThaiTien"
      AND jsonb_typeof(evt -> 'so_tien_thuc_nhan') = 'number' AND evt -> 'so_tien_thuc_nhan' > '0'::jsonb
    ORDER BY stt DESC LIMIT 1;
    v_moc := clock_timestamp();
    v_gio_nhan := (v_nhan ->> 'thoi_gian_thuc_hien_utc')::timestamp AT TIME ZONE 'UTC';
    IF v_nhan -> 'so_tien_thuc_nhan' IS DISTINCT FROM to_jsonb(p_so_tien_xac_minh)
       OR jsonb_typeof(v_nhan -> 'bang_chung') IS DISTINCT FROM 'object' OR v_nhan -> 'bang_chung' = '{}'::jsonb
       OR v_gio_nhan IS NULL OR v_gio_nhan NOT BETWEEN v_goc."ThoiGianKhoiTao" AND v_moc
       OR (v_goc."TrangThaiTien" = 'DA_THUC_HIEN' AND (v_goc."SoTienGiaoDich" <> p_so_tien_xac_minh
           OR v_goc."ThoiGianThucHien" IS DISTINCT FROM v_gio_nhan)) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số xác minh không khớp bằng chứng thực nhận tiền.';
    END IF;
    v_xac_minh := jsonb_build_object('loai','XAC_MINH_NHAN_TIEN','ma_nhan_vien',p_ma_nhan_vien,
        'ly_do',p_ly_do,'bang_chung',p_bang_chung_xac_minh,'su_kien_nhan',v_nhan);

    INSERT INTO public."DOI_SOAT_GIAO_DICH"
        ("MaYeuCau","KhoaNghiaVu","MaHoaDon","MaChiNhanh","MaNhanVien","MaQuanLyXacMinh","LoaiGiaoDich",
         "SoTienGiaoDich","PhuongThucThanhToan","TrangThaiTien","TrangThaiNghiepVu",
         "BangChungDoiSoat","ThoiGianXacMinh","ThoiGianKhoiTao","ThoiGianCapNhat","MaDoiSoatGoc")
    VALUES (p_uuid_hoan,v_khoa,p_ma_hoa_don,v_hd."MaChiNhanh",p_ma_nhan_vien,p_ma_nhan_vien,'HOAN_TIEN_KHAC_PHUC',
            p_so_tien_xac_minh,v_goc."PhuongThucThanhToan",'CHUA_THUC_HIEN','CHUA_XU_LY',
            jsonb_build_array(v_xac_minh),v_moc,v_moc,v_moc,v_goc."MaDoiSoat");
    p_ket_qua := 'KHOI_TAO_MOI';
    p_trang_thai_tien := 'CHUA_THUC_HIEN';
END;
$$;

-- Khóa nguồn nhận trước dòng hoàn, sau khóa đầu hóa đơn và tài khoản.
CREATE OR REPLACE FUNCTION public.fn_khoa_luot_hoan_bu_tru(p_ma_hoa_don text, p_uuid_hoan uuid)
RETURNS public."DOI_SOAT_GIAO_DICH"
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
BEGIN
    SELECT ds.* INTO v_ds FROM public."DOI_SOAT_GIAO_DICH" AS ds
    JOIN public."DOI_SOAT_GIAO_DICH" AS goc ON goc."MaDoiSoat" = ds."MaDoiSoatGoc"
    JOIN public."HOA_DON" AS hd ON hd."MaHoaDon" = ds."MaHoaDon"
    WHERE ds."MaYeuCau" = p_uuid_hoan AND ds."MaHoaDon" = p_ma_hoa_don
      AND ds."LoaiGiaoDich" = 'HOAN_TIEN_KHAC_PHUC' AND ds."KhoaNghiaVu" = p_ma_hoa_don || ':HOAN_KHAC_PHUC'
      AND goc."LoaiGiaoDich" = 'NHAN_TIEN_BAN'
      AND (goc."MaHoaDon",goc."MaChiNhanh",goc."PhuongThucThanhToan") = (ds."MaHoaDon",hd."MaChiNhanh",ds."PhuongThucThanhToan")
      AND ds."MaChiNhanh" = hd."MaChiNhanh" FOR UPDATE OF goc;
    IF NOT FOUND THEN RAISE EXCEPTION 'Không tìm thấy lượt hoàn bù trừ đúng hóa đơn và UUID.'; END IF;
    SELECT * INTO STRICT v_ds FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaDoiSoat" = v_ds."MaDoiSoat" FOR UPDATE;
    RETURN v_ds;
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_ghi_nhan_hoan_tien_bu_tru(
    p_ma_hoa_don text, p_uuid_hoan uuid, p_ma_nhan_vien text, p_trang_thai_tien text,
    p_so_tien_thuc_hoan numeric, p_thoi_gian_thuc_hien timestamptz, p_bang_chung jsonb
)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_moc timestamptz;
    v_evt jsonb;
BEGIN
    IF p_trang_thai_tien IS NULL OR p_trang_thai_tien NOT IN ('DA_THUC_HIEN','CHUA_XAC_DINH','THAT_BAI')
       OR (p_bang_chung IS NOT NULL AND jsonb_typeof(p_bang_chung) <> 'object')
       OR ((p_trang_thai_tien <> 'CHUA_XAC_DINH' OR p_so_tien_thuc_hoan IS NOT NULL)
           AND (p_bang_chung IS NULL OR p_bang_chung = '{}'::jsonb)) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Kết quả hoặc bằng chứng hoàn tiền không hợp lệ.';
    END IF;
    PERFORM public.fn_khoa_hoa_don_hoan_bu_tru(p_ma_hoa_don, p_ma_nhan_vien);
    v_ds := public.fn_khoa_luot_hoan_bu_tru(p_ma_hoa_don, p_uuid_hoan);
    IF v_ds."ThoiGianKhoiTao" >= transaction_timestamp() THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Lượt hoàn phải commit trước giao dịch ghi bằng chứng.';
    END IF;
    v_moc := clock_timestamp();
    IF (p_trang_thai_tien = 'DA_THUC_HIEN' AND p_so_tien_thuc_hoan IS DISTINCT FROM v_ds."SoTienGiaoDich")
       OR (p_trang_thai_tien = 'THAT_BAI' AND (p_so_tien_thuc_hoan IS DISTINCT FROM 0::numeric OR p_thoi_gian_thuc_hien IS NOT NULL))
       OR (p_trang_thai_tien = 'CHUA_XAC_DINH' AND ((p_so_tien_thuc_hoan IS NULL AND p_thoi_gian_thuc_hien IS NOT NULL)
           OR p_so_tien_thuc_hoan <= 0))
       OR (p_so_tien_thuc_hoan > 0 AND (p_so_tien_thuc_hoan > 999999999999999999::numeric
           OR p_so_tien_thuc_hoan <> trunc(p_so_tien_thuc_hoan) OR p_thoi_gian_thuc_hien IS NULL
           OR p_thoi_gian_thuc_hien NOT BETWEEN v_ds."ThoiGianKhoiTao" AND v_moc)) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số tiền thực hoàn hoặc thời điểm giao nhận không hợp lệ.';
    END IF;
    v_evt := jsonb_build_object('trang_thai_tien',p_trang_thai_tien,'ma_nhan_vien',p_ma_nhan_vien,
        'so_tien_thuc_hoan',p_so_tien_thuc_hoan,'thoi_gian_thuc_hien_utc',p_thoi_gian_thuc_hien AT TIME ZONE 'UTC',
        'bang_chung',p_bang_chung);
    IF (v_ds."BangChungDoiSoat" -> -1) - 'thoi_gian_ghi_utc' = v_evt THEN RETURN; END IF;
    IF v_ds."TrangThaiTien" IN ('DA_THUC_HIEN','THAT_BAI') THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Lượt hoàn đã chốt kết quả.';
    END IF;
    IF p_trang_thai_tien = 'THAT_BAI' AND EXISTS (
        SELECT 1 FROM jsonb_array_elements(v_ds."BangChungDoiSoat") AS x(evt)
        WHERE jsonb_typeof(evt -> 'so_tien_thuc_hoan') = 'number' AND evt -> 'so_tien_thuc_hoan' > '0'::jsonb
    ) THEN RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Đã ghi thực hoàn dương, cần tiếp tục đối soát.'; END IF;

    UPDATE public."DOI_SOAT_GIAO_DICH"
    SET "TrangThaiTien" = p_trang_thai_tien,
        "TrangThaiNghiepVu" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'DA_GIAI_QUYET' ELSE 'CHO_DOI_SOAT' END,
        "ThoiGianThucHien" = CASE WHEN p_trang_thai_tien = 'DA_THUC_HIEN' THEN p_thoi_gian_thuc_hien END,
        "BangChungDoiSoat" = v_ds."BangChungDoiSoat" || jsonb_build_array(v_evt ||
            jsonb_build_object('thoi_gian_ghi_utc',v_moc AT TIME ZONE 'UTC')),
        "MaQuanLyXacMinh" = p_ma_nhan_vien, "ThoiGianXacMinh" = v_moc,
        "KetQuaXuLy" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'XAC_MINH_KHONG_HOAN_TIEN' END,
        "ThoiGianCapNhat" = v_moc
    WHERE "MaDoiSoat" = v_ds."MaDoiSoat";
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_hoan_tat_hoan_tien_bu_tru(p_ma_hoa_don text, p_uuid_hoan uuid, p_ma_nhan_vien text)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_moc timestamptz;
BEGIN
    PERFORM public.fn_khoa_hoa_don_hoan_bu_tru(p_ma_hoa_don, p_ma_nhan_vien);
    v_ds := public.fn_khoa_luot_hoan_bu_tru(p_ma_hoa_don, p_uuid_hoan);
    IF v_ds."TrangThaiTien" = 'DA_THUC_HIEN' AND v_ds."TrangThaiNghiepVu" = 'DA_GIAI_QUYET'
       AND v_ds."KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC' THEN
        RAISE NOTICE 'Đối soát hoàn bù trừ đã hoàn tất.';
        RETURN;
    END IF;
    IF v_ds."TrangThaiTien" <> 'DA_THUC_HIEN' OR v_ds."TrangThaiNghiepVu" <> 'CHO_DOI_SOAT'
       OR v_ds."ThoiGianCapNhat" >= transaction_timestamp()
       OR v_ds."BangChungDoiSoat" -> -1 ->> 'trang_thai_tien' IS DISTINCT FROM 'DA_THUC_HIEN'
       OR v_ds."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_hoan' IS DISTINCT FROM to_jsonb(v_ds."SoTienGiaoDich")
       OR jsonb_typeof(v_ds."BangChungDoiSoat" -> -1 -> 'bang_chung') IS DISTINCT FROM 'object'
       OR v_ds."BangChungDoiSoat" -> -1 -> 'bang_chung' = '{}'::jsonb THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Cần bằng chứng hoàn đủ số thực nhận đã commit riêng.';
    END IF;
    v_moc := clock_timestamp();
    UPDATE public."DOI_SOAT_GIAO_DICH" SET "TrangThaiNghiepVu" = 'DA_GIAI_QUYET',
        "KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC', "ThoiGianCapNhat" = v_moc
    WHERE "MaDoiSoat" = v_ds."MaDoiSoat";
    UPDATE public."DOI_SOAT_GIAO_DICH" SET "TrangThaiNghiepVu" = 'DA_GIAI_QUYET',
        "KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC', "ThoiGianCapNhat" = v_moc
    WHERE "MaDoiSoat" = v_ds."MaDoiSoatGoc";
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien","NguonThaoTac","ThoiGianThaoTac","LoaiHanhDong","LoaiDoiTuong","MaDoiTuong")
    VALUES (p_ma_nhan_vien,'NGUOI_DUNG',v_moc,'HOAN_TAT_HOAN_BU_TRU','HOA_DON',p_ma_hoa_don);
END;
$$;

REVOKE ALL ON FUNCTION public.fn_hoan_bu_tru_chan_ban(text), public.fn_khoa_hoa_don_hoan_bu_tru(text,text),
    public.fn_khoa_luot_hoan_bu_tru(text,uuid) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_khoi_tao_hoan_tien_bu_tru(text,text,uuid,uuid,numeric,text,jsonb),
    public.sp_ghi_nhan_hoan_tien_bu_tru(text,uuid,text,text,numeric,timestamptz,jsonb),
    public.sp_hoan_tat_hoan_tien_bu_tru(text,uuid,text) FROM PUBLIC;
