-- UC-20, UC-21 | Kiểm đếm và chốt nhận là hai thao tác độc lập.
CREATE OR REPLACE PROCEDURE public.sp_nhan_chuyen_kho(
    p_ma_phieu text, p_ma_nhan_vien text, p_thao_tac text,
    p_theo_dong jsonb, p_hao_hut jsonb DEFAULT '{}'::jsonb
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_phieu public."PHIEU_CHUYEN_KHO"%ROWTYPE;
    v_dong record;
    v_vai_tro text;
    v_thoi_gian timestamptz;
    v_gia_tri jsonb;
    v_xu_ly jsonb;
    v_dem integer;
    v_mat integer;
    v_co_lech boolean := false;
BEGIN
    IF current_setting('transaction_isolation') <> 'read committed' THEN
        RAISE EXCEPTION USING ERRCODE = '25000', MESSAGE = 'Nhận chuyển yêu cầu READ COMMITTED.';
    END IF;
    IF p_thao_tac IS NULL OR p_thao_tac NOT IN ('KIEM_DEM', 'XAC_NHAN')
       OR jsonb_typeof(p_theo_dong) IS DISTINCT FROM 'object'
       OR jsonb_typeof(p_hao_hut) IS DISTINCT FROM 'object'
       OR (p_thao_tac = 'KIEM_DEM' AND p_hao_hut <> '{}'::jsonb) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Thao tác hoặc dữ liệu theo dòng không hợp lệ.';
    END IF;

    SELECT * INTO v_phieu FROM public."PHIEU_CHUYEN_KHO"
    WHERE "MaPhieuChuyen" = p_ma_phieu FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu chuyển không tồn tại.';
    END IF;
    PERFORM 1 FROM public."KHO_HANG"
    WHERE "MaKho" IN (v_phieu."MaKhoNguon", v_phieu."MaKhoDich")
    ORDER BY "MaKho" COLLATE "C" FOR NO KEY UPDATE;

    v_vai_tro := CASE WHEN p_thao_tac = 'XAC_NHAN'
        AND v_phieu."TrangThai" = 'CHO_XU_LY_CHENH_LECH' THEN 'VT03' ELSE 'VT04' END;
    PERFORM 1
    FROM public."TAI_KHOAN" AS a JOIN public."KHO_HANG" AS k USING ("MaChiNhanh")
    WHERE a."MaNhanVien" = p_ma_nhan_vien AND a."MaVaiTro" = v_vai_tro
      AND a."TrangThai" = 'HOAT_DONG' AND k."MaKho" = v_phieu."MaKhoDich"
    FOR SHARE OF a;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Tài khoản không có quyền thực hiện tại kho đích.';
    END IF;
    IF v_phieu."TrangThai" NOT IN ('DANG_VAN_CHUYEN', 'CHO_XU_LY_CHENH_LECH')
       OR v_phieu."ThoiGianXuat" IS NULL OR v_phieu."ThoiGianNhan" IS NOT NULL THEN
        RAISE EXCEPTION 'Phiếu chưa xuất hoặc đã nhận.';
    END IF;

    PERFORM 1 FROM public."CHI_TIET_CHUYEN_KHO"
    WHERE "MaPhieuChuyen" = p_ma_phieu ORDER BY "MaChiTietChuyen" FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Phiếu chuyển chưa có chi tiết.';
    END IF;
    PERFORM 1 FROM public."HANG_HOA" AS h
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
                  WHERE d."MaPhieuChuyen" = p_ma_phieu AND d."MaHangHoa" = h."MaHangHoa")
    ORDER BY h."MaHangHoa" COLLATE "C" FOR SHARE;
    PERFORM 1 FROM public."LO_HANG" AS l
    WHERE EXISTS (SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
                  WHERE d."MaPhieuChuyen" = p_ma_phieu
                    AND (d."MaHangHoa", d."MaLo") = (l."MaHangHoa", l."MaLo"))
    ORDER BY l."MaHangHoa" COLLATE "C", l."MaLo" COLLATE "C" FOR SHARE;
    -- Khóa hai kho ổn định tồn trong các đường ghi P01–P03.
    IF EXISTS (
        SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
        LEFT JOIN public."TON_KHO" AS dich USING ("MaChiTietChuyen")
        LEFT JOIN public."PHAN_BO_CHUYEN_KHO" AS pb USING ("MaChiTietChuyen")
        LEFT JOIN public."TON_KHO" AS nguon ON nguon."MaLanNhan" = pb."MaLanNhan"
        LEFT JOIN public."BIEN_DONG_KHO" AS b
          ON b."MaLanNhan" = pb."MaLanNhan" AND b."MaChiTietChuyen" = d."MaChiTietChuyen"
         AND b."LoaiBienDong" = 'XUAT_CHUYEN'
        WHERE d."MaPhieuChuyen" = p_ma_phieu
        GROUP BY d."MaChiTietChuyen", dich."MaLanNhan"
        HAVING d."SoLuongThucGui" IS NULL OR d."SoLuongThucNhan" IS NOT NULL
            OR d."MaLanKiemDemChot" IS NOT NULL OR dich."MaLanNhan" IS NOT NULL
            OR sum(pb."SoLuongPhanBo") IS DISTINCT FROM d."SoLuongThucGui"::bigint
            OR bool_or((nguon."MaKho", nguon."MaHangHoa", nguon."MaLo")
                        IS DISTINCT FROM (v_phieu."MaKhoNguon", d."MaHangHoa", d."MaLo")
                       OR b."SoLuongBienDong" IS DISTINCT FROM -pb."SoLuongPhanBo"
                       OR b."ThoiGianBienDong" IS DISTINCT FROM v_phieu."ThoiGianXuat")
    ) THEN
        RAISE EXCEPTION 'Dữ liệu thực gửi, phân bổ hoặc lần nhận của phiếu không hợp lệ.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM jsonb_object_keys(p_theo_dong || p_hao_hut) AS k(ma)
        WHERE NOT EXISTS (
            SELECT 1 FROM public."CHI_TIET_CHUYEN_KHO" AS d
            WHERE d."MaPhieuChuyen" = p_ma_phieu AND d."MaChiTietChuyen"::text = k.ma
        )
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Dữ liệu chứa mã dòng ngoài phiếu.';
    END IF;

    v_thoi_gian := clock_timestamp();
    IF v_thoi_gian < v_phieu."ThoiGianXuat" THEN
        RAISE EXCEPTION 'Thời điểm nhận sớm hơn thời điểm xuất.';
    END IF;
    FOR v_dong IN
        SELECT d.*, kd."MaLanKiemDem", kd."SoLuongKiemDem", kd."ThoiGianKiemDem"
        FROM public."CHI_TIET_CHUYEN_KHO" AS d
        LEFT JOIN LATERAL (
            SELECT k.* FROM public."KIEM_DEM_CHUYEN_KHO" AS k
            WHERE k."MaChiTietChuyen" = d."MaChiTietChuyen"
            ORDER BY k."ThoiGianKiemDem" DESC, k."MaLanKiemDem" DESC LIMIT 1
        ) AS kd ON true
        WHERE d."MaPhieuChuyen" = p_ma_phieu ORDER BY d."MaChiTietChuyen"
    LOOP
        v_gia_tri := p_theo_dong -> v_dong."MaChiTietChuyen"::text;
        IF jsonb_typeof(v_gia_tri) IS DISTINCT FROM 'number'
           OR v_gia_tri::text !~ '^[0-9]+$' THEN
            RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mỗi dòng cần một số nguyên không âm.';
        END IF;
        IF p_thao_tac = 'KIEM_DEM' THEN
            v_dem := v_gia_tri::text::integer;
            INSERT INTO public."KIEM_DEM_CHUYEN_KHO"
                ("MaChiTietChuyen", "MaNhanVien", "SoLuongKiemDem", "ThoiGianKiemDem")
            VALUES (v_dong."MaChiTietChuyen", p_ma_nhan_vien, v_dem, v_thoi_gian);
            IF v_dem <> v_dong."SoLuongThucGui" THEN
                v_co_lech := true;
                INSERT INTO public."CHENH_LECH_CHUYEN_KHO"
                    ("MaChiTietChuyen", "SoLuongThatThoat", "TrangThaiXuLy")
                VALUES (v_dong."MaChiTietChuyen", 0, 'CHO_XU_LY')
                ON CONFLICT ("MaChiTietChuyen") DO NOTHING;
            END IF;
            CONTINUE;
        END IF;

        IF v_gia_tri::text IS DISTINCT FROM v_dong."MaLanKiemDem"::text
           OR v_dong."ThoiGianKiemDem" < v_phieu."ThoiGianXuat"
           OR v_dong."ThoiGianKiemDem" > v_thoi_gian THEN
            RAISE EXCEPTION 'Phải xác nhận đúng lần kiểm đếm mới nhất của dòng %.', v_dong."MaChiTietChuyen";
        END IF;
        v_dem := v_dong."SoLuongKiemDem";
        v_mat := v_dong."SoLuongThucGui" - v_dem;
        v_xu_ly := p_hao_hut -> v_dong."MaChiTietChuyen"::text;
        IF v_mat < 0 OR (v_mat > 0 AND EXISTS (
            SELECT 1 FROM public."KIEM_DEM_CHUYEN_KHO" AS k
            WHERE k."MaChiTietChuyen" = v_dong."MaChiTietChuyen"
              AND k."SoLuongKiemDem" > v_dong."SoLuongThucGui"
        )) THEN
            RAISE EXCEPTION 'Dòng % nhận thừa, cần đối chiếu và kiểm đếm lại.', v_dong."MaChiTietChuyen";
        ELSIF v_mat > 0 THEN
            IF v_vai_tro <> 'VT03'
               OR (v_xu_ly -> 'that_thoat') IS DISTINCT FROM to_jsonb(v_mat)
               OR jsonb_typeof(v_xu_ly -> 'ly_do') IS DISTINCT FROM 'string'
               OR (v_xu_ly ->> 'ly_do') !~ '[^[:space:]]' THEN
                RAISE EXCEPTION 'Dòng % cần quản lý xác nhận đúng số thất thoát và lý do.', v_dong."MaChiTietChuyen";
            END IF;
        ELSIF v_xu_ly IS NOT NULL THEN
            RAISE EXCEPTION 'Dòng % đã đủ, dữ liệu hao hụt không hợp lệ.', v_dong."MaChiTietChuyen";
        END IF;

        UPDATE public."CHENH_LECH_CHUYEN_KHO"
        SET "SoLuongThatThoat" = v_mat, "LyDoChenhLech" = v_xu_ly ->> 'ly_do',
            "MaNVXuLy" = p_ma_nhan_vien, "ThoiGianXuLy" = v_thoi_gian, "TrangThaiXuLy" = 'DA_XU_LY'
        WHERE "MaChiTietChuyen" = v_dong."MaChiTietChuyen";
        IF v_mat > 0 AND NOT FOUND THEN
            RAISE EXCEPTION 'Dòng % thiếu hồ sơ chênh lệch.', v_dong."MaChiTietChuyen";
        END IF;

        UPDATE public."CHI_TIET_CHUYEN_KHO"
        SET "SoLuongThucNhan" = v_dem, "MaLanKiemDemChot" = v_dong."MaLanKiemDem"
        WHERE "MaChiTietChuyen" = v_dong."MaChiTietChuyen";
    END LOOP;

    IF p_thao_tac = 'XAC_NHAN' THEN
        WITH lan_nhan AS (
            INSERT INTO public."TON_KHO"
                ("MaKho", "MaHangHoa", "MaLo", "ThoiGianNhan", "SoLuongNhan", "SoLuongTon", "MaChiTietChuyen")
            SELECT v_phieu."MaKhoDich", "MaHangHoa", "MaLo", v_thoi_gian,
                   "SoLuongThucNhan", "SoLuongThucNhan", "MaChiTietChuyen"
            FROM public."CHI_TIET_CHUYEN_KHO"
            WHERE "MaPhieuChuyen" = p_ma_phieu AND "SoLuongThucNhan" > 0
            RETURNING "MaLanNhan", "SoLuongNhan"
        )
        INSERT INTO public."BIEN_DONG_KHO"
            ("MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong")
        SELECT "MaLanNhan", 'NHAN_CHUYEN', "SoLuongNhan", v_thoi_gian FROM lan_nhan;

        UPDATE public."PHIEU_CHUYEN_KHO"
        SET "TrangThai" = 'HOAN_TAT', "MaNVNhan" = p_ma_nhan_vien, "ThoiGianNhan" = v_thoi_gian
        WHERE "MaPhieuChuyen" = p_ma_phieu;
    ELSIF v_co_lech THEN
        UPDATE public."PHIEU_CHUYEN_KHO" SET "TrangThai" = 'CHO_XU_LY_CHENH_LECH'
        WHERE "MaPhieuChuyen" = p_ma_phieu;
    END IF;

    INSERT INTO public."NHAT_KY_HE_THONG"
        ("MaNhanVien", "NguonThaoTac", "ThoiGianThaoTac", "LoaiHanhDong", "LoaiDoiTuong", "MaDoiTuong")
    VALUES (p_ma_nhan_vien, 'NGUOI_DUNG', v_thoi_gian,
            CASE p_thao_tac WHEN 'KIEM_DEM' THEN 'KIEM_DEM_CHUYEN' ELSE 'XAC_NHAN_NHAN_CHUYEN' END,
            'PHIEU_CHUYEN_KHO', p_ma_phieu);
END;
$$;

REVOKE ALL ON PROCEDURE public.sp_nhan_chuyen_kho(text, text, text, jsonb, jsonb) FROM PUBLIC;
