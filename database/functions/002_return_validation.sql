-- Trật tự chung cho ba procedure | hóa đơn, phiếu trả, kho, tài khoản.
CREATE OR REPLACE FUNCTION public.fn_khoa_phieu_tra(p_ma_phieu text, p_nv text, p_ghi_bang_chung boolean)
RETURNS public."PHIEU_TRA_HANG"
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hoa_don text;
    v_chi_nhanh text;
    v_pt public."PHIEU_TRA_HANG"%ROWTYPE;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Trả hàng yêu cầu READ COMMITTED.';
    END IF;
    SELECT "MaHoaDonGoc" INTO v_hoa_don FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = p_ma_phieu;
    SELECT "MaChiNhanh" INTO v_chi_nhanh FROM public."HOA_DON" WHERE "MaHoaDon" = v_hoa_don FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Phiếu trả hoặc hóa đơn gốc không tồn tại.'; END IF;
    SELECT * INTO v_pt FROM public."PHIEU_TRA_HANG"
    WHERE "MaPhieuTra" = p_ma_phieu AND "MaHoaDonGoc" = v_hoa_don FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Phiếu trả đã thay đổi.'; END IF;
    PERFORM 1 FROM public."KHO_HANG" WHERE "MaChiNhanh" = v_chi_nhanh FOR NO KEY UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Thiếu kho chi nhánh bán.'; END IF;
    PERFORM 1 FROM public."TAI_KHOAN" WHERE "MaNhanVien" = p_nv AND "MaChiNhanh" = v_chi_nhanh
      AND "TrangThai" = 'HOAT_DONG'
      AND (CASE WHEN p_ghi_bang_chung OR v_pt."TrangThai" = 'HOAN_TAT' THEN "MaVaiTro" IN ('VT03','VT05')
                WHEN v_pt."TrangThai" = 'CHO_QUAN_LY' THEN "MaVaiTro" = 'VT03' ELSE "MaVaiTro" = 'VT05' END)
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Tài khoản không có quyền xử lý phiếu trả tại chi nhánh bán.';
    END IF;
    RETURN v_pt;
END;
$$;

-- Trả về thanh toán gốc sau khi đối chiếu toàn bộ chứng từ và các số liệu đã chốt.
CREATE OR REPLACE FUNCTION public.fn_kiem_tra_phieu_tra(p_pt public."PHIEU_TRA_HANG", p_kiem_so_du boolean)
RETURNS public."THANH_TOAN"
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
    v_tt public."THANH_TOAN"%ROWTYPE;
    v_hoan bigint;
    v_thu bigint;
    v_so_du bigint := 0;
