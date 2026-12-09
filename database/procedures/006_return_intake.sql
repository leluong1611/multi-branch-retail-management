-- UC-25, BR-36–40, DEC-49/51/52 | Chỉ chốt thông tin tiếp nhận yêu cầu hợp lệ.
CREATE OR REPLACE PROCEDURE public.sp_tiep_nhan_tra_hang(
    p_ma_phieu_tra text, p_ma_hoa_don text, p_ma_nhan_vien text, p_ly_do text, p_phan_loai jsonb
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
    v_kho text;
    v_tien numeric;
    v_tien_du_kien numeric;
    v_diem_hien_co integer;
    v_diem_hoan bigint;
    v_diem_thu bigint;
    v_trang_thai text;
    v_moc timestamptz;
    v_ngay date;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Tiếp nhận trả hàng yêu cầu READ COMMITTED.';
    END IF;
    IF p_ma_phieu_tra IS NULL OR p_ma_phieu_tra !~ '[^[:space:]]' OR length(p_ma_phieu_tra) > 32
       OR p_ly_do IS NULL OR p_ly_do !~ '[^[:space:]]'
       OR jsonb_typeof(p_phan_loai) IS DISTINCT FROM 'array' OR p_phan_loai = '[]'::jsonb THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Cần mã phiếu, lý do và danh sách phân loại hàng trả.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM jsonb_array_elements(p_phan_loai) AS v(phan_loai)
        WHERE jsonb_typeof(phan_loai) <> 'object'
           OR jsonb_typeof(phan_loai -> 'dong_ban') IS DISTINCT FROM 'number'
           OR jsonb_typeof(phan_loai -> 'lan_nhan_goc') IS DISTINCT FROM 'number'
           OR jsonb_typeof(phan_loai -> 'so_luong') IS DISTINCT FROM 'number'
           OR (phan_loai ->> 'so_luong') !~ '^[1-9][0-9]*$'
           OR coalesce(phan_loai ->> 'tinh_trang', '') NOT IN ('NGUYEN_VEN', 'LOI_XAC_NHAN')
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Phân loại phải có dòng bán, lần nhận, số lượng dương và tình trạng hợp lệ.';
    END IF;

    SELECT * INTO v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn gốc không tồn tại.';
    END IF;
    SELECT "MaKho" INTO v_kho FROM public."KHO_HANG"
    WHERE "MaChiNhanh" = v_hd."MaChiNhanh" FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn gốc không xác định được kho của chi nhánh bán.';
    END IF;
    PERFORM 1 FROM public."TAI_KHOAN"
    WHERE "MaNhanVien" = p_ma_nhan_vien AND "MaVaiTro" = 'VT05'
      AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = v_hd."MaChiNhanh" FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên bán hàng đang hoạt động tại chi nhánh bán ban đầu.';
    END IF;
    IF v_hd."TrangThai" <> 'HOAN_TAT' OR v_hd."ThoiGianHoanTat" IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Chỉ tiếp nhận trả hóa đơn đã hoàn tất.';
    END IF;
    IF EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG" WHERE "MaHoaDonGoc" = p_ma_hoa_don) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hóa đơn đã có phiếu trả, cần tra cứu yêu cầu cũ.';
    END IF;

    PERFORM 1 FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don
    ORDER BY "MaChiTietHoaDon" FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn gốc không có dòng bán.';
    END IF;
    PERFORM 1 FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
    WHERE d."MaHoaDon" = p_ma_hoa_don ORDER BY pb."MaChiTietHoaDon", pb."MaLanNhan" FOR SHARE OF pb;
    PERFORM 1 FROM public."HANG_HOA" AS h WHERE EXISTS (
        SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d WHERE d."MaHoaDon" = p_ma_hoa_don AND d."MaHangHoa" = h."MaHangHoa"
    ) ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l WHERE EXISTS (
        SELECT 1 FROM public."PHAN_BO_BAN_HANG" AS pb
        JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
        JOIN public."TON_KHO" AS t USING ("MaLanNhan")
        WHERE d."MaHoaDon" = p_ma_hoa_don AND (t."MaHangHoa", t."MaLo") = (l."MaHangHoa", l."MaLo")
    ) ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."TON_KHO" AS t WHERE EXISTS (
        SELECT 1 FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
        WHERE d."MaHoaDon" = p_ma_hoa_don AND pb."MaLanNhan" = t."MaLanNhan"
    ) ORDER BY t."MaLanNhan" FOR SHARE;

    IF EXISTS (
        WITH tra AS (
            SELECT dong_ban, sum(so_luong) AS so_luong
            FROM jsonb_to_recordset(p_phan_loai) AS x(dong_ban bigint, so_luong integer)
            GROUP BY dong_ban
        ), ban AS (
            SELECT "MaChiTietHoaDon", "SoLuongBan" FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don
        )
        SELECT 1 FROM tra FULL JOIN ban ON ban."MaChiTietHoaDon" = tra.dong_ban
        WHERE ban."SoLuongBan"::bigint IS DISTINCT FROM tra.so_luong
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Phải trả đủ số lượng từng dòng của hóa đơn gốc.';
    END IF;
    IF EXISTS (
        WITH tra AS (
            SELECT dong_ban, lan_nhan_goc, sum(so_luong) AS so_luong
            FROM jsonb_to_recordset(p_phan_loai) AS x(dong_ban bigint, lan_nhan_goc bigint, so_luong integer)
            GROUP BY dong_ban, lan_nhan_goc
        ), ban AS (
            SELECT pb.*, t."MaKho", t."MaHangHoa", d."MaHangHoa" AS hang_ban
            FROM public."PHAN_BO_BAN_HANG" AS pb
            JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
            JOIN public."TON_KHO" AS t USING ("MaLanNhan")
            WHERE d."MaHoaDon" = p_ma_hoa_don
        )
        SELECT 1 FROM tra FULL JOIN ban ON (ban."MaChiTietHoaDon", ban."MaLanNhan") = (tra.dong_ban, tra.lan_nhan_goc)
        WHERE ban."SoLuongPhanBo"::bigint IS DISTINCT FROM tra.so_luong
           OR ban."MaKho" <> v_kho OR ban."MaHangHoa" <> ban.hang_ban
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Phân bổ trả phải khớp từng lần nhận của phân bổ bán gốc.';
    END IF;

    IF v_hd."MaKhachHang" IS NOT NULL THEN
        SELECT "SoDiemHienCo" INTO STRICT v_diem_hien_co FROM public."KHACH_HANG"
        WHERE "MaKhachHang" = v_hd."MaKhachHang" FOR SHARE;
    END IF;
    SELECT sum("SoLuongBan" * "DonGiaBan") - v_hd."SoDiemSuDung"::numeric * 100
    INTO v_tien_du_kien FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don;
    SELECT "SoTienThanhToan" INTO v_tien FROM public."THANH_TOAN"
    WHERE "MaHoaDon" = p_ma_hoa_don AND "KetQuaThanhToan" = 'THANH_CONG'
      AND "SoTienThanhToan" BETWEEN 0 AND 999999999999999999::numeric
      AND "ThoiGianThanhToan" <= v_hd."ThoiGianHoanTat" FOR SHARE;
    IF NOT FOUND OR v_tien IS DISTINCT FROM v_tien_du_kien THEN
        RAISE EXCEPTION 'Thanh toán thành công không khớp hóa đơn gốc.';
    END IF;
    PERFORM 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = p_ma_hoa_don ORDER BY "MaLichSuDiem" FOR SHARE;
    IF EXISTS (
        SELECT 1 FROM public."LICH_SU_DIEM"
        WHERE "MaHoaDon" = p_ma_hoa_don AND "MaKhachHang" IS DISTINCT FROM v_hd."MaKhachHang"
    ) THEN
        RAISE EXCEPTION 'Lịch sử điểm không khớp khách hàng của hóa đơn gốc.';
    END IF;
    SELECT coalesce(-sum("SoDiemThayDoi") FILTER (WHERE "LoaiBienDong" = 'SU_DUNG_DIEM'), 0),
           coalesce(sum("SoDiemThayDoi") FILTER (WHERE "LoaiBienDong" = 'TICH_DIEM'), 0)
    INTO v_diem_hoan, v_diem_thu FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = p_ma_hoa_don;
    IF v_diem_hoan <> v_hd."SoDiemSuDung" THEN
        RAISE EXCEPTION 'Lịch sử điểm sử dụng không khớp hóa đơn gốc.';
    END IF;

    v_trang_thai := CASE WHEN coalesce(v_diem_hien_co, 0)::bigint + v_diem_hoan < v_diem_thu
                          THEN 'CHO_QUAN_LY' ELSE 'DA_TIEP_NHAN' END;
    v_moc := clock_timestamp();
    IF v_moc < v_hd."ThoiGianHoanTat" OR v_moc > v_hd."ThoiGianHoanTat" + interval '72 hours' THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Thời điểm tiếp nhận ngoài hạn 72 giờ của hóa đơn.';
    END IF;
    v_ngay := (v_moc AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
    INSERT INTO public."PHIEU_TRA_HANG"
        ("MaPhieuTra", "MaHoaDonGoc", "MaNVTiepNhan", "ThoiGianTiepNhan", "LyDoTraHang",
         "SoTienHoanLai", "SoDiemHoanLai", "SoDiemThuHoi", "TrangThai")
    VALUES (p_ma_phieu_tra, p_ma_hoa_don, p_ma_nhan_vien, v_moc, p_ly_do,
            v_tien, v_diem_hoan, v_diem_thu, v_trang_thai);

    WITH phan_loai AS (
        SELECT dong_ban, lan_nhan_goc, tinh_trang, sum(so_luong)::integer AS so_luong
        FROM jsonb_to_recordset(p_phan_loai) AS x(dong_ban bigint, lan_nhan_goc bigint, tinh_trang text, so_luong integer)
        GROUP BY dong_ban, lan_nhan_goc, tinh_trang
    ), chi_tiet AS (
        INSERT INTO public."CHI_TIET_TRA_HANG" ("MaPhieuTra", "MaChiTietHoaDonGoc", "TinhTrangHangHoa", "SoLuongTra")
        SELECT p_ma_phieu_tra, dong_ban, tinh_trang, sum(so_luong)
        FROM phan_loai GROUP BY dong_ban, tinh_trang
        RETURNING "MaChiTietTra", "MaChiTietHoaDonGoc", "TinhTrangHangHoa"
    )
    INSERT INTO public."PHAN_BO_TRA_HANG" ("MaChiTietTra", "MaLanNhanGoc", "SoLuongTra", "SoLuongNhapLai")
    SELECT ct."MaChiTietTra", pl.lan_nhan_goc, pl.so_luong,
           CASE WHEN pl.tinh_trang = 'NGUYEN_VEN' AND h."TrangThai" = 'HOAT_DONG'
                  AND ((h."LoaiQuanLyHSD" = 'KHONG_HSD' AND l."HanSuDung" IS NULL)
                       OR (h."LoaiQuanLyHSD" = 'CO_HSD' AND isfinite(l."HanSuDung") AND l."HanSuDung" > v_ngay))
                THEN pl.so_luong ELSE 0 END
    FROM phan_loai AS pl JOIN chi_tiet AS ct
      ON (ct."MaChiTietHoaDonGoc", ct."TinhTrangHangHoa") = (pl.dong_ban, pl.tinh_trang)
    JOIN public."TON_KHO" AS t ON t."MaLanNhan" = pl.lan_nhan_goc
    JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
    JOIN public."LO_HANG" AS l USING ("MaHangHoa", "MaLo");

    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_moc, 'TIEP_NHAN_TRA_HANG', 'PHIEU_TRA_HANG', p_ma_phieu_tra);
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_tiep_nhan_tra_hang(text, text, text, text, jsonb) FROM PUBLIC;
