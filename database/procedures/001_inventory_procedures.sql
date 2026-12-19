-- P01 | UC-15, BR-07, BR-10, BR-13, BR-14, DEC-49
CREATE OR REPLACE PROCEDURE public.sp_xac_nhan_nhap_hang(p_ma_phieu text, p_ma_nhan_vien text)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_phieu public."PHIEU_NHAP"%ROWTYPE;
    v_thoi_gian timestamptz;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Xác nhận kho yêu cầu READ COMMITTED.';
    END IF;
    IF p_ma_phieu IS NULL OR p_ma_phieu !~ '[^[:space:]]' OR length(p_ma_phieu) > 32 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã phiếu không hợp lệ.';
    END IF;
    SELECT * INTO v_phieu FROM public."PHIEU_NHAP" WHERE "MaPhieuNhap" = p_ma_phieu FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu nhập không tồn tại.';
    END IF;

    PERFORM 1 FROM public."KHO_HANG" WHERE "MaKho" = v_phieu."MaKho" FOR NO KEY UPDATE;
    PERFORM 1
    FROM public."TAI_KHOAN" AS a
    JOIN public."KHO_HANG" AS k USING ("MaChiNhanh")
    WHERE a."MaNhanVien" = p_ma_nhan_vien AND a."MaVaiTro" = 'VT04'
      AND a."TrangThai" = 'HOAT_DONG' AND k."MaKho" = v_phieu."MaKho"
    FOR SHARE OF a;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên kho đang hoạt động tại chi nhánh nguồn.';
    END IF;
    IF v_phieu."TrangThai" = 'HOAN_TAT' THEN
        RAISE NOTICE 'Phiếu nhập đã hoàn tất.';
        RETURN;
    END IF;
    IF v_phieu."TrangThai" <> 'DA_LAP' THEN
        RAISE EXCEPTION 'Chỉ xác nhận phiếu nhập đã lập.';
    END IF;

    PERFORM 1 FROM public."CHI_TIET_PHIEU_NHAP"
    WHERE "MaPhieuNhap" = p_ma_phieu ORDER BY "MaChiTietNhap" FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu nhập chưa có chi tiết.';
    END IF;
    PERFORM 1 FROM public."HANG_HOA" AS h
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_PHIEU_NHAP" AS d
                  WHERE d."MaPhieuNhap" = p_ma_phieu AND d."MaHangHoa" = h."MaHangHoa")
    ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_PHIEU_NHAP" AS d
                  WHERE d."MaPhieuNhap" = p_ma_phieu
                    AND (d."MaHangHoa", d."MaLo") = (l."MaHangHoa", l."MaLo"))
    ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;

    IF EXISTS (
        SELECT 1 FROM public."CHI_TIET_PHIEU_NHAP" AS d
        LEFT JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
        LEFT JOIN public."LO_HANG" AS l USING ("MaHangHoa", "MaLo")
        WHERE d."MaPhieuNhap" = p_ma_phieu
          AND (h."MaHangHoa" IS NULL OR l."MaLo" IS NULL OR l."MaLo" !~ '[^[:space:]]'
               OR h."LoaiQuanLyHSD" = 'CO_HSD' AND NOT COALESCE(isfinite(l."HanSuDung"), false)
               OR h."LoaiQuanLyHSD" = 'KHONG_HSD' AND l."HanSuDung" IS NOT NULL)
    ) THEN
        RAISE EXCEPTION 'Hàng hóa, mã lô hoặc hạn sử dụng của phiếu nhập không hợp lệ.';
    END IF;

    v_thoi_gian := clock_timestamp();
    WITH lan_nhan AS (
        INSERT INTO public."TON_KHO"
            ("MaKho", "MaHangHoa", "MaLo", "ThoiGianNhan", "SoLuongNhan", "SoLuongTon", "MaChiTietNhap")
        SELECT v_phieu."MaKho", d."MaHangHoa", d."MaLo", v_thoi_gian,
               d."SoLuongNhap", d."SoLuongNhap", d."MaChiTietNhap"
        FROM public."CHI_TIET_PHIEU_NHAP" AS d
        WHERE d."MaPhieuNhap" = p_ma_phieu
        ORDER BY d."MaChiTietNhap"
        RETURNING "MaLanNhan", "SoLuongNhan"
    )
    INSERT INTO public."BIEN_DONG_KHO" ("MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong")
    SELECT "MaLanNhan", 'NHAP_KHO', "SoLuongNhan", v_thoi_gian FROM lan_nhan;

    UPDATE public."PHIEU_NHAP"
    SET "TrangThai" = 'HOAN_TAT', "ThoiGianXacNhan" = v_thoi_gian
    WHERE "MaPhieuNhap" = p_ma_phieu;
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_thoi_gian, 'XAC_NHAN_NHAP', 'PHIEU_NHAP', p_ma_phieu);
END;
$$;