BEGIN
    SELECT * INTO STRICT v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = p_pt."MaHoaDonGoc";
    IF p_pt."TrangThai" NOT IN ('DA_TIEP_NHAN','CHO_QUAN_LY') OR v_hd."TrangThai" <> 'HOAN_TAT'
       OR NOT isfinite(p_pt."ThoiGianTiepNhan")
       OR p_pt."ThoiGianTiepNhan" NOT BETWEEN v_hd."ThoiGianHoanTat" AND v_hd."ThoiGianHoanTat" + interval '72 hours'
       OR p_pt."ThoiGianTiepNhan" > clock_timestamp()
       OR NOT EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = p_pt."MaPhieuTra"
           AND "LoaiDoiTuong" = 'PHIEU_TRA_HANG' AND "LoaiHanhDong" = 'TIEP_NHAN_TRA_HANG'
           AND "ThoiGianThaoTac" = p_pt."ThoiGianTiepNhan" AND "MaNhanVien" = p_pt."MaNVTiepNhan")
       OR EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG" WHERE "MaHoaDonGoc" = p_pt."MaHoaDonGoc"
                  AND "MaPhieuTra" <> p_pt."MaPhieuTra" AND "TrangThai" = 'HOAN_TAT') THEN
        RAISE EXCEPTION 'Phiếu trả hoặc mốc tiếp nhận không hợp lệ.';
    END IF;
    PERFORM 1 FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = v_hd."MaHoaDon"
    ORDER BY "MaChiTietHoaDon" FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Hóa đơn gốc thiếu chi tiết.'; END IF;
    PERFORM 1 FROM public."CHI_TIET_TRA_HANG" WHERE "MaPhieuTra" = p_pt."MaPhieuTra"
    ORDER BY "MaChiTietTra" FOR SHARE;
    PERFORM 1 FROM public."PHAN_BO_TRA_HANG" AS pb JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra")
    WHERE d."MaPhieuTra" = p_pt."MaPhieuTra" ORDER BY pb."MaChiTietTra", pb."MaLanNhanGoc" FOR SHARE OF pb;
    PERFORM 1 FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
    WHERE d."MaHoaDon" = v_hd."MaHoaDon" ORDER BY pb."MaChiTietHoaDon", pb."MaLanNhan" FOR SHARE OF pb;
    IF EXISTS (
        WITH ban AS (
            SELECT "MaChiTietHoaDon", "SoLuongBan" FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = v_hd."MaHoaDon"
        ), tra AS (
            SELECT "MaChiTietHoaDonGoc", sum("SoLuongTra") AS so_luong
            FROM public."CHI_TIET_TRA_HANG" WHERE "MaPhieuTra" = p_pt."MaPhieuTra" GROUP BY "MaChiTietHoaDonGoc"
        )
        SELECT 1 FROM ban FULL JOIN tra ON ban."MaChiTietHoaDon" = tra."MaChiTietHoaDonGoc"
        WHERE ban."SoLuongBan"::bigint IS DISTINCT FROM tra.so_luong
    ) OR EXISTS (
        SELECT 1 FROM public."CHI_TIET_TRA_HANG" AS d LEFT JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
        WHERE d."MaPhieuTra" = p_pt."MaPhieuTra" GROUP BY d."MaChiTietTra"
        HAVING sum(pb."SoLuongTra") IS DISTINCT FROM d."SoLuongTra"::bigint
            OR d."TinhTrangHangHoa" NOT IN ('NGUYEN_VEN','LOI_XAC_NHAN')
    ) OR EXISTS (
        WITH ban AS (
            SELECT pb.*, d."MaHangHoa" FROM public."PHAN_BO_BAN_HANG" AS pb
            JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon") WHERE d."MaHoaDon" = v_hd."MaHoaDon"
        ), tra AS (
            SELECT d."MaChiTietHoaDonGoc", pb."MaLanNhanGoc", sum(pb."SoLuongTra") AS so_luong
            FROM public."CHI_TIET_TRA_HANG" AS d JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
            WHERE d."MaPhieuTra" = p_pt."MaPhieuTra" GROUP BY d."MaChiTietHoaDonGoc", pb."MaLanNhanGoc"
        )
        SELECT 1 FROM ban FULL JOIN tra ON (ban."MaChiTietHoaDon", ban."MaLanNhan") = (tra."MaChiTietHoaDonGoc", tra."MaLanNhanGoc")
        LEFT JOIN public."TON_KHO" AS t ON t."MaLanNhan" = ban."MaLanNhan"
        LEFT JOIN public."KHO_HANG" AS k USING ("MaKho")
        WHERE ban."SoLuongPhanBo"::bigint IS DISTINCT FROM tra.so_luong
           OR (k."MaChiNhanh", t."MaHangHoa") IS DISTINCT FROM (v_hd."MaChiNhanh", ban."MaHangHoa")
    ) THEN RAISE EXCEPTION 'Tổng lượng trả hoặc phân bổ gốc không khớp.'; END IF;

    PERFORM 1 FROM public."HANG_HOA" AS h WHERE EXISTS (
        SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d WHERE d."MaHoaDon" = v_hd."MaHoaDon" AND d."MaHangHoa" = h."MaHangHoa"
    ) ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l WHERE EXISTS (
        SELECT 1 FROM public."PHAN_BO_TRA_HANG" AS pb JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra")
        JOIN public."TON_KHO" AS t ON t."MaLanNhan" = pb."MaLanNhanGoc"
        WHERE d."MaPhieuTra" = p_pt."MaPhieuTra" AND (t."MaHangHoa",t."MaLo") = (l."MaHangHoa",l."MaLo")
    ) ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."TON_KHO" AS t WHERE EXISTS (
        SELECT 1 FROM public."PHAN_BO_TRA_HANG" AS pb JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra")
        WHERE d."MaPhieuTra" = p_pt."MaPhieuTra" AND t."MaLanNhan" = pb."MaLanNhanGoc"
    ) ORDER BY t."MaLanNhan" FOR SHARE;
    IF p_kiem_so_du AND v_hd."MaKhachHang" IS NOT NULL THEN
        SELECT "SoDiemHienCo" INTO STRICT v_so_du FROM public."KHACH_HANG"
        WHERE "MaKhachHang" = v_hd."MaKhachHang" FOR UPDATE;
    END IF;
    SELECT * INTO v_tt FROM public."THANH_TOAN" WHERE "MaHoaDon" = p_pt."MaHoaDonGoc"
      AND "KetQuaThanhToan" = 'THANH_CONG' FOR SHARE;
    IF NOT FOUND OR v_tt."SoTienThanhToan" IS DISTINCT FROM p_pt."SoTienHoanLai"
       OR NOT p_pt."SoTienHoanLai" BETWEEN 0 AND 999999999999999999::numeric
       OR v_tt."SoTienThanhToan" IS DISTINCT FROM (
           SELECT sum("SoLuongBan" * "DonGiaBan") - v_hd."SoDiemSuDung"::numeric * 100
           FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = v_hd."MaHoaDon"
       ) THEN RAISE EXCEPTION 'Tiền hoàn không khớp thanh toán gốc.'; END IF;
    PERFORM 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = v_hd."MaHoaDon" ORDER BY "MaLichSuDiem" FOR SHARE;
    SELECT coalesce(-sum("SoDiemThayDoi") FILTER (WHERE "LoaiBienDong" = 'SU_DUNG_DIEM'), 0),
           coalesce(sum("SoDiemThayDoi") FILTER (WHERE "LoaiBienDong" = 'TICH_DIEM'), 0)
    INTO v_hoan, v_thu FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = v_hd."MaHoaDon";
    IF v_hoan <> p_pt."SoDiemHoanLai" OR v_hoan <> v_hd."SoDiemSuDung" OR v_thu <> p_pt."SoDiemThuHoi"
       OR EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = v_hd."MaHoaDon"
                  AND "MaKhachHang" IS DISTINCT FROM v_hd."MaKhachHang") THEN
        RAISE EXCEPTION 'Điểm hoàn hoặc thu hồi không khớp lịch sử hóa đơn.';
    END IF;
    IF p_kiem_so_du AND v_so_du + v_hoan < v_thu THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Số dư điểm không đủ thu hồi.';
    END IF;
    IF p_kiem_so_du AND v_so_du + v_hoan - v_thu > 2147483647 THEN
        RAISE EXCEPTION USING ERRCODE = '22003', MESSAGE = 'Số dư điểm sau trả vượt giới hạn lưu trữ.';
    END IF;
    IF p_kiem_so_du AND (
        EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaPhieuTra" = p_pt."MaPhieuTra")
        OR EXISTS (SELECT 1 FROM public."TON_KHO" AS t JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra")
                   WHERE d."MaPhieuTra" = p_pt."MaPhieuTra")
    ) THEN
        RAISE EXCEPTION 'Phiếu trả chưa hoàn tất đã có hiệu ứng điểm hoặc tồn kho.';
    END IF;
    RETURN v_tt;
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_hang_tra_du_dieu_kien(
    p_tinh_trang text, p_trang_thai text, p_loai_hsd text, p_hsd date, p_moc timestamptz
) RETURNS boolean
LANGUAGE sql IMMUTABLE SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
    SELECT coalesce(p_tinh_trang = 'NGUYEN_VEN' AND p_trang_thai = 'HOAT_DONG'
        AND ((p_loai_hsd = 'KHONG_HSD' AND p_hsd IS NULL)
             OR (p_loai_hsd = 'CO_HSD' AND isfinite(p_hsd) AND p_hsd > (p_moc AT TIME ZONE 'Asia/Ho_Chi_Minh')::date)), false)
