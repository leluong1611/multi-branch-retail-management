CREATE OR REPLACE FUNCTION public.fn_bao_ve_noi_dung_hoa_don()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_cu text;
    v_moi text;
    v_tien numeric;
BEGIN
    IF TG_TABLE_NAME = 'HOA_DON' AND TG_OP = 'INSERT' THEN
        IF NEW."TrangThai" = 'HOAN_TAT' THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Không được tạo hóa đơn ở trạng thái hoàn tất.';
        END IF;
        RETURN NEW;
    END IF;
    IF TG_OP <> 'INSERT' THEN v_cu := OLD."MaHoaDon"; END IF;
    IF TG_OP <> 'DELETE' THEN v_moi := NEW."MaHoaDon"; END IF;

    IF TG_TABLE_NAME = 'CHI_TIET_HOA_DON' THEN
        -- UPDATE/DELETE đã khóa dòng con. NOWAIT tránh chờ ngược thứ tự đầu phiếu → dòng.
        PERFORM 1 FROM public."HOA_DON"
        WHERE "MaHoaDon" IN (v_cu, v_moi)
        ORDER BY "MaHoaDon" COLLATE "C" FOR UPDATE NOWAIT;
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD."TrangThai" = 'HOAN_TAT' AND NEW IS DISTINCT FROM OLD THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hóa đơn đã hoàn tất.';
        END IF;
        IF NEW."TrangThai" = 'HOAN_TAT' AND OLD."TrangThai" <> 'HOAN_TAT' THEN
            IF OLD."TrangThai" <> 'DA_LAP' OR NEW."ThoiGianHoanTat" IS NULL
               OR (to_jsonb(NEW) - ARRAY['TrangThai', 'ThoiGianHoanTat'])
                    IS DISTINCT FROM (to_jsonb(OLD) - ARRAY['TrangThai', 'ThoiGianHoanTat']) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Cần giữ nguyên nội dung hóa đơn đã lập khi hoàn tất.';
            END IF;

            SELECT sum("SoLuongBan" * "DonGiaBan") - OLD."SoDiemSuDung"::numeric * 100
            INTO v_tien FROM public."CHI_TIET_HOA_DON" WHERE "MaHoaDon" = v_cu;
            IF v_tien IS NULL OR NOT v_tien BETWEEN 0 AND 999999999999999999::numeric OR NOT EXISTS (
                SELECT 1 FROM public."THANH_TOAN" AS tt
                LEFT JOIN public."DOI_SOAT_GIAO_DICH" AS ds USING ("MaDoiSoat")
                WHERE tt."MaHoaDon" = v_cu AND tt."KetQuaThanhToan" = 'THANH_CONG'
                  AND tt."SoTienThanhToan" = v_tien
                  AND (
                      (v_tien = 0 AND tt."PhuongThucThanhToan" IS NULL AND tt."MaDoiSoat" IS NULL
                       AND tt."ThoiGianThanhToan" = NEW."ThoiGianHoanTat")
                      OR (v_tien > 0 AND ds."MaHoaDon" = v_cu AND ds."MaChiNhanh" = OLD."MaChiNhanh"
                          AND ds."KhoaNghiaVu" = v_cu || ':NHAN' AND ds."LoaiGiaoDich" = 'NHAN_TIEN_BAN'
                          AND ds."TrangThaiTien" = 'DA_THUC_HIEN' AND ds."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
                          AND ds."SoTienGiaoDich" = v_tien
                          AND ds."PhuongThucThanhToan" = tt."PhuongThucThanhToan"
                          AND ds."ThoiGianThucHien" = tt."ThoiGianThanhToan"
                          AND ds."ThoiGianThucHien" BETWEEN ds."ThoiGianKhoiTao" AND NEW."ThoiGianHoanTat"
                          AND ds."BangChungDoiSoat" -> -1 ->> 'trang_thai_tien' = 'DA_THUC_HIEN'
                          AND ds."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_nhan' = to_jsonb(v_tien)
                          AND jsonb_typeof(ds."BangChungDoiSoat" -> -1 -> 'bang_chung') = 'object'
                          AND ds."BangChungDoiSoat" -> -1 -> 'bang_chung' <> '{}'::jsonb)
                  )
            ) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Thanh toán không khớp số phải trả hoặc bằng chứng.';
            END IF;

            IF EXISTS (
                SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d
                LEFT JOIN public."PHAN_BO_BAN_HANG" AS pb USING ("MaChiTietHoaDon")
                WHERE d."MaHoaDon" = v_cu
                GROUP BY d."MaChiTietHoaDon"
                HAVING sum(pb."SoLuongPhanBo") IS DISTINCT FROM d."SoLuongBan"::bigint
            ) OR EXISTS (
                SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d
                JOIN public."PHAN_BO_BAN_HANG" AS pb USING ("MaChiTietHoaDon")
                JOIN public."TON_KHO" AS t USING ("MaLanNhan")
                JOIN public."KHO_HANG" AS k USING ("MaKho")
                LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaChiTietHoaDon", "MaLanNhan")
                WHERE d."MaHoaDon" = v_cu
                  AND (k."MaChiNhanh" <> OLD."MaChiNhanh" OR t."MaHangHoa" <> d."MaHangHoa"
                       OR b."LoaiBienDong" IS DISTINCT FROM 'XUAT_BAN'
                       OR b."SoLuongBienDong" IS DISTINCT FROM -pb."SoLuongPhanBo"
                       OR b."ThoiGianBienDong" IS DISTINCT FROM NEW."ThoiGianHoanTat")
            ) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Phân bổ bán hoặc biến động kho không khớp hóa đơn.';
            END IF;
            IF EXISTS (
                SELECT 1 FROM public."TON_KHO" AS t
                LEFT JOIN public."BIEN_DONG_KHO" AS b USING ("MaLanNhan")
                WHERE EXISTS (
                    SELECT 1 FROM public."PHAN_BO_BAN_HANG" AS pb
                    JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
                    WHERE d."MaHoaDon" = v_cu AND pb."MaLanNhan" = t."MaLanNhan"
                )
                GROUP BY t."MaLanNhan"
                HAVING sum(b."SoLuongBienDong") IS DISTINCT FROM t."SoLuongTon"::bigint
            ) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Số dư tồn không khớp sổ biến động.';
            END IF;
            IF EXISTS (
                SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = v_cu AND "LoaiBienDong" = 'TICH_DIEM'
            ) OR (OLD."SoDiemSuDung" = 0 AND EXISTS (
                SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = v_cu AND "LoaiBienDong" = 'SU_DUNG_DIEM'
            )) OR (OLD."SoDiemSuDung" > 0 AND NOT EXISTS (
                SELECT 1 FROM public."LICH_SU_DIEM"
                WHERE "MaHoaDon" = v_cu AND "LoaiBienDong" = 'SU_DUNG_DIEM'
                  AND "MaKhachHang" = OLD."MaKhachHang" AND "SoDiemThayDoi" = -OLD."SoDiemSuDung"
                  AND "ThoiGianBienDong" = NEW."ThoiGianHoanTat"
            )) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Lịch sử điểm không khớp hóa đơn cần hoàn tất.';
            END IF;
            RETURN NEW;
        END IF;
    END IF;

    IF EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH"
        WHERE "LoaiGiaoDich" = 'NHAN_TIEN_BAN'
          AND ("MaHoaDon" IN (v_cu, v_moi) OR "KhoaNghiaVu" IN (v_cu || ':NHAN', v_moi || ':NHAN'))
    ) OR EXISTS (
        SELECT 1 FROM public."THANH_TOAN"
        WHERE "MaHoaDon" IN (v_cu, v_moi) AND "KetQuaThanhToan" = 'THANH_CONG'
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Nội dung hóa đơn đã được cố định khi khởi tạo thu tiền hoặc ghi thanh toán.';
    END IF;
    IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_tich_diem_khi_hoan_tat_ban()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_diem integer;
BEGIN
    IF NEW."MaKhachHang" IS NULL THEN
        RETURN NULL;
    END IF;
    SELECT public.fn_tinh_diem_thuong("SoTienThanhToan")::integer INTO STRICT v_diem
    FROM public."THANH_TOAN" WHERE "MaHoaDon" = NEW."MaHoaDon" AND "KetQuaThanhToan" = 'THANH_CONG';
    IF v_diem > 0 THEN
        INSERT INTO public."LICH_SU_DIEM"
            ("MaKhachHang", "MaHoaDon", "LoaiBienDong", "SoDiemThayDoi", "ThoiGianBienDong")
        VALUES (NEW."MaKhachHang", NEW."MaHoaDon", 'TICH_DIEM', v_diem, NEW."ThoiGianHoanTat");
        UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = "SoDiemHienCo" + v_diem
        WHERE "MaKhachHang" = NEW."MaKhachHang";
    END IF;
    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER trg_bao_ve_hoa_don
BEFORE INSERT OR UPDATE OR DELETE ON public."HOA_DON"
FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_noi_dung_hoa_don();

CREATE OR REPLACE TRIGGER trg_bao_ve_chi_tiet_hoa_don
BEFORE INSERT OR UPDATE OR DELETE ON public."CHI_TIET_HOA_DON"
FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_noi_dung_hoa_don();

CREATE OR REPLACE TRIGGER trg_tich_diem_khi_hoan_tat_ban
AFTER UPDATE OF "TrangThai" ON public."HOA_DON"
FOR EACH ROW WHEN (OLD."TrangThai" <> 'HOAN_TAT' AND NEW."TrangThai" = 'HOAN_TAT')
EXECUTE FUNCTION public.fn_tich_diem_khi_hoan_tat_ban();

REVOKE ALL ON FUNCTION public.fn_bao_ve_noi_dung_hoa_don(), public.fn_tich_diem_khi_hoan_tat_ban() FROM PUBLIC;