-- P02 | Xuất kho thủ công theo lô đã chọn | UC-16, BR-06, BR-07, BR-15 đến BR-17
CREATE OR REPLACE PROCEDURE public.sp_xac_nhan_xuat_kho(p_ma_phieu text, p_ma_nhan_vien text, p_muc_dich text)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_phieu public."PHIEU_XUAT"%ROWTYPE;
    v_dong record;
    v_lan record;
    v_thoi_gian timestamptz;
    v_ngay date;
    v_con_lai integer;
    v_lay integer;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Xác nhận kho yêu cầu READ COMMITTED.';
    END IF;
    IF p_ma_phieu IS NULL OR p_ma_phieu !~ '[^[:space:]]' OR length(p_ma_phieu) > 32 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã phiếu không hợp lệ.';
    END IF;
    IF p_muc_dich IS NULL OR p_muc_dich NOT IN ('HUY_HET_HAN', 'HUY_HANG_HONG', 'XUAT_KHAC') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mục đích xuất thủ công không hợp lệ.';
    END IF;

    SELECT * INTO v_phieu FROM public."PHIEU_XUAT" WHERE "MaPhieuXuat" = p_ma_phieu FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu xuất không tồn tại.';
    END IF;
    PERFORM 1 FROM public."KHO_HANG" WHERE "MaKho" = v_phieu."MaKho" FOR NO KEY UPDATE;
    PERFORM 1
    FROM public."TAI_KHOAN" AS a
    JOIN public."KHO_HANG" AS k USING ("MaChiNhanh")
    WHERE a."MaNhanVien" = p_ma_nhan_vien AND a."MaVaiTro" = 'VT04'
      AND a."TrangThai" = 'HOAT_DONG' AND k."MaKho" = v_phieu."MaKho"
    FOR SHARE OF a;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên kho đang hoạt động tại chi nhánh nguồn.';
    END IF;
    IF v_phieu."TrangThai" = 'HOAN_TAT' THEN
        IF split_part(v_phieu."LyDoXuat", ': ', 1) <> p_muc_dich THEN
            RAISE EXCEPTION 'Phiếu xuất đã hoàn tất với mục đích khác hoặc chưa có mã mục đích.';
        END IF;
        RAISE NOTICE 'Phiếu xuất đã hoàn tất.';
        RETURN;
    END IF;
    IF v_phieu."TrangThai" <> 'DA_LAP' OR v_phieu."LyDoXuat" !~ '[^[:space:]]' THEN
        RAISE EXCEPTION 'Cần phiếu xuất đã lập, có lý do.';
    END IF;

    PERFORM 1 FROM public."CHI_TIET_PHIEU_XUAT"
    WHERE "MaPhieuXuat" = p_ma_phieu ORDER BY "MaChiTietXuat" FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu xuất chưa có chi tiết.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public."PHAN_BO_XUAT_KHO" AS pb
        JOIN public."CHI_TIET_PHIEU_XUAT" AS d USING ("MaChiTietXuat")
        WHERE d."MaPhieuXuat" = p_ma_phieu
    ) THEN
        RAISE EXCEPTION 'Phiếu xuất chưa hoàn tất đã có phân bổ.';
    END IF;
    PERFORM 1 FROM public."HANG_HOA" AS h
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_PHIEU_XUAT" AS d
                  WHERE d."MaPhieuXuat" = p_ma_phieu AND d."MaHangHoa" = h."MaHangHoa")
    ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_PHIEU_XUAT" AS d
                  WHERE d."MaPhieuXuat" = p_ma_phieu
                    AND (d."MaHangHoa", d."MaLo") = (l."MaHangHoa", l."MaLo"))
    ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."TON_KHO" AS t
    WHERE t."MaKho" = v_phieu."MaKho" AND EXISTS (
        SELECT 1 FROM public."CHI_TIET_PHIEU_XUAT" AS d
        WHERE d."MaPhieuXuat" = p_ma_phieu
          AND (d."MaHangHoa", d."MaLo") = (t."MaHangHoa", t."MaLo")
    ) ORDER BY t."MaLanNhan" FOR UPDATE;

    v_thoi_gian := clock_timestamp();
    v_ngay := (v_thoi_gian AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
    FOR v_dong IN
        SELECT d.*, h."LoaiQuanLyHSD", l."HanSuDung"
        FROM public."CHI_TIET_PHIEU_XUAT" AS d
        JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
        JOIN public."LO_HANG" AS l USING ("MaHangHoa", "MaLo")
        WHERE d."MaPhieuXuat" = p_ma_phieu
        ORDER BY d."MaChiTietXuat"
    LOOP
        IF v_dong."MaLo" !~ '[^[:space:]]'
           OR v_dong."LoaiQuanLyHSD" = 'CO_HSD' AND NOT COALESCE(isfinite(v_dong."HanSuDung"), false)
           OR v_dong."LoaiQuanLyHSD" = 'KHONG_HSD' AND v_dong."HanSuDung" IS NOT NULL
           OR p_muc_dich = 'HUY_HET_HAN' AND (v_dong."HanSuDung" IS NULL OR v_dong."HanSuDung" > v_ngay) THEN
            RAISE EXCEPTION 'Lô không phù hợp với mục đích xuất (dòng %).', v_dong."MaChiTietXuat";
        END IF;

        v_con_lai := v_dong."SoLuongXuat";
        FOR v_lan IN
            SELECT t."MaLanNhan", t."SoLuongTon" FROM public."TON_KHO" AS t
            WHERE t."MaKho" = v_phieu."MaKho"
              AND (t."MaHangHoa", t."MaLo") = (v_dong."MaHangHoa", v_dong."MaLo")
              AND t."SoLuongTon" > 0
              AND (
                  t."MaChiTietChuyen" IS NULL OR EXISTS (
                      SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS nguon
                      JOIN public."PHIEU_CHUYEN_KHO" AS p USING ("MaPhieuChuyen")
                      WHERE nguon."MaChiTietChuyen" = t."MaChiTietChuyen"
                        AND p."TrangThai" = 'HOAN_TAT' AND p."ThoiGianNhan" = t."ThoiGianNhan"
                        AND p."MaKhoDich" = t."MaKho"
                        AND (nguon."MaHangHoa", nguon."MaLo") = (t."MaHangHoa", t."MaLo")
                  )
              )
            ORDER BY t."ThoiGianNhan", t."MaLanNhan"
        LOOP
            v_lay := least(v_con_lai, v_lan."SoLuongTon");
            UPDATE public."TON_KHO" SET "SoLuongTon" = "SoLuongTon" - v_lay
            WHERE "MaLanNhan" = v_lan."MaLanNhan" AND "SoLuongTon" >= v_lay;
            IF NOT FOUND THEN
                RAISE EXCEPTION 'Tồn lần nhận thay đổi khi xuất kho.';
            END IF;
            INSERT INTO public."PHAN_BO_XUAT_KHO" ("MaChiTietXuat", "MaLanNhan", "SoLuongPhanBo")
            VALUES (v_dong."MaChiTietXuat", v_lan."MaLanNhan", v_lay);
            INSERT INTO public."BIEN_DONG_KHO"
                ("MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong", "MaChiTietXuat")
            VALUES (v_lan."MaLanNhan", 'XUAT_KHO', -v_lay, v_thoi_gian, v_dong."MaChiTietXuat");
            v_con_lai := v_con_lai - v_lay;
            EXIT WHEN v_con_lai = 0;
        END LOOP;
        IF v_con_lai <> 0 THEN
            RAISE EXCEPTION 'Không đủ tồn đúng kho, hàng và lô cho dòng xuất %.', v_dong."MaChiTietXuat";
        END IF;
    END LOOP;

    UPDATE public."PHIEU_XUAT"
    SET "TrangThai" = 'HOAN_TAT', "ThoiGianXacNhan" = v_thoi_gian,
        "LyDoXuat" = p_muc_dich || ': ' || v_phieu."LyDoXuat"
    WHERE "MaPhieuXuat" = p_ma_phieu;
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_thoi_gian, 'XAC_NHAN_XUAT', 'PHIEU_XUAT', p_ma_phieu);
END;
$$;

