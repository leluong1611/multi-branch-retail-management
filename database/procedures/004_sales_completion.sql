-- UC-23, UC-27 | Pha nghiệp vụ chạy sau khi bằng chứng tiền đã commit riêng.
CREATE OR REPLACE PROCEDURE public.sp_hoan_tat_ban_hang(
    p_ma_hoa_don text, p_ma_nhan_vien text, p_ma_yeu_cau uuid DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
    v_ds public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_kho text;
    v_khoa text;
    v_tien numeric;
    v_moc timestamptz;
    v_ngay date;
    v_dong record;
    v_lan record;
    v_con integer;
    v_lay integer;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Hoàn tất bán yêu cầu READ COMMITTED.';
    END IF;
    SELECT * INTO v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn không tồn tại.';
    END IF;
    SELECT "MaKho" INTO v_kho FROM public."KHO_HANG"
    WHERE "MaChiNhanh" = v_hd."MaChiNhanh" AND "TrangThai" = 'HOAT_DONG' FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Chi nhánh thiếu kho đang hoạt động.';
    END IF;
    PERFORM 1 FROM public."TAI_KHOAN"
    WHERE "MaNhanVien" = p_ma_nhan_vien AND "MaVaiTro" = 'VT05'
      AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = v_hd."MaChiNhanh" FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên bán hàng đang hoạt động tại chi nhánh hóa đơn.';
    END IF;
    IF v_hd."TrangThai" = 'HOAN_TAT' THEN
        PERFORM 1 FROM public."THANH_TOAN" AS tt LEFT JOIN public."DOI_SOAT_GIAO_DICH" AS ds USING ("MaDoiSoat")
        WHERE tt."MaHoaDon" = p_ma_hoa_don AND tt."KetQuaThanhToan" = 'THANH_CONG'
          AND ((tt."SoTienThanhToan" = 0 AND p_ma_yeu_cau IS NULL)
               OR (tt."SoTienThanhToan" > 0 AND ds."MaYeuCau" = p_ma_yeu_cau AND ds."MaHoaDon" = p_ma_hoa_don));
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Hóa đơn đã hoàn tất với thông tin thanh toán khác.';
        END IF;
        RAISE NOTICE 'Hóa đơn đã hoàn tất.';
        RETURN;
    END IF;
    IF v_hd."TrangThai" <> 'DA_LAP' OR EXISTS (
        SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = p_ma_hoa_don AND "KetQuaThanhToan" = 'THANH_CONG'
    ) THEN
        RAISE EXCEPTION 'Hóa đơn không ở trạng thái có thể hoàn tất.';
    END IF;

    PERFORM 1 FROM public."CHI_TIET_HOA_DON"
    WHERE "MaHoaDon" = p_ma_hoa_don ORDER BY "MaChiTietHoaDon" FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hóa đơn chưa có chi tiết.';
    END IF;
    SELECT sum("SoLuongBan" * "DonGiaBan") - v_hd."SoDiemSuDung"::numeric * 100
    INTO v_tien FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = p_ma_hoa_don;
    IF v_tien < 0 OR v_tien > 999999999999999999::numeric THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Số tiền sau giảm điểm không hợp lệ.';
    END IF;
    PERFORM 1 FROM public."HANG_HOA" AS h WHERE EXISTS (
        SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d
        WHERE d."MaHoaDon" = p_ma_hoa_don AND d."MaHangHoa" = h."MaHangHoa"
    ) ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l WHERE EXISTS (
        SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d
        WHERE d."MaHoaDon" = p_ma_hoa_don AND d."MaHangHoa" = l."MaHangHoa"
    ) ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."TON_KHO" AS t WHERE t."MaKho" = v_kho AND EXISTS (
        SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d
        WHERE d."MaHoaDon" = p_ma_hoa_don AND d."MaHangHoa" = t."MaHangHoa"
    ) ORDER BY t."MaLanNhan" FOR UPDATE;
    IF v_hd."MaKhachHang" IS NOT NULL THEN
        PERFORM 1 FROM public."KHACH_HANG" WHERE "MaKhachHang" = v_hd."MaKhachHang"
          AND "SoDiemHienCo" >= v_hd."SoDiemSuDung" FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Số dư điểm không đủ.';
        END IF;
    END IF;

    v_khoa := p_ma_hoa_don || ':NHAN';
    IF v_tien > 0 THEN
        SELECT * INTO v_ds FROM public."DOI_SOAT_GIAO_DICH"
        WHERE "MaYeuCau" = p_ma_yeu_cau AND "MaHoaDon" = p_ma_hoa_don AND "KhoaNghiaVu" = v_khoa
          AND "MaChiNhanh" = v_hd."MaChiNhanh" AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN'
          AND "TrangThaiTien" = 'DA_THUC_HIEN' AND "TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
          AND "SoTienGiaoDich" = v_tien AND "PhuongThucThanhToan" IN ('TIEN_MAT', 'CHUYEN_KHOAN')
          AND "ThoiGianThucHien" >= "ThoiGianKhoiTao" AND "ThoiGianThucHien" <= clock_timestamp()
          AND "BangChungDoiSoat" -> -1 ->> 'trang_thai_tien' = 'DA_THUC_HIEN'
          AND "BangChungDoiSoat" -> -1 -> 'so_tien_thuc_nhan' = to_jsonb(v_tien)
          AND jsonb_typeof("BangChungDoiSoat" -> -1 -> 'bang_chung') = 'object'
          AND "BangChungDoiSoat" -> -1 -> 'bang_chung' <> '{}'::jsonb
        FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Chưa có bằng chứng nhận đủ tiền đúng hóa đơn và UUID.';
        END IF;
    ELSIF p_ma_yeu_cau IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Hóa đơn 0 đồng không dùng UUID thu tiền.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE ("KhoaNghiaVu" = v_khoa OR ("MaHoaDon" = p_ma_hoa_don AND "LoaiGiaoDich" = 'NHAN_TIEN_BAN'))
          AND "MaDoiSoat" IS DISTINCT FROM v_ds."MaDoiSoat"
          AND ("TrangThaiTien" <> 'THAT_BAI' OR "MaQuanLyXacMinh" IS NULL
               OR "KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_NHAN_TIEN')
    ) OR EXISTS (
        SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = p_ma_hoa_don AND "KetQuaThanhToan" = 'CHO_DOI_SOAT'
    ) THEN
        RAISE EXCEPTION 'Hóa đơn còn lượt thanh toán cần đối soát.';
    END IF;

    v_moc := clock_timestamp();
    v_ngay := (v_moc AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
    FOR v_dong IN
        SELECT d.*, h."LoaiQuanLyHSD", h."TrangThai" AS trang_thai_hang
        FROM public."CHI_TIET_HOA_DON" AS d JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
        WHERE d."MaHoaDon" = p_ma_hoa_don ORDER BY d."MaChiTietHoaDon"
    LOOP
        IF v_dong.trang_thai_hang <> 'HOAT_DONG'
           OR v_dong."SoLuongBan" <= 0 OR NOT v_dong."DonGiaBan" BETWEEN 0 AND 999999999999999999::numeric THEN
            RAISE EXCEPTION 'Dòng bán % có hàng, giá lịch sử hoặc số lượng không hợp lệ.', v_dong."MaChiTietHoaDon";
        END IF;
        v_con := v_dong."SoLuongBan";
        FOR v_lan IN
            SELECT t."MaLanNhan", t."SoLuongTon"
            FROM public."TON_KHO" AS t JOIN public."LO_HANG" AS l USING ("MaHangHoa", "MaLo")
            LEFT JOIN public."CHI_TIET_PHIEU_NHAP" AS dn USING ("MaChiTietNhap")
            LEFT JOIN public."PHIEU_NHAP" AS pn USING ("MaPhieuNhap")
            LEFT JOIN public."CHI_TIET_CHUYEN_KHO" AS dc USING ("MaChiTietChuyen")
            LEFT JOIN public."PHIEU_CHUYEN_KHO" AS pc USING ("MaPhieuChuyen")
            LEFT JOIN public."CHI_TIET_TRA_HANG" AS dt USING ("MaChiTietTra")
            LEFT JOIN public."PHIEU_TRA_HANG" AS pt USING ("MaPhieuTra")
            LEFT JOIN public."HOA_DON" AS hd ON hd."MaHoaDon" = pt."MaHoaDonGoc"
            LEFT JOIN public."TON_KHO" AS g ON g."MaLanNhan" = t."MaLanNhanGoc"
            WHERE t."MaKho" = v_kho AND t."MaHangHoa" = v_dong."MaHangHoa"
              AND t."SoLuongTon" > 0 AND t."ThoiGianNhan" <= v_moc AND l."MaLo" ~ '[^[:space:]]'
              AND ((v_dong."LoaiQuanLyHSD" = 'CO_HSD' AND isfinite(l."HanSuDung") AND l."HanSuDung" > v_ngay)
                   OR (v_dong."LoaiQuanLyHSD" = 'KHONG_HSD' AND l."HanSuDung" IS NULL))
              AND (
                  (pn."TrangThai" = 'HOAN_TAT' AND pn."ThoiGianXacNhan" = t."ThoiGianNhan"
                   AND (pn."MaKho", dn."MaHangHoa", dn."MaLo", dn."SoLuongNhap")
                       = (t."MaKho", t."MaHangHoa", t."MaLo", t."SoLuongNhan"))
                  OR (pc."TrangThai" = 'HOAN_TAT' AND pc."ThoiGianNhan" = t."ThoiGianNhan"
                      AND (pc."MaKhoDich", dc."MaHangHoa", dc."MaLo") = (t."MaKho", t."MaHangHoa", t."MaLo")
                      AND dc."SoLuongThucNhan" = t."SoLuongNhan")
                  OR (pt."TrangThai" = 'HOAN_TAT' AND pt."ThoiGianHoanTat" = t."ThoiGianNhan"
                      AND hd."MaChiNhanh" = v_hd."MaChiNhanh"
                      AND (g."MaKho", g."MaHangHoa", g."MaLo") = (t."MaKho", t."MaHangHoa", t."MaLo")
                      AND EXISTS (SELECT 1 FROM public."PHAN_BO_TRA_HANG" AS pb
                                  WHERE pb."MaChiTietTra" = t."MaChiTietTra" AND pb."MaLanNhanGoc" = t."MaLanNhanGoc"
                                    AND pb."SoLuongNhapLai" = t."SoLuongNhan"))
              )
            ORDER BY l."HanSuDung" NULLS LAST, t."ThoiGianNhan", t."MaLanNhan"
        LOOP
            v_lay := least(v_con, v_lan."SoLuongTon");
            UPDATE public."TON_KHO" SET "SoLuongTon" = "SoLuongTon" - v_lay
            WHERE "MaLanNhan" = v_lan."MaLanNhan" AND "SoLuongTon" >= v_lay;
            IF NOT FOUND THEN
                RAISE EXCEPTION 'Tồn thay đổi khi bán.';
            END IF;
            INSERT INTO public."PHAN_BO_BAN_HANG" ("MaChiTietHoaDon", "MaLanNhan", "SoLuongPhanBo")
            VALUES (v_dong."MaChiTietHoaDon", v_lan."MaLanNhan", v_lay);
            INSERT INTO public."BIEN_DONG_KHO"
                ("MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong", "MaChiTietHoaDon")
            VALUES (v_lan."MaLanNhan", 'XUAT_BAN', -v_lay, v_moc, v_dong."MaChiTietHoaDon");
            v_con := v_con - v_lay;
            EXIT WHEN v_con = 0;
        END LOOP;
        IF v_con <> 0 THEN
            RAISE EXCEPTION 'Không đủ tồn có thể bán cho dòng %.', v_dong."MaChiTietHoaDon";
        END IF;
    END LOOP;

    INSERT INTO public."THANH_TOAN"
        ("MaHoaDon", "PhuongThucThanhToan", "SoTienThanhToan", "ThoiGianThanhToan", "KetQuaThanhToan", "MaDoiSoat")
    VALUES (p_ma_hoa_don, v_ds."PhuongThucThanhToan", v_tien, coalesce(v_ds."ThoiGianThucHien", v_moc),
            'THANH_CONG', v_ds."MaDoiSoat");
    IF v_hd."SoDiemSuDung" > 0 THEN
        UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = "SoDiemHienCo" - v_hd."SoDiemSuDung"
        WHERE "MaKhachHang" = v_hd."MaKhachHang";
        INSERT INTO public."LICH_SU_DIEM"
            ("MaKhachHang", "MaHoaDon", "LoaiBienDong", "SoDiemThayDoi", "ThoiGianBienDong")
        VALUES (v_hd."MaKhachHang", p_ma_hoa_don, 'SU_DUNG_DIEM', -v_hd."SoDiemSuDung", v_moc);
    END IF;
    UPDATE public."HOA_DON" SET "TrangThai" = 'HOAN_TAT', "ThoiGianHoanTat" = v_moc
    WHERE "MaHoaDon" = p_ma_hoa_don;
    IF v_ds."MaDoiSoat" IS NOT NULL THEN
        UPDATE public."DOI_SOAT_GIAO_DICH"
        SET "TrangThaiNghiepVu" = 'HOAN_TAT', "KetQuaXuLy" = 'HOAN_TAT_BAN_HANG', "ThoiGianCapNhat" = v_moc
        WHERE "MaDoiSoat" = v_ds."MaDoiSoat";
    END IF;
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_moc, 'HOAN_TAT_BAN_HANG', 'HOA_DON', p_ma_hoa_don);
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_hoan_tat_ban_hang(text, text, uuid) FROM PUBLIC;
