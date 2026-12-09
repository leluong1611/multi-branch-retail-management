-- UC-25, DEC-52 | Khởi tạo, ghi bằng chứng và hoàn tất thuộc các giao dịch riêng.
CREATE OR REPLACE PROCEDURE public.sp_khoi_tao_hoan_tien_tra_hang(
    IN p_ma_phieu text, IN p_ma_nhan_vien text, IN p_ma_yeu_cau uuid,
    OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_pt public."PHIEU_TRA_HANG"%ROWTYPE;
    v_tt public."THANH_TOAN"%ROWTYPE;
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_moc timestamptz;
    v_khoa text := p_ma_phieu || ':HOAN_TRA';
BEGIN
    v_pt := public.fn_khoa_phieu_tra(p_ma_phieu, p_ma_nhan_vien, false);
    SELECT * INTO v_ds FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = p_ma_yeu_cau;
    IF FOUND THEN
        IF (v_ds."MaPhieuTra", v_ds."MaHoaDon", v_ds."MaNhanVien", v_ds."KhoaNghiaVu", v_ds."LoaiGiaoDich")
           IS DISTINCT FROM (v_pt."MaPhieuTra", v_pt."MaHoaDonGoc", p_ma_nhan_vien, v_khoa, 'HOAN_TIEN_TRA_HANG'::text) THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'UUID đã được dùng cho nội dung khác.';
        END IF;
        p_ket_qua := 'DA_TON_TAI';
        p_trang_thai_tien := v_ds."TrangThaiTien";
        RETURN;
    END IF;
    v_tt := public.fn_kiem_tra_phieu_tra(v_pt, true);
    IF EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE ("KhoaNghiaVu" = v_khoa OR ("MaPhieuTra" = p_ma_phieu AND "LoaiGiaoDich" = 'HOAN_TIEN_TRA_HANG'))
          AND (v_pt."SoTienHoanLai" = 0 OR "TrangThaiTien" <> 'THAT_BAI' OR "MaQuanLyXacMinh" IS NULL
               OR "KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_HOAN_TIEN'
               OR jsonb_typeof("BangChungDoiSoat" -> -1 -> 'bang_chung') IS DISTINCT FROM 'object')
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Nghĩa vụ đã có lượt hoàn chưa được xác minh không hoàn tiền.';
    END IF;
    IF v_pt."SoTienHoanLai" = 0 THEN
        IF p_ma_yeu_cau IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Phiếu hoàn 0 đồng không dùng UUID hoàn tiền.';
        END IF;
        p_ket_qua := 'KHONG_HOAN';
        RETURN;
    END IF;
    IF p_ma_yeu_cau IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Hoàn tiền cần UUID.';
    END IF;
    v_moc := clock_timestamp();
    INSERT INTO public."DOI_SOAT_GIAO_DICH"
        ("MaYeuCau","KhoaNghiaVu","MaHoaDon","MaPhieuTra","MaChiNhanh","MaNhanVien","LoaiGiaoDich",
         "SoTienGiaoDich","PhuongThucThanhToan","TrangThaiTien","TrangThaiNghiepVu",
         "ThoiGianKhoiTao","ThoiGianCapNhat","MaDoiSoatGoc")
    SELECT p_ma_yeu_cau,v_khoa,h."MaHoaDon",p_ma_phieu,h."MaChiNhanh",p_ma_nhan_vien,'HOAN_TIEN_TRA_HANG',
           v_pt."SoTienHoanLai",v_tt."PhuongThucThanhToan",'CHUA_THUC_HIEN','CHUA_XU_LY',
           v_moc,v_moc,v_tt."MaDoiSoat"
    FROM public."HOA_DON" AS h WHERE h."MaHoaDon" = v_pt."MaHoaDonGoc";
    p_ket_qua := 'KHOI_TAO_MOI';
    p_trang_thai_tien := 'CHUA_THUC_HIEN';
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_ghi_nhan_hoan_tien_tra_hang(
    p_ma_phieu text, p_ma_yeu_cau uuid, p_ma_nhan_vien text, p_trang_thai_tien text,
    p_so_tien_thuc_hoan numeric, p_thoi_gian_thuc_hien timestamptz, p_bang_chung jsonb
)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_pt public."PHIEU_TRA_HANG"%ROWTYPE;
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_vai_tro text;
    v_moc timestamptz;
    v_su_kien jsonb;
BEGIN
    IF p_trang_thai_tien IS NULL OR p_trang_thai_tien NOT IN ('DA_THUC_HIEN','CHUA_XAC_DINH','THAT_BAI')
       OR (p_bang_chung IS NOT NULL AND jsonb_typeof(p_bang_chung) <> 'object')
       OR ((p_trang_thai_tien <> 'CHUA_XAC_DINH' OR p_so_tien_thuc_hoan IS NOT NULL)
           AND (p_bang_chung IS NULL OR p_bang_chung = '{}'::jsonb)) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Kết quả hoặc bằng chứng hoàn tiền không hợp lệ.';
    END IF;
    -- Vẫn ghi nhận tiền thực khi điểm thay đổi sau lúc khởi tạo.
    v_pt := public.fn_khoa_phieu_tra(p_ma_phieu, p_ma_nhan_vien, true);
    SELECT "MaVaiTro" INTO v_vai_tro FROM public."TAI_KHOAN" WHERE "MaNhanVien" = p_ma_nhan_vien;
    SELECT ds.* INTO v_ds FROM public."DOI_SOAT_GIAO_DICH" AS ds
    JOIN public."HOA_DON" AS h USING ("MaHoaDon")
    WHERE ds."MaYeuCau" = p_ma_yeu_cau AND ds."MaPhieuTra" = p_ma_phieu
      AND ds."MaHoaDon" = v_pt."MaHoaDonGoc" AND ds."MaChiNhanh" = h."MaChiNhanh"
      AND ds."LoaiGiaoDich" = 'HOAN_TIEN_TRA_HANG' AND ds."KhoaNghiaVu" = p_ma_phieu || ':HOAN_TRA'
      AND ds."SoTienGiaoDich" = v_pt."SoTienHoanLai" FOR UPDATE OF ds;
    IF NOT FOUND THEN RAISE EXCEPTION 'Không tìm thấy lượt hoàn tiền của phiếu và UUID.'; END IF;
    IF v_ds."ThoiGianKhoiTao" >= transaction_timestamp() THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Lượt hoàn phải được commit trước giao dịch ghi bằng chứng.';
    END IF;
    IF v_vai_tro <> 'VT03' AND (p_ma_nhan_vien <> v_ds."MaNhanVien" OR p_trang_thai_tien = 'THAT_BAI'
       OR (v_ds."TrangThaiTien" = 'CHUA_XAC_DINH' AND p_trang_thai_tien <> 'CHUA_XAC_DINH')) THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần người thực hiện hoặc quản lý chi nhánh có thẩm quyền xác minh.';
    END IF;
    v_moc := clock_timestamp();
    IF (p_trang_thai_tien = 'DA_THUC_HIEN' AND p_so_tien_thuc_hoan IS DISTINCT FROM v_ds."SoTienGiaoDich")
       OR (p_trang_thai_tien = 'THAT_BAI' AND (p_so_tien_thuc_hoan IS DISTINCT FROM 0::numeric OR p_thoi_gian_thuc_hien IS NOT NULL))
       OR (p_trang_thai_tien = 'CHUA_XAC_DINH' AND p_so_tien_thuc_hoan IS NULL AND p_thoi_gian_thuc_hien IS NOT NULL)
       OR (p_so_tien_thuc_hoan > 0 AND (
           p_so_tien_thuc_hoan > 999999999999999999::numeric OR p_so_tien_thuc_hoan <> trunc(p_so_tien_thuc_hoan)
           OR p_thoi_gian_thuc_hien IS NULL OR p_thoi_gian_thuc_hien NOT BETWEEN v_ds."ThoiGianKhoiTao" AND v_moc
       )) OR (p_trang_thai_tien = 'CHUA_XAC_DINH' AND p_so_tien_thuc_hoan <= 0) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số tiền thực hoàn hoặc thời điểm giao nhận không hợp lệ.';
    END IF;

    v_su_kien := jsonb_build_object(
        'trang_thai_tien', p_trang_thai_tien, 'ma_nhan_vien', p_ma_nhan_vien,
        'so_tien_thuc_hoan', p_so_tien_thuc_hoan, 'thoi_gian_thuc_hien_utc', p_thoi_gian_thuc_hien AT TIME ZONE 'UTC',
        'bang_chung', p_bang_chung
    );
    IF (v_ds."BangChungDoiSoat" -> -1) - 'thoi_gian_ghi_utc' = v_su_kien THEN RETURN; END IF;
    IF v_pt."TrangThai" NOT IN ('DA_TIEP_NHAN','CHO_QUAN_LY') OR v_ds."TrangThaiTien" IN ('DA_THUC_HIEN','THAT_BAI') THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Lượt hoàn đã chốt kết quả.';
    END IF;
    IF p_trang_thai_tien = 'THAT_BAI' AND EXISTS (
        SELECT 1 FROM jsonb_array_elements(coalesce(v_ds."BangChungDoiSoat",'[]'::jsonb)) AS x(su_kien)
        WHERE jsonb_typeof(su_kien -> 'so_tien_thuc_hoan') = 'number' AND su_kien -> 'so_tien_thuc_hoan' > '0'::jsonb
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Đã có bằng chứng thực hoàn dương, cần tiếp tục đối soát.';
    END IF;
    UPDATE public."DOI_SOAT_GIAO_DICH"
    SET "TrangThaiTien" = p_trang_thai_tien,
        "TrangThaiNghiepVu" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'DA_GIAI_QUYET' ELSE 'CHO_DOI_SOAT' END,
        "ThoiGianThucHien" = CASE WHEN p_trang_thai_tien = 'DA_THUC_HIEN' THEN p_thoi_gian_thuc_hien END,
        "BangChungDoiSoat" = coalesce(v_ds."BangChungDoiSoat",'[]'::jsonb)
            || jsonb_build_array(v_su_kien || jsonb_build_object('thoi_gian_ghi_utc',v_moc AT TIME ZONE 'UTC')),
        "MaQuanLyXacMinh" = CASE WHEN v_vai_tro = 'VT03' AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN p_ma_nhan_vien END,
        "ThoiGianXacMinh" = CASE WHEN v_vai_tro = 'VT03' AND p_trang_thai_tien <> 'CHUA_XAC_DINH' THEN v_moc END,
        "KetQuaXuLy" = CASE WHEN p_trang_thai_tien = 'THAT_BAI' THEN 'XAC_MINH_KHONG_HOAN_TIEN' END,
        "ThoiGianCapNhat" = v_moc
    WHERE "MaDoiSoat" = v_ds."MaDoiSoat";
END;
$$;

CREATE OR REPLACE PROCEDURE public.sp_hoan_tat_tra_hang(
    p_ma_phieu text, p_ma_nhan_vien text, p_ma_yeu_cau uuid DEFAULT NULL
)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_pt public."PHIEU_TRA_HANG"%ROWTYPE;
    v_tt public."THANH_TOAN"%ROWTYPE;
    v_ds bigint;
    v_moc timestamptz;
    v_kho text;
    v_khach text;
BEGIN
    v_pt := public.fn_khoa_phieu_tra(p_ma_phieu, p_ma_nhan_vien, false);
    IF (v_pt."SoTienHoanLai" = 0) <> (p_ma_yeu_cau IS NULL) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Chỉ phiếu có tiền hoàn cần UUID hoàn tiền.';
    END IF;
    IF v_pt."TrangThai" = 'HOAN_TAT' THEN
        IF v_pt."SoTienHoanLai" > 0 AND NOT EXISTS (
            SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaYeuCau" = p_ma_yeu_cau AND "MaPhieuTra" = p_ma_phieu
              AND "MaHoaDon" = v_pt."MaHoaDonGoc" AND "KhoaNghiaVu" = p_ma_phieu || ':HOAN_TRA'
              AND "LoaiGiaoDich" = 'HOAN_TIEN_TRA_HANG' AND "TrangThaiTien" = 'DA_THUC_HIEN' AND "TrangThaiNghiepVu" = 'HOAN_TAT'
        ) THEN RAISE EXCEPTION 'Phiếu đã hoàn tất với thông tin hoàn tiền khác.'; END IF;
        RAISE NOTICE 'Phiếu trả đã hoàn tất.';
        RETURN;
    END IF;
    v_tt := public.fn_kiem_tra_phieu_tra(v_pt, true);
    v_ds := public.fn_bang_chung_hoan_tra(v_pt, v_tt, p_ma_yeu_cau, clock_timestamp());
    SELECT k."MaKho", h."MaKhachHang" INTO STRICT v_kho, v_khach
    FROM public."HOA_DON" AS h JOIN public."KHO_HANG" AS k USING ("MaChiNhanh")
    WHERE h."MaHoaDon" = v_pt."MaHoaDonGoc";
    v_moc := clock_timestamp();
    UPDATE public."PHAN_BO_TRA_HANG" AS pb SET "SoLuongNhapLai" = 0
    FROM public."CHI_TIET_TRA_HANG" AS d, public."TON_KHO" AS t
    JOIN public."HANG_HOA" AS h USING ("MaHangHoa") JOIN public."LO_HANG" AS l USING ("MaHangHoa","MaLo")
    WHERE d."MaPhieuTra" = p_ma_phieu AND pb."MaChiTietTra" = d."MaChiTietTra" AND t."MaLanNhan" = pb."MaLanNhanGoc"
      AND pb."SoLuongNhapLai" > 0
      AND NOT public.fn_hang_tra_du_dieu_kien(d."TinhTrangHangHoa",h."TrangThai",h."LoaiQuanLyHSD",l."HanSuDung",v_moc);

    WITH lan_nhan AS (
        INSERT INTO public."TON_KHO"
            ("MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietTra","MaLanNhanGoc")
        SELECT v_kho,t."MaHangHoa",t."MaLo",v_moc,pb."SoLuongNhapLai",pb."SoLuongNhapLai",pb."MaChiTietTra",pb."MaLanNhanGoc"
        FROM public."CHI_TIET_TRA_HANG" AS d JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
        JOIN public."TON_KHO" AS t ON t."MaLanNhan" = pb."MaLanNhanGoc"
        WHERE d."MaPhieuTra" = p_ma_phieu AND pb."SoLuongNhapLai" > 0
        RETURNING "MaLanNhan","SoLuongNhan"
    )
    INSERT INTO public."BIEN_DONG_KHO" ("MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong")
    SELECT "MaLanNhan",'NHAP_LAI_TRA_HANG',"SoLuongNhan",v_moc FROM lan_nhan;
    IF v_pt."SoDiemHoanLai" > 0 OR v_pt."SoDiemThuHoi" > 0 THEN
        UPDATE public."KHACH_HANG"
        SET "SoDiemHienCo" = ("SoDiemHienCo"::bigint + v_pt."SoDiemHoanLai" - v_pt."SoDiemThuHoi")::integer
        WHERE "MaKhachHang" = v_khach;
        INSERT INTO public."LICH_SU_DIEM" ("MaKhachHang","MaPhieuTra","LoaiBienDong","SoDiemThayDoi","ThoiGianBienDong")
        SELECT v_khach,p_ma_phieu,loai,luong,v_moc
        FROM (VALUES ('HOAN_DIEM',v_pt."SoDiemHoanLai"),('THU_HOI_DIEM',-v_pt."SoDiemThuHoi")) AS v(loai,luong)
        WHERE luong <> 0;
    END IF;
    UPDATE public."PHIEU_TRA_HANG" SET "TrangThai" = 'HOAN_TAT', "ThoiGianHoanTat" = v_moc,
        "MaQuanLyDuyet" = CASE WHEN v_pt."TrangThai" = 'CHO_QUAN_LY' THEN p_ma_nhan_vien END
    WHERE "MaPhieuTra" = p_ma_phieu;
    IF v_ds IS NOT NULL THEN
        UPDATE public."DOI_SOAT_GIAO_DICH" SET "TrangThaiNghiepVu" = 'HOAN_TAT',
            "KetQuaXuLy" = 'HOAN_TAT_TRA_HANG', "ThoiGianCapNhat" = v_moc
        WHERE "MaDoiSoat" = v_ds;
    END IF;
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien","NguonThaoTac","ThoiGianThaoTac","LoaiHanhDong","LoaiDoiTuong","MaDoiTuong")
    VALUES (p_ma_nhan_vien,'NGUOI_DUNG',v_moc,'HOAN_TAT_TRA_HANG','PHIEU_TRA_HANG',p_ma_phieu);
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_khoi_tao_hoan_tien_tra_hang(text,text,uuid),
    public.sp_ghi_nhan_hoan_tien_tra_hang(text,uuid,text,text,numeric,timestamptz,jsonb),
    public.sp_hoan_tat_tra_hang(text,text,uuid) FROM PUBLIC;
