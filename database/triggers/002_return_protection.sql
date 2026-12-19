CREATE OR REPLACE FUNCTION public.fn_bao_ve_phieu_tra()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_pt public."PHIEU_TRA_HANG"%ROWTYPE;
    v_tt public."THANH_TOAN"%ROWTYPE;
    v_hd public."HOA_DON"%ROWTYPE;
    v_ma_phieu text;
    v_kho text;
    v_nhap_duoc boolean;
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Không được xóa lịch sử trả hàng.';
    END IF;
    IF TG_TABLE_NAME = 'PHIEU_TRA_HANG' THEN
        IF TG_OP = 'INSERT' THEN
            IF NEW."TrangThai" = 'HOAN_TAT' THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Không tạo trực tiếp phiếu trả đã hoàn tất.';
            END IF;
            RETURN NEW;
        END IF;
        IF OLD."TrangThai" NOT IN ('DA_TIEP_NHAN','CHO_QUAN_LY') OR NEW."TrangThai" <> 'HOAN_TAT'
           OR NEW."ThoiGianHoanTat" IS NULL OR NOT isfinite(NEW."ThoiGianHoanTat")
           OR NEW."ThoiGianHoanTat" NOT BETWEEN OLD."ThoiGianTiepNhan" AND clock_timestamp()
           OR (to_jsonb(NEW) - ARRAY['TrangThai','ThoiGianHoanTat','MaQuanLyDuyet'])
                IS DISTINCT FROM (to_jsonb(OLD) - ARRAY['TrangThai','ThoiGianHoanTat','MaQuanLyDuyet']) THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Đầu phiếu trả đã chốt nội dung.';
        END IF;
        -- UPDATE trực tiếp đã khóa phiếu trả; NOWAIT tránh đảo chiều chờ khóa hóa đơn.
        SELECT * INTO STRICT v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = OLD."MaHoaDonGoc" FOR UPDATE NOWAIT;
        SELECT "MaKho" INTO STRICT v_kho FROM public."KHO_HANG"
        WHERE "MaChiNhanh" = v_hd."MaChiNhanh" FOR NO KEY UPDATE NOWAIT;
        IF (OLD."TrangThai" = 'CHO_QUAN_LY' AND NOT EXISTS (
            SELECT 1 FROM public."TAI_KHOAN" WHERE "MaNhanVien" = NEW."MaQuanLyDuyet"
              AND "MaVaiTro" = 'VT03' AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = v_hd."MaChiNhanh"
        )) OR (OLD."TrangThai" = 'DA_TIEP_NHAN' AND NEW."MaQuanLyDuyet" IS NOT NULL) THEN
            RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Thông tin quản lý duyệt không hợp lệ.';
        END IF;
        v_tt := public.fn_kiem_tra_phieu_tra(OLD, false);
        PERFORM public.fn_bang_chung_hoan_tra(OLD, v_tt, NULL, NEW."ThoiGianHoanTat");
        IF EXISTS (
            SELECT 1 FROM public."CHI_TIET_TRA_HANG" AS d
            JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
            JOIN public."TON_KHO" AS g ON g."MaLanNhan" = pb."MaLanNhanGoc"
            JOIN public."HANG_HOA" AS h ON h."MaHangHoa" = g."MaHangHoa"
            JOIN public."LO_HANG" AS l ON (l."MaHangHoa",l."MaLo") = (g."MaHangHoa",g."MaLo")
            LEFT JOIN public."TON_KHO" AS t ON (t."MaChiTietTra",t."MaLanNhanGoc") = (pb."MaChiTietTra",pb."MaLanNhanGoc")
            LEFT JOIN public."BIEN_DONG_KHO" AS b ON b."MaLanNhan" = t."MaLanNhan" AND b."SoLuongBienDong" > 0
            WHERE d."MaPhieuTra" = OLD."MaPhieuTra" AND (
                (pb."SoLuongNhapLai" = 0 AND t."MaLanNhan" IS NOT NULL)
                OR (pb."SoLuongNhapLai" > 0 AND (
                    NOT public.fn_hang_tra_du_dieu_kien(d."TinhTrangHangHoa",h."TrangThai",h."LoaiQuanLyHSD",l."HanSuDung",NEW."ThoiGianHoanTat")
                    OR (t."MaKho",t."MaHangHoa",t."MaLo",t."ThoiGianNhan",t."SoLuongNhan",t."SoLuongTon")
                        IS DISTINCT FROM (v_kho,g."MaHangHoa",g."MaLo",NEW."ThoiGianHoanTat",pb."SoLuongNhapLai",pb."SoLuongNhapLai")
                    OR (b."LoaiBienDong",b."SoLuongBienDong",b."ThoiGianBienDong")
                        IS DISTINCT FROM ('NHAP_LAI_TRA_HANG'::text,pb."SoLuongNhapLai",NEW."ThoiGianHoanTat")
                ))
            )
        ) OR EXISTS (
            SELECT 1 FROM public."TON_KHO" AS t JOIN public."CHI_TIET_TRA_HANG" AS d USING ("MaChiTietTra")
            WHERE d."MaPhieuTra" = OLD."MaPhieuTra" AND NOT EXISTS (
                SELECT 1 FROM public."PHAN_BO_TRA_HANG" AS pb
                WHERE (pb."MaChiTietTra",pb."MaLanNhanGoc") = (t."MaChiTietTra",t."MaLanNhanGoc")
            )
        ) THEN RAISE EXCEPTION 'Lần nhận hoặc biến động nhập lại không khớp phiếu trả.'; END IF;
        IF EXISTS (
            WITH can_co AS (
                SELECT 'HOAN_DIEM'::text AS loai, OLD."SoDiemHoanLai" AS luong WHERE OLD."SoDiemHoanLai" > 0
                UNION ALL
                SELECT 'THU_HOI_DIEM', -OLD."SoDiemThuHoi" WHERE OLD."SoDiemThuHoi" > 0
            ), da_ghi AS (
                SELECT "LoaiBienDong", "SoDiemThayDoi", "MaKhachHang", "ThoiGianBienDong"
                FROM public."LICH_SU_DIEM" WHERE "MaPhieuTra" = OLD."MaPhieuTra"
            )
            SELECT 1 FROM can_co FULL JOIN da_ghi ON loai = "LoaiBienDong"
            WHERE (luong,v_hd."MaKhachHang",NEW."ThoiGianHoanTat")
                IS DISTINCT FROM ("SoDiemThayDoi","MaKhachHang","ThoiGianBienDong")
        ) THEN RAISE EXCEPTION 'Lịch sử điểm không khớp phiếu trả.'; END IF;
        RETURN NEW;
    END IF;

    IF TG_TABLE_NAME = 'CHI_TIET_TRA_HANG' THEN
        v_ma_phieu := NEW."MaPhieuTra";
    ELSE
        SELECT "MaPhieuTra" INTO v_ma_phieu FROM public."CHI_TIET_TRA_HANG"
        WHERE "MaChiTietTra" = NEW."MaChiTietTra";
    END IF;
    PERFORM 1 FROM public."HOA_DON" AS h JOIN public."PHIEU_TRA_HANG" AS p ON p."MaHoaDonGoc" = h."MaHoaDon"
    WHERE p."MaPhieuTra" = v_ma_phieu FOR UPDATE OF h NOWAIT;
    SELECT * INTO STRICT v_pt FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = v_ma_phieu FOR UPDATE NOWAIT;

    IF TG_TABLE_NAME = 'PHAN_BO_TRA_HANG' AND TG_OP = 'UPDATE' THEN
        IF v_pt."TrangThai" IN ('DA_TIEP_NHAN','CHO_QUAN_LY') AND NEW."SoLuongNhapLai" = 0 AND OLD."SoLuongNhapLai" > 0
           AND (to_jsonb(NEW) - 'SoLuongNhapLai') = (to_jsonb(OLD) - 'SoLuongNhapLai') THEN
            SELECT public.fn_hang_tra_du_dieu_kien(d."TinhTrangHangHoa",h."TrangThai",h."LoaiQuanLyHSD",l."HanSuDung",clock_timestamp())
            INTO STRICT v_nhap_duoc FROM public."CHI_TIET_TRA_HANG" AS d
            JOIN public."TON_KHO" AS t ON t."MaLanNhan" = OLD."MaLanNhanGoc"
            JOIN public."HANG_HOA" AS h USING ("MaHangHoa") JOIN public."LO_HANG" AS l USING ("MaHangHoa","MaLo")
            WHERE d."MaChiTietTra" = OLD."MaChiTietTra";
            IF NOT v_nhap_duoc THEN RETURN NEW; END IF;
        END IF;
    ELSIF TG_OP = 'INSERT' AND v_pt."TrangThai" IN ('DA_TIEP_NHAN','CHO_QUAN_LY') AND NOT EXISTS (
        SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = v_ma_phieu
          AND "LoaiDoiTuong" = 'PHIEU_TRA_HANG' AND "LoaiHanhDong" = 'TIEP_NHAN_TRA_HANG'
    ) AND NOT EXISTS (
        SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaPhieuTra" = v_ma_phieu
    ) THEN
        RETURN NEW;
    END IF;
    RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Chi tiết hoặc phân bổ trả đã chốt nội dung.';