$$;

-- MaYeuCau NULL dùng khi trigger cần tìm hồ sơ đúng nghĩa vụ; tại CALL dương phải có UUID.
CREATE OR REPLACE FUNCTION public.fn_bang_chung_hoan_tra(
    p_pt public."PHIEU_TRA_HANG", p_tt public."THANH_TOAN", p_ma_yeu_cau uuid, p_moc timestamptz
) RETURNS bigint
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_ds bigint;
BEGIN
    IF p_pt."SoTienHoanLai" > 0 THEN
        SELECT ds."MaDoiSoat" INTO v_ds FROM public."DOI_SOAT_GIAO_DICH" AS ds
        JOIN public."HOA_DON" AS h ON h."MaHoaDon" = ds."MaHoaDon"
        WHERE ds."MaPhieuTra" = p_pt."MaPhieuTra" AND ds."MaHoaDon" = p_pt."MaHoaDonGoc"
          AND ds."MaChiNhanh" = h."MaChiNhanh" AND ds."LoaiGiaoDich" = 'HOAN_TIEN_TRA_HANG'
          AND ds."KhoaNghiaVu" = p_pt."MaPhieuTra" || ':HOAN_TRA'
          AND (p_ma_yeu_cau IS NULL OR ds."MaYeuCau" = p_ma_yeu_cau)
          AND ds."MaDoiSoatGoc" IS NOT DISTINCT FROM p_tt."MaDoiSoat"
          AND ds."TrangThaiTien" = 'DA_THUC_HIEN' AND ds."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
          AND ds."ThoiGianCapNhat" < transaction_timestamp()
          AND ds."SoTienGiaoDich" = p_pt."SoTienHoanLai"
          AND ds."PhuongThucThanhToan" = p_tt."PhuongThucThanhToan"
          AND ds."ThoiGianThucHien" BETWEEN ds."ThoiGianKhoiTao" AND p_moc
          AND ds."BangChungDoiSoat" -> -1 ->> 'trang_thai_tien' = 'DA_THUC_HIEN'
          AND ds."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_hoan' = to_jsonb(p_pt."SoTienHoanLai")
          AND jsonb_typeof(ds."BangChungDoiSoat" -> -1 -> 'bang_chung') = 'object'
          AND ds."BangChungDoiSoat" -> -1 -> 'bang_chung' <> '{}'::jsonb FOR UPDATE OF ds;
        IF NOT FOUND THEN RAISE EXCEPTION 'Chưa có bằng chứng hoàn đủ tiền đúng phiếu và UUID.'; END IF;
    END IF;
    IF EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE ("KhoaNghiaVu" = p_pt."MaPhieuTra" || ':HOAN_TRA'
               OR ("MaPhieuTra" = p_pt."MaPhieuTra" AND "LoaiGiaoDich" = 'HOAN_TIEN_TRA_HANG'))
          AND "MaDoiSoat" IS DISTINCT FROM v_ds
          AND (p_pt."SoTienHoanLai" = 0 OR "TrangThaiTien" <> 'THAT_BAI'
               OR "MaQuanLyXacMinh" IS NULL OR "KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_HOAN_TIEN'
               OR jsonb_typeof("BangChungDoiSoat" -> -1 -> 'bang_chung') IS DISTINCT FROM 'object')
    ) THEN RAISE EXCEPTION 'Phiếu trả còn lượt hoàn tiền cần đối soát.'; END IF;
    RETURN v_ds;
END;
$$;

REVOKE ALL ON FUNCTION public.fn_khoa_phieu_tra(text,text,boolean),
    public.fn_kiem_tra_phieu_tra(public."PHIEU_TRA_HANG",boolean),
    public.fn_hang_tra_du_dieu_kien(text,text,text,date,timestamptz),
    public.fn_bang_chung_hoan_tra(public."PHIEU_TRA_HANG",public."THANH_TOAN",uuid,timestamptz) FROM PUBLIC;