-- P03 | Chỉ xác nhận chặng xuất chuyển | UC-19, BR-09, BR-10, BR-19 đến BR-22, DEC-49, DEC-50
CREATE OR REPLACE PROCEDURE public.sp_xac_nhan_xuat_chuyen(
    p_ma_phieu text, p_ma_nhan_vien text, p_doi_lo jsonb DEFAULT '{}'::jsonb
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_phieu public."PHIEU_CHUYEN_KHO"%ROWTYPE;
    v_thoi_gian timestamptz;
    v_ngay date;
    v_so_lan_cap_nhat bigint;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Xác nhận kho yêu cầu READ COMMITTED.';
    END IF;
    IF p_ma_phieu IS NULL OR p_ma_phieu !~ '[^[:space:]]' OR length(p_ma_phieu) > 32 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã phiếu không hợp lệ.';
    END IF;
    IF p_doi_lo IS NULL OR jsonb_typeof(p_doi_lo) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Đổi lô phải là object mã dòng sang mã lô.';
    END IF;

    SELECT * INTO v_phieu FROM public."PHIEU_CHUYEN_KHO" WHERE "MaPhieuChuyen" = p_ma_phieu FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu chuyển không tồn tại.';
    END IF;
    IF v_phieu."MaKhoNguon" = v_phieu."MaKhoDich" THEN
        RAISE EXCEPTION 'Kho gửi và kho nhận phải khác nhau.';
    END IF;
    PERFORM 1 FROM public."KHO_HANG"
    WHERE "MaKho" IN (v_phieu."MaKhoNguon", v_phieu."MaKhoDich")
    ORDER BY "MaKho" COLLATE "C" FOR NO KEY UPDATE;
    PERFORM 1
    FROM public."TAI_KHOAN" AS a
    JOIN public."KHO_HANG" AS k USING ("MaChiNhanh")
    WHERE a."MaNhanVien" = p_ma_nhan_vien AND a."MaVaiTro" = 'VT04'
      AND a."TrangThai" = 'HOAT_DONG' AND k."MaKho" = v_phieu."MaKhoNguon"
    FOR SHARE OF a;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Cần nhân viên kho đang hoạt động tại chi nhánh nguồn.';
    END IF;
    PERFORM 1 FROM public."CHI_TIET_CHUYEN_KHO"
    WHERE "MaPhieuChuyen" = p_ma_phieu ORDER BY "MaChiTietChuyen" FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu chuyển chưa có chi tiết.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM jsonb_each(p_doi_lo) AS dc(key, value)
        LEFT JOIN public."CHI_TIET_CHUYEN_KHO" AS d
            ON d."MaPhieuChuyen" = p_ma_phieu AND d."MaChiTietChuyen"::text = dc.key
        WHERE d."MaChiTietChuyen" IS NULL OR jsonb_typeof(dc.value) <> 'string'
          OR (dc.value #>> '{}') !~ '[^[:space:]]' OR length(dc.value #>> '{}') > 32
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Dòng điều chỉnh hoặc mã lô mới không hợp lệ.';
    END IF;
    IF v_phieu."ThoiGianXuat" IS NOT NULL THEN
        IF v_phieu."TrangThai" NOT IN ('DANG_VAN_CHUYEN', 'CHO_XU_LY_CHENH_LECH', 'HOAN_TAT')
           OR v_phieu."MaNVXuat" IS DISTINCT FROM p_ma_nhan_vien
           OR EXISTS (
               SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
               WHERE d."MaPhieuChuyen" = p_ma_phieu AND p_doi_lo ? d."MaChiTietChuyen"::text
                 AND p_doi_lo ->> d."MaChiTietChuyen"::text <> d."MaLo"
           ) THEN
            RAISE EXCEPTION 'Phiếu đã xuất chuyển. Không thể thay người hoặc lô đã gửi.';
        END IF;
        RAISE NOTICE 'Phiếu đã xuất chuyển.';
        RETURN;
    END IF;
    IF v_phieu."TrangThai" <> 'DA_LAP' OR EXISTS (
        SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
        LEFT JOIN public."PHAN_BO_CHUYEN_KHO" AS pb USING ("MaChiTietChuyen")
        WHERE d."MaPhieuChuyen" = p_ma_phieu AND (
            num_nonnulls(d."SoLuongThucGui", d."SoLuongThucNhan", d."MaLanKiemDemChot") > 0
            OR pb."MaLanNhan" IS NOT NULL
        )
    ) THEN
        RAISE EXCEPTION 'Phiếu chuyển phải ở trạng thái đã lập và chưa có hiệu ứng xuất hoặc nhận.';
    END IF;

    PERFORM 1 FROM public."HANG_HOA" AS h
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
                  WHERE d."MaPhieuChuyen" = p_ma_phieu AND d."MaHangHoa" = h."MaHangHoa")
    ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
                  WHERE d."MaPhieuChuyen" = p_ma_phieu AND d."MaHangHoa" = l."MaHangHoa")
    ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."TON_KHO" AS t
    WHERE t."MaKho" = v_phieu."MaKhoNguon" AND EXISTS (
        SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
        WHERE d."MaPhieuChuyen" = p_ma_phieu AND d."MaHangHoa" = t."MaHangHoa"
    ) ORDER BY t."MaLanNhan" FOR UPDATE;

    v_thoi_gian := clock_timestamp();
    v_ngay := (v_thoi_gian AT TIME ZONE 'Asia/Ho_Chi_Minh')::date;
    IF EXISTS (
        SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
        LEFT JOIN public."LO_HANG" AS l ON l."MaHangHoa" = d."MaHangHoa"
            AND l."MaLo" = COALESCE(p_doi_lo ->> d."MaChiTietChuyen"::text, d."MaLo")
        WHERE d."MaPhieuChuyen" = p_ma_phieu AND (l."MaLo" IS NULL OR l."MaLo" !~ '[^[:space:]]')
    ) THEN
        RAISE EXCEPTION 'Lô điều chỉnh không thuộc mặt hàng của dòng chuyển.';
    END IF;

    INSERT INTO public."LICH_SU_DOI_LO_CHUYEN_KHO"
        ("MaChiTietChuyen", "MaNhanVien", "MaHangHoa", "MaLoTruoc", "MaLoSau", "ThoiGianDoi")
    SELECT d."MaChiTietChuyen", p_ma_nhan_vien, d."MaHangHoa", d."MaLo",
           p_doi_lo ->> d."MaChiTietChuyen"::text, v_thoi_gian
    FROM public."CHI_TIET_CHUYEN_KHO" AS d
    WHERE d."MaPhieuChuyen" = p_ma_phieu
      AND (p_doi_lo ->> d."MaChiTietChuyen"::text) <> d."MaLo";
    UPDATE public."CHI_TIET_CHUYEN_KHO" AS d
    SET "MaLo" = p_doi_lo ->> d."MaChiTietChuyen"::text
    WHERE d."MaPhieuChuyen" = p_ma_phieu
      AND (p_doi_lo ->> d."MaChiTietChuyen"::text) <> d."MaLo";

    -- Chọn phần đầu của tồn khả dụng theo FEFO/FIFO cho toàn bộ nhu cầu của từng hàng.
    WITH nhu_cau AS (
        SELECT "MaHangHoa", sum("SoLuongYeuCau") AS "Tong"
        FROM public."CHI_TIET_CHUYEN_KHO" WHERE "MaPhieuChuyen" = p_ma_phieu
        GROUP BY "MaHangHoa"
    ), xep_lan_nhan AS (
        SELECT t."MaLanNhan", t."MaHangHoa", t."MaLo", t."SoLuongTon", n."Tong",
               COALESCE(sum(t."SoLuongTon") OVER (
                   PARTITION BY t."MaHangHoa" ORDER BY l."HanSuDung" NULLS LAST, t."ThoiGianNhan", t."MaLanNhan"
                   ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
               ), 0) AS "TonTruoc"
        FROM public."TON_KHO" AS t
        JOIN nhu_cau AS n USING ("MaHangHoa")
        JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
        JOIN public."LO_HANG" AS l USING ("MaHangHoa", "MaLo")
        WHERE t."MaKho" = v_phieu."MaKhoNguon" AND t."SoLuongTon" > 0
          AND l."MaLo" ~ '[^[:space:]]'
          AND ((h."LoaiQuanLyHSD" = 'CO_HSD' AND isfinite(l."HanSuDung") AND l."HanSuDung" > v_ngay)
               OR (h."LoaiQuanLyHSD" = 'KHONG_HSD' AND l."HanSuDung" IS NULL))
          AND (
            t."MaChiTietChuyen" IS NULL OR EXISTS (
                SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS nguon
                JOIN public."PHIEU_CHUYEN_KHO" AS p USING ("MaPhieuChuyen")
                WHERE nguon."MaChiTietChuyen" = t."MaChiTietChuyen"
                  AND p."TrangThai" = 'HOAN_TAT' AND p."ThoiGianNhan" = t."ThoiGianNhan"
                  AND p."MaKhoDich" = t."MaKho"
                  AND (nguon."MaHangHoa", nguon."MaLo") = (t."MaHangHoa", t."MaLo")
            )
        )
    ), lan_da_chon AS (
        SELECT *, least("SoLuongTon", "Tong" - "TonTruoc") AS "LuongChon"
        FROM xep_lan_nhan WHERE "TonTruoc" < "Tong"
    ), khoang_lan AS (
        SELECT *, sum("LuongChon") OVER (
            PARTITION BY "MaHangHoa", "MaLo" ORDER BY "TonTruoc"
            ROWS UNBOUNDED PRECEDING
        ) AS "Den"
        FROM lan_da_chon
    ), khoang_dong AS (
        SELECT d."MaChiTietChuyen", d."MaHangHoa", d."MaLo", d."SoLuongYeuCau",
               sum(d."SoLuongYeuCau") OVER (
                   PARTITION BY d."MaHangHoa", d."MaLo" ORDER BY d."MaChiTietChuyen"
                   ROWS UNBOUNDED PRECEDING
               ) AS "Den"
        FROM public."CHI_TIET_CHUYEN_KHO" AS d WHERE d."MaPhieuChuyen" = p_ma_phieu
    )
    -- Giao của hai khoảng lũy kế cùng lô phân bổ từng lần nhận vào từng dòng phiếu.
    INSERT INTO public."PHAN_BO_CHUYEN_KHO" ("MaChiTietChuyen", "MaLanNhan", "SoLuongPhanBo")
    SELECT d."MaChiTietChuyen", l."MaLanNhan",
           least(d."Den", l."Den") - greatest(d."Den" - d."SoLuongYeuCau", l."Den" - l."LuongChon")
    FROM khoang_dong AS d JOIN khoang_lan AS l USING ("MaHangHoa", "MaLo")
    WHERE d."Den" > l."Den" - l."LuongChon" AND l."Den" > d."Den" - d."SoLuongYeuCau";

    IF EXISTS (
        SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
        LEFT JOIN public."PHAN_BO_CHUYEN_KHO" AS pb USING ("MaChiTietChuyen")
        WHERE d."MaPhieuChuyen" = p_ma_phieu
        GROUP BY d."MaChiTietChuyen"
        HAVING COALESCE(sum(pb."SoLuongPhanBo"), 0) <> d."SoLuongYeuCau"
    ) THEN
        RAISE EXCEPTION 'Không đủ tồn FEFO/FIFO theo các dòng và lô đã chọn. Kiểm tra hoặc tách dòng theo lô trước khi xuất.';
    END IF;

    WITH xuat_theo_lan AS (
        SELECT pb."MaLanNhan", sum(pb."SoLuongPhanBo") AS "SoLuong"
        FROM public."PHAN_BO_CHUYEN_KHO" AS pb JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
        WHERE d."MaPhieuChuyen" = p_ma_phieu
        GROUP BY pb."MaLanNhan"
    )
    UPDATE public."TON_KHO" AS t SET "SoLuongTon" = t."SoLuongTon" - x."SoLuong"
    FROM xuat_theo_lan AS x
    WHERE t."MaLanNhan" = x."MaLanNhan" AND t."SoLuongTon" >= x."SoLuong";
    GET DIAGNOSTICS v_so_lan_cap_nhat = ROW_COUNT;
    IF v_so_lan_cap_nhat <> (
        SELECT count(DISTINCT pb."MaLanNhan")
        FROM public."PHAN_BO_CHUYEN_KHO" AS pb JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
        WHERE d."MaPhieuChuyen" = p_ma_phieu
    ) THEN
        RAISE EXCEPTION 'Tồn lần nhận thay đổi khi xuất chuyển.';
    END IF;

    INSERT INTO public."BIEN_DONG_KHO"
        ("MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong", "MaChiTietChuyen")
    SELECT pb."MaLanNhan", 'XUAT_CHUYEN', -pb."SoLuongPhanBo", v_thoi_gian, d."MaChiTietChuyen"
    FROM public."PHAN_BO_CHUYEN_KHO" AS pb JOIN public."CHI_TIET_CHUYEN_KHO" AS d USING ("MaChiTietChuyen")
    WHERE d."MaPhieuChuyen" = p_ma_phieu;

    UPDATE public."CHI_TIET_CHUYEN_KHO"
    SET "SoLuongThucGui" = "SoLuongYeuCau" WHERE "MaPhieuChuyen" = p_ma_phieu;
    UPDATE public."PHIEU_CHUYEN_KHO"
    SET "TrangThai" = 'DANG_VAN_CHUYEN', "MaNVXuat" = p_ma_nhan_vien, "ThoiGianXuat" = v_thoi_gian
    WHERE "MaPhieuChuyen" = p_ma_phieu;
    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_thoi_gian, 'XAC_NHAN_XUAT_CHUYEN', 'PHIEU_CHUYEN_KHO', p_ma_phieu);
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_xac_nhan_nhap_hang(text, text),
    public.sp_xac_nhan_xuat_kho(text, text, text),
    public.sp_xac_nhan_xuat_chuyen(text, text, jsonb) FROM PUBLIC;