END;
$$;

-- Dòng đối soát hoàn trả có dữ liệu định danh bất biến và lịch sử JSON chỉ nối thêm.
CREATE OR REPLACE FUNCTION public.fn_bao_ve_bang_chung_hoan_tra()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF OLD."LoaiGiaoDich" <> 'HOAN_TIEN_TRA_HANG' THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
        IF NEW."LoaiGiaoDich" <> 'HOAN_TIEN_TRA_HANG' THEN RETURN NEW; END IF;
        RAISE EXCEPTION 'Không được đổi loại hồ sơ sang hoàn tiền trả hàng.';
    END IF;
    IF TG_OP = 'DELETE' THEN RAISE EXCEPTION 'Không được xóa bằng chứng hoàn tiền.'; END IF;
    IF (to_jsonb(NEW) - ARRAY['MaQuanLyXacMinh','ThoiGianThucHien','TrangThaiTien','TrangThaiNghiepVu',
                              'BangChungDoiSoat','ThoiGianXacMinh','KetQuaXuLy','ThoiGianCapNhat'])
        IS DISTINCT FROM
       (to_jsonb(OLD) - ARRAY['MaQuanLyXacMinh','ThoiGianThucHien','TrangThaiTien','TrangThaiNghiepVu',
                              'BangChungDoiSoat','ThoiGianXacMinh','KetQuaXuLy','ThoiGianCapNhat']) THEN
        RAISE EXCEPTION 'Không được sửa định danh hoặc nghĩa vụ hoàn tiền.';
    END IF;
    IF OLD."TrangThaiTien" IN ('DA_THUC_HIEN','THAT_BAI') THEN
        IF OLD."TrangThaiTien" = 'DA_THUC_HIEN' AND OLD."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
           AND NEW."TrangThaiNghiepVu" = 'HOAN_TAT' AND NEW."KetQuaXuLy" = 'HOAN_TAT_TRA_HANG'
           AND (to_jsonb(NEW) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat'])
             = (to_jsonb(OLD) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat'])
           AND EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG"
                       WHERE "MaPhieuTra" = OLD."MaPhieuTra" AND "TrangThai" = 'HOAN_TAT') THEN
            RETURN NEW;
        END IF;
        RAISE EXCEPTION 'Bằng chứng hoàn tiền đã chốt.';
    END IF;
    IF jsonb_typeof(NEW."BangChungDoiSoat") IS DISTINCT FROM 'array'
       OR jsonb_array_length(NEW."BangChungDoiSoat") = 0
       OR NEW."BangChungDoiSoat" - (jsonb_array_length(NEW."BangChungDoiSoat") - 1)
           IS DISTINCT FROM coalesce(OLD."BangChungDoiSoat", '[]'::jsonb)
       OR NEW."TrangThaiTien" = 'CHUA_THUC_HIEN'
       OR NEW."BangChungDoiSoat" -> -1 ->> 'trang_thai_tien' IS DISTINCT FROM NEW."TrangThaiTien" THEN
        RAISE EXCEPTION 'Chỉ được nối thêm sự kiện bằng chứng hoàn tiền.';
    END IF;
    IF NEW."TrangThaiTien" = 'THAT_BAI' AND (
        NEW."TrangThaiNghiepVu" <> 'DA_GIAI_QUYET'
        OR NEW."KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_HOAN_TIEN'
        OR NEW."ThoiGianXacMinh" IS NULL
        OR NEW."BangChungDoiSoat" -> -1 -> 'so_tien_thuc_hoan' IS DISTINCT FROM '0'::jsonb
        OR NOT EXISTS (
            SELECT 1 FROM public."TAI_KHOAN" AS a
            WHERE a."MaNhanVien" = NEW."MaQuanLyXacMinh" AND a."MaChiNhanh" = NEW."MaChiNhanh"
              AND a."MaVaiTro" = 'VT03' AND a."TrangThai" = 'HOAT_DONG'
              AND a."MaNhanVien" = NEW."BangChungDoiSoat" -> -1 ->> 'ma_nhan_vien'
        ) OR EXISTS (
            SELECT 1 FROM jsonb_array_elements(coalesce(OLD."BangChungDoiSoat",'[]'::jsonb)) AS x(su_kien)
            WHERE jsonb_typeof(su_kien -> 'so_tien_thuc_hoan') = 'number' AND su_kien -> 'so_tien_thuc_hoan' > '0'::jsonb
        )
    ) THEN RAISE EXCEPTION 'Chỉ mở lại nghĩa vụ khi quản lý xác minh chưa hoàn tiền.'; END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_bao_ve_phieu_tra
BEFORE INSERT OR UPDATE OR DELETE ON public."PHIEU_TRA_HANG" FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_phieu_tra();
CREATE OR REPLACE TRIGGER trg_bao_ve_chi_tiet_tra
BEFORE INSERT OR UPDATE OR DELETE ON public."CHI_TIET_TRA_HANG" FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_phieu_tra();
CREATE OR REPLACE TRIGGER trg_bao_ve_phan_bo_tra
BEFORE INSERT OR UPDATE OR DELETE ON public."PHAN_BO_TRA_HANG" FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_phieu_tra();
CREATE OR REPLACE TRIGGER trg_bao_ve_bang_chung_hoan_tra
BEFORE UPDATE OR DELETE ON public."DOI_SOAT_GIAO_DICH" FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_bang_chung_hoan_tra();

REVOKE ALL ON FUNCTION public.fn_bao_ve_phieu_tra(), public.fn_bao_ve_bang_chung_hoan_tra() FROM PUBLIC;
