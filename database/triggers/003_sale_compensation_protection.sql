-- Các đường thu tiền và kết thúc bán cũ giữ nguyên, kiểm tra chung tại điểm ghi.
CREATE OR REPLACE FUNCTION public.fn_bao_ve_ban_khi_hoan_bu_tru()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
    IF TG_TABLE_NAME = 'THANH_TOAN' THEN
        IF NEW."KetQuaThanhToan" <> 'THANH_CONG' THEN RETURN NEW; END IF;
        PERFORM 1 FROM public."HOA_DON" WHERE "MaHoaDon" = NEW."MaHoaDon" FOR UPDATE;
    END IF;
    IF public.fn_hoan_bu_tru_chan_ban(NEW."MaHoaDon") THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hóa đơn đang hoặc đã hoàn tiền bù trừ.';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.fn_bao_ve_doi_soat_hoan_bu_tru()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_hd public."HOA_DON"%ROWTYPE;
    v_goc public."DOI_SOAT_GIAO_DICH"%ROWTYPE;
    v_evt jsonb;
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW."LoaiGiaoDich" NOT IN ('NHAN_TIEN_BAN','HOAN_TIEN_KHAC_PHUC') THEN RETURN NEW; END IF;
        IF NEW."MaHoaDon" IS NOT NULL THEN
            SELECT * INTO v_hd FROM public."HOA_DON" WHERE "MaHoaDon" = NEW."MaHoaDon" FOR UPDATE;
        END IF;
        IF public.fn_hoan_bu_tru_chan_ban(NEW."MaHoaDon") THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Hóa đơn đang hoặc đã hoàn tiền bù trừ.';
        END IF;
        IF NEW."LoaiGiaoDich" = 'NHAN_TIEN_BAN' THEN RETURN NEW; END IF;

        SELECT * INTO v_goc FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaDoiSoat" = NEW."MaDoiSoatGoc" FOR SHARE;
        v_evt := NEW."BangChungDoiSoat" -> 0;
        IF v_hd."MaHoaDon" IS NULL OR v_hd."TrangThai" = 'HOAN_TAT'
           OR NEW."TrangThaiTien" <> 'CHUA_THUC_HIEN' OR NEW."TrangThaiNghiepVu" <> 'CHUA_XU_LY'
           OR NEW."ThoiGianThucHien" IS NOT NULL OR NEW."MaQuanLyXacMinh" IS DISTINCT FROM NEW."MaNhanVien"
           OR NEW."KhoaNghiaVu" <> NEW."MaHoaDon" || ':HOAN_KHAC_PHUC'
           OR (v_goc."MaHoaDon",v_goc."MaChiNhanh",v_goc."LoaiGiaoDich",v_goc."PhuongThucThanhToan")
              IS DISTINCT FROM (NEW."MaHoaDon",v_hd."MaChiNhanh",'NHAN_TIEN_BAN'::text,NEW."PhuongThucThanhToan")
           OR NEW."MaChiNhanh" <> v_hd."MaChiNhanh"
           OR v_goc."TrangThaiTien" NOT IN ('CHUA_XAC_DINH','DA_THUC_HIEN')
           OR v_goc."TrangThaiNghiepVu" <> 'CHO_DOI_SOAT' OR v_goc."ThoiGianCapNhat" >= transaction_timestamp()
           OR EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = NEW."MaHoaDon" AND "KetQuaThanhToan" = 'THANH_CONG')
           OR NOT EXISTS (
               SELECT 1 FROM public."TAI_KHOAN" WHERE "MaNhanVien" = NEW."MaNhanVien" AND "MaVaiTro" = 'VT03'
                 AND "TrangThai" = 'HOAT_DONG' AND "MaChiNhanh" = NEW."MaChiNhanh"
           )
           OR jsonb_typeof(NEW."BangChungDoiSoat") IS DISTINCT FROM 'array'
           OR jsonb_array_length(NEW."BangChungDoiSoat") <> 1
           OR v_evt ->> 'loai' IS DISTINCT FROM 'XAC_MINH_NHAN_TIEN'
           OR v_evt -> 'su_kien_nhan' -> 'so_tien_thuc_nhan' IS DISTINCT FROM to_jsonb(NEW."SoTienGiaoDich")
           OR NOT (coalesce(v_goc."BangChungDoiSoat",'[]'::jsonb) @> jsonb_build_array(v_evt -> 'su_kien_nhan')) THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'Lượt hoàn bù trừ phải có nghĩa vụ và xác minh nhận tiền hợp lệ.';
        END IF;
        RETURN NEW;
    END IF;

    IF OLD."LoaiGiaoDich" <> 'HOAN_TIEN_KHAC_PHUC' THEN
        IF TG_OP = 'UPDATE' AND NEW."LoaiGiaoDich" = 'HOAN_TIEN_KHAC_PHUC' THEN
            RAISE EXCEPTION 'Không đổi loại hồ sơ thành hoàn bù trừ.';
        END IF;
        IF OLD."LoaiGiaoDich" = 'NHAN_TIEN_BAN' AND EXISTS (
            SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaDoiSoatGoc" = OLD."MaDoiSoat"
              AND "LoaiGiaoDich" = 'HOAN_TIEN_KHAC_PHUC'
        ) THEN
            PERFORM 1 FROM public."HOA_DON" WHERE "MaHoaDon" = OLD."MaHoaDon" FOR UPDATE NOWAIT;
            IF TG_OP = 'DELETE' THEN RAISE EXCEPTION 'Không xóa hồ sơ nhận tiền đã liên kết hoàn bù trừ.'; END IF;
            IF public.fn_hoan_bu_tru_chan_ban(OLD."MaHoaDon") THEN
                IF OLD."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
                   AND NEW."TrangThaiNghiepVu" = 'DA_GIAI_QUYET' AND NEW."KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC'
                   AND (to_jsonb(NEW) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat'])
                    = (to_jsonb(OLD) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat'])
                   AND EXISTS (
                       SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaDoiSoatGoc" = OLD."MaDoiSoat"
                         AND "LoaiGiaoDich" = 'HOAN_TIEN_KHAC_PHUC' AND "TrangThaiTien" = 'DA_THUC_HIEN'
                         AND "TrangThaiNghiepVu" = 'DA_GIAI_QUYET' AND "KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC'
                   ) THEN RETURN NEW; END IF;
                RAISE EXCEPTION 'Bằng chứng tiền nhận đang được dùng cho hoàn bù trừ.';
            END IF;
            IF NEW."BangChungDoiSoat" IS DISTINCT FROM OLD."BangChungDoiSoat"
               AND (jsonb_typeof(NEW."BangChungDoiSoat") IS DISTINCT FROM 'array'
                    OR NEW."BangChungDoiSoat" - (jsonb_array_length(NEW."BangChungDoiSoat") - 1)
                       IS DISTINCT FROM OLD."BangChungDoiSoat") THEN
                RAISE EXCEPTION 'Không ghi đè bằng chứng nhận tiền đã liên kết hoàn bù trừ.';
            END IF;
        END IF;
        IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
        RETURN NEW;
    END IF;

    IF TG_OP = 'DELETE' THEN RAISE EXCEPTION 'Không xóa bằng chứng hoàn bù trừ.'; END IF;
    PERFORM 1 FROM public."HOA_DON" WHERE "MaHoaDon" = OLD."MaHoaDon" FOR UPDATE NOWAIT;
    IF (to_jsonb(NEW) - ARRAY['MaQuanLyXacMinh','ThoiGianXacMinh','ThoiGianThucHien','TrangThaiTien',
                              'TrangThaiNghiepVu','KetQuaXuLy','BangChungDoiSoat','ThoiGianCapNhat'])
       IS DISTINCT FROM (to_jsonb(OLD) - ARRAY['MaQuanLyXacMinh','ThoiGianXacMinh','ThoiGianThucHien','TrangThaiTien',
                                              'TrangThaiNghiepVu','KetQuaXuLy','BangChungDoiSoat','ThoiGianCapNhat']) THEN
        RAISE EXCEPTION 'Không sửa định danh lượt hoàn bù trừ.';
    END IF;
    v_evt := NEW."BangChungDoiSoat" -> -1;
    IF OLD."TrangThaiTien" IN ('THAT_BAI','DA_THUC_HIEN') THEN
        IF OLD."TrangThaiTien" = 'DA_THUC_HIEN' AND OLD."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
           AND OLD."ThoiGianCapNhat" < transaction_timestamp()
           AND NEW."TrangThaiNghiepVu" = 'DA_GIAI_QUYET' AND NEW."KetQuaXuLy" = 'DA_HOAN_TIEN_KHAC_PHUC'
           AND v_evt -> 'so_tien_thuc_hoan' = to_jsonb(OLD."SoTienGiaoDich")
           AND (to_jsonb(NEW) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat'])
             = (to_jsonb(OLD) - ARRAY['TrangThaiNghiepVu','KetQuaXuLy','ThoiGianCapNhat']) THEN RETURN NEW; END IF;
        RAISE EXCEPTION 'Kết quả hoàn bù trừ đã chốt.';
    END IF;
    IF jsonb_typeof(NEW."BangChungDoiSoat") IS DISTINCT FROM 'array'
       OR NEW."BangChungDoiSoat" - (jsonb_array_length(NEW."BangChungDoiSoat") - 1) IS DISTINCT FROM OLD."BangChungDoiSoat"
       OR v_evt ->> 'trang_thai_tien' IS DISTINCT FROM NEW."TrangThaiTien"
       OR NEW."ThoiGianXacMinh" IS NULL
       OR NOT EXISTS (
           SELECT 1 FROM public."TAI_KHOAN" WHERE "MaNhanVien" = NEW."MaQuanLyXacMinh"
             AND "MaNhanVien" = v_evt ->> 'ma_nhan_vien' AND "MaChiNhanh" = NEW."MaChiNhanh"
             AND "MaVaiTro" = 'VT03' AND "TrangThai" = 'HOAT_DONG'
       ) THEN RAISE EXCEPTION 'Chỉ quản lý cùng chi nhánh được nối thêm bằng chứng hoàn bù trừ.'; END IF;
    IF NEW."TrangThaiTien" = 'THAT_BAI' THEN
        IF NEW."TrangThaiNghiepVu" <> 'DA_GIAI_QUYET' OR NEW."KetQuaXuLy" IS DISTINCT FROM 'XAC_MINH_KHONG_HOAN_TIEN'
           OR v_evt -> 'so_tien_thuc_hoan' IS DISTINCT FROM '0'::jsonb
           OR jsonb_typeof(v_evt -> 'bang_chung') IS DISTINCT FROM 'object' OR v_evt -> 'bang_chung' = '{}'::jsonb
           OR EXISTS (SELECT 1 FROM jsonb_array_elements(OLD."BangChungDoiSoat") AS x(evt)
                      WHERE jsonb_typeof(evt -> 'so_tien_thuc_hoan') = 'number' AND evt -> 'so_tien_thuc_hoan' > '0'::jsonb) THEN
            RAISE EXCEPTION 'Không thể xác minh chưa hoàn tiền với bằng chứng hiện có.';
        END IF;
    ELSIF NEW."TrangThaiTien" NOT IN ('CHUA_XAC_DINH','DA_THUC_HIEN') OR NEW."TrangThaiNghiepVu" <> 'CHO_DOI_SOAT'
       OR (NEW."TrangThaiTien" = 'DA_THUC_HIEN' AND (
           v_evt -> 'so_tien_thuc_hoan' IS DISTINCT FROM to_jsonb(OLD."SoTienGiaoDich")
           OR jsonb_typeof(v_evt -> 'bang_chung') IS DISTINCT FROM 'object' OR v_evt -> 'bang_chung' = '{}'::jsonb
           OR NEW."ThoiGianThucHien" IS NULL
           OR NEW."ThoiGianThucHien" NOT BETWEEN OLD."ThoiGianKhoiTao" AND NEW."ThoiGianCapNhat"
       )) THEN RAISE EXCEPTION 'Kết quả hoàn bù trừ không khớp bằng chứng.'; END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_chan_thanh_toan_khi_hoan_bu_tru
BEFORE INSERT OR UPDATE ON public."THANH_TOAN" FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_ban_khi_hoan_bu_tru();
CREATE OR REPLACE TRIGGER trg_chan_hoan_tat_ban_khi_hoan_bu_tru
BEFORE UPDATE OF "TrangThai" ON public."HOA_DON"
FOR EACH ROW WHEN (OLD."TrangThai" <> 'HOAN_TAT' AND NEW."TrangThai" = 'HOAN_TAT')
EXECUTE FUNCTION public.fn_bao_ve_ban_khi_hoan_bu_tru();
CREATE OR REPLACE TRIGGER trg_bao_ve_doi_soat_hoan_bu_tru
BEFORE INSERT OR UPDATE OR DELETE ON public."DOI_SOAT_GIAO_DICH"
FOR EACH ROW EXECUTE FUNCTION public.fn_bao_ve_doi_soat_hoan_bu_tru();

REVOKE ALL ON FUNCTION public.fn_bao_ve_ban_khi_hoan_bu_tru(), public.fn_bao_ve_doi_soat_hoan_bu_tru() FROM PUBLIC;
