CREATE FUNCTION retail_security.actor(p_roles text[])
RETURNS retail_security.actor_context
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = pg_catalog, pg_temp
AS $$
DECLARE
    v_actor retail_security.actor_context;
BEGIN
    SELECT a."MaNhanVien", a."MaVaiTro", a."MaChiNhanh" INTO v_actor
    FROM retail_security.login_binding b
    JOIN pg_catalog.pg_roles r ON r.oid = b.login_oid AND r.rolname = b.login_name
    JOIN public."TAI_KHOAN" a ON a."MaNhanVien" = b.ma_nhan_vien
    WHERE r.rolname = session_user AND r.rolcanlogin AND NOT r.rolsuper AND NOT r.rolcreaterole
      AND NOT r.rolcreatedb AND NOT r.rolbypassrls AND NOT r.rolreplication
      AND NOT pg_has_role(session_user, 'db_admin', 'MEMBER')
      AND a."TrangThai" = 'HOAT_DONG' AND a."MaVaiTro" = ANY (p_roles)
      AND (a."MaVaiTro" NOT IN ('VT03','VT04','VT05') OR a."MaChiNhanh" IS NOT NULL);
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'Danh tính PostgreSQL hoặc phạm vi nghiệp vụ không hợp lệ.';
    END IF;
    RETURN v_actor;
END $$;
ALTER FUNCTION retail_security.actor(text[]) OWNER TO db_admin;
REVOKE ALL ON FUNCTION retail_security.actor(text[]) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION retail_security.actor(text[]) TO retail_write_exec, retail_read_exec;

-- API ghi lấy mã nhân viên từ session_user. Các procedure lõi giữ giao thức khóa và kiểm tra nghiệp vụ.
CREATE PROCEDURE retail_api.sp_xac_nhan_nhap_hang(p_ma_phieu text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_xac_nhan_nhap_hang(p_ma_phieu,(retail_security.actor(ARRAY['VT04'])).ma_nhan_vien);
END $$;

CREATE PROCEDURE retail_api.sp_xac_nhan_xuat_kho(p_ma_phieu text,p_muc_dich text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_xac_nhan_xuat_kho(p_ma_phieu,(retail_security.actor(ARRAY['VT04'])).ma_nhan_vien,p_muc_dich);
END $$;

CREATE PROCEDURE retail_api.sp_xac_nhan_xuat_chuyen(p_ma_phieu text,p_doi_lo jsonb DEFAULT '{}'::jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_xac_nhan_xuat_chuyen(p_ma_phieu,(retail_security.actor(ARRAY['VT04'])).ma_nhan_vien,p_doi_lo);
END $$;

CREATE PROCEDURE retail_api.sp_nhan_chuyen_kho(p_ma_phieu text,p_thao_tac text,p_theo_dong jsonb,p_hao_hut jsonb DEFAULT '{}'::jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_nhan_chuyen_kho(p_ma_phieu,(retail_security.actor(ARRAY['VT03','VT04'])).ma_nhan_vien,
        p_thao_tac,p_theo_dong,p_hao_hut);
END $$;

CREATE PROCEDURE retail_api.sp_khoi_tao_thu_tien_ban(
    IN p_ma_hoa_don text, IN p_ma_yeu_cau uuid, IN p_so_tien numeric, IN p_phuong_thuc text,
    OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_khoi_tao_thu_tien_ban(p_ma_hoa_don,(retail_security.actor(ARRAY['VT05'])).ma_nhan_vien,
        p_ma_yeu_cau,p_so_tien,p_phuong_thuc,p_ket_qua,p_trang_thai_tien);
END $$;

CREATE PROCEDURE retail_api.sp_ghi_nhan_thu_tien_ban(
    p_ma_hoa_don text,p_ma_yeu_cau uuid,p_trang_thai_tien text,
    p_so_tien_thuc_nhan numeric,p_thoi_gian_thuc_hien timestamptz,p_bang_chung jsonb
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_ghi_nhan_thu_tien_ban(p_ma_hoa_don,p_ma_yeu_cau,
        (retail_security.actor(ARRAY['VT03','VT05'])).ma_nhan_vien,
        p_trang_thai_tien,p_so_tien_thuc_nhan,p_thoi_gian_thuc_hien,p_bang_chung);
END $$;

CREATE PROCEDURE retail_api.sp_hoan_tat_ban_hang(p_ma_hoa_don text,p_ma_yeu_cau uuid DEFAULT NULL)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_hoan_tat_ban_hang(p_ma_hoa_don,(retail_security.actor(ARRAY['VT05'])).ma_nhan_vien,p_ma_yeu_cau);
END $$;

CREATE PROCEDURE retail_api.sp_tiep_nhan_tra_hang(p_ma_phieu_tra text,p_ma_hoa_don text,p_ly_do text,p_phan_loai jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_tiep_nhan_tra_hang(p_ma_phieu_tra,p_ma_hoa_don,
        (retail_security.actor(ARRAY['VT05'])).ma_nhan_vien,p_ly_do,p_phan_loai);
END $$;

CREATE PROCEDURE retail_api.sp_khoi_tao_hoan_tien_tra_hang(
    IN p_ma_phieu text, IN p_ma_yeu_cau uuid, OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_khoi_tao_hoan_tien_tra_hang(p_ma_phieu,
        (retail_security.actor(ARRAY['VT03','VT05'])).ma_nhan_vien,p_ma_yeu_cau,p_ket_qua,p_trang_thai_tien);
END $$;

CREATE PROCEDURE retail_api.sp_ghi_nhan_hoan_tien_tra_hang(
    p_ma_phieu text,p_ma_yeu_cau uuid,p_trang_thai_tien text,
    p_so_tien_thuc_hoan numeric,p_thoi_gian_thuc_hien timestamptz,p_bang_chung jsonb
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_ghi_nhan_hoan_tien_tra_hang(p_ma_phieu,p_ma_yeu_cau,
        (retail_security.actor(ARRAY['VT03','VT05'])).ma_nhan_vien,
        p_trang_thai_tien,p_so_tien_thuc_hoan,p_thoi_gian_thuc_hien,p_bang_chung);
END $$;

CREATE PROCEDURE retail_api.sp_hoan_tat_tra_hang(p_ma_phieu text,p_ma_yeu_cau uuid DEFAULT NULL)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_hoan_tat_tra_hang(p_ma_phieu,(retail_security.actor(ARRAY['VT03','VT05'])).ma_nhan_vien,p_ma_yeu_cau);
END $$;

CREATE PROCEDURE retail_api.sp_khoi_tao_hoan_tien_bu_tru(
    IN p_ma_hoa_don text, IN p_uuid_nhan_tien uuid, IN p_uuid_hoan uuid,
    IN p_so_tien_xac_minh numeric, IN p_ly_do text, IN p_bang_chung_xac_minh jsonb,
    OUT p_ket_qua text, OUT p_trang_thai_tien text
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_khoi_tao_hoan_tien_bu_tru(p_ma_hoa_don,(retail_security.actor(ARRAY['VT03'])).ma_nhan_vien,
        p_uuid_nhan_tien,p_uuid_hoan,p_so_tien_xac_minh,p_ly_do,p_bang_chung_xac_minh,p_ket_qua,p_trang_thai_tien);
END $$;

CREATE PROCEDURE retail_api.sp_ghi_nhan_hoan_tien_bu_tru(
    p_ma_hoa_don text,p_uuid_hoan uuid,p_trang_thai_tien text,
    p_so_tien_thuc_hoan numeric,p_thoi_gian_thuc_hien timestamptz,p_bang_chung jsonb
)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_ghi_nhan_hoan_tien_bu_tru(p_ma_hoa_don,p_uuid_hoan,
        (retail_security.actor(ARRAY['VT03'])).ma_nhan_vien,p_trang_thai_tien,
        p_so_tien_thuc_hoan,p_thoi_gian_thuc_hien,p_bang_chung);
END $$;

CREATE PROCEDURE retail_api.sp_hoan_tat_hoan_tien_bu_tru(p_ma_hoa_don text,p_uuid_hoan uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    CALL public.sp_hoan_tat_hoan_tien_bu_tru(p_ma_hoa_don,p_uuid_hoan,(retail_security.actor(ARRAY['VT03'])).ma_nhan_vien);
END $$;

-- UC-10 | Đường cập nhật giá có giới hạn để dùng quyền và audit đã có.
CREATE PROCEDURE retail_api.sp_cap_nhat_gia_ban(p_ma_hang text,p_gia numeric)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    PERFORM retail_security.actor(ARRAY['VT02']);
    IF p_gia IS NULL OR NOT p_gia BETWEEN 0 AND 999999999999999999::numeric OR p_gia <> trunc(p_gia) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Giá bán không hợp lệ.';
    END IF;
    UPDATE public."HANG_HOA" SET "GiaBan" = p_gia WHERE "MaHangHoa" = p_ma_hang;
    IF NOT FOUND THEN RAISE EXCEPTION 'Mặt hàng không tồn tại.'; END IF;
END $$;

CREATE FUNCTION retail_api.fn_hang_hoa()
RETURNS SETOF public.v_mat_hang_dang_kinh_doanh
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    PERFORM retail_security.actor(ARRAY['VT02','VT03','VT04','VT05']);
    RETURN QUERY SELECT v.* FROM public.v_mat_hang_dang_kinh_doanh v;
END $$;

CREATE FUNCTION retail_api.fn_bao_cao_ton()
RETURNS SETOF public.v_tong_hop_ton_kho
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT02','VT03','VT04']);
BEGIN
    RETURN QUERY SELECT v.* FROM public.v_tong_hop_ton_kho v
    WHERE v_actor.ma_vai_tro = 'VT02' OR v."MaChiNhanh" = v_actor.ma_chi_nhanh;
END $$;

CREATE FUNCTION retail_api.fn_ton_co_the_ban(p_ma_hang text)
RETURNS bigint
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT03','VT04','VT05']);
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public."HANG_HOA" WHERE "MaHangHoa" = p_ma_hang) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'Mã hàng không hợp lệ.';
    END IF;
    RETURN coalesce((SELECT v."TonCoTheBan" FROM public.v_tong_hop_ton_kho v
        WHERE v."MaChiNhanh" = v_actor.ma_chi_nhanh AND v."MaHangHoa" = p_ma_hang),0);
END $$;

CREATE FUNCTION retail_api.fn_doanh_thu()
RETURNS SETOF public.v_doanh_thu_chi_nhanh
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT02','VT03']);
BEGIN
    RETURN QUERY SELECT v.* FROM public.v_doanh_thu_chi_nhanh v
    WHERE v_actor.ma_vai_tro = 'VT02' OR v."MaChiNhanh" = v_actor.ma_chi_nhanh;
END $$;

CREATE FUNCTION retail_api.fn_hoa_don(p_ma_hoa_don text)
RETURNS SETOF public."HOA_DON"
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT02','VT03','VT05']);
BEGIN
    RETURN QUERY SELECT h.* FROM public."HOA_DON" h WHERE h."MaHoaDon" = p_ma_hoa_don
      AND (v_actor.ma_vai_tro = 'VT02' OR h."MaChiNhanh" = v_actor.ma_chi_nhanh);
END $$;

CREATE FUNCTION retail_api.fn_chi_tiet_hoa_don(p_ma_hoa_don text)
RETURNS SETOF public."CHI_TIET_HOA_DON"
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    RETURN QUERY SELECT d.* FROM retail_api.fn_hoa_don(p_ma_hoa_don) h
    JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon");
END $$;

CREATE FUNCTION retail_api.fn_diem_khach(p_ma_khach text)
RETURNS integer
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    PERFORM retail_security.actor(ARRAY['VT02','VT03','VT05']);
    RETURN (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = p_ma_khach);
END $$;

CREATE FUNCTION retail_api.fn_trang_thai_doi_soat(p_ma_yeu_cau uuid)
RETURNS TABLE (ma_yeu_cau uuid,loai text,so_tien numeric,trang_thai_tien text,trang_thai_nghiep_vu text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT03','VT05']);
BEGIN
    RETURN QUERY SELECT d."MaYeuCau",d."LoaiGiaoDich",d."SoTienGiaoDich",d."TrangThaiTien",d."TrangThaiNghiepVu"
    FROM public."DOI_SOAT_GIAO_DICH" d WHERE d."MaYeuCau" = p_ma_yeu_cau AND d."MaChiNhanh" = v_actor.ma_chi_nhanh;
END $$;

CREATE FUNCTION retail_api.fn_nhat_ky(p_ma_nhat_ky bigint)
RETURNS SETOF public."NHAT_KY_HE_THONG"
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    PERFORM retail_security.actor(ARRAY['VT01']);
    RETURN QUERY SELECT n.* FROM public."NHAT_KY_HE_THONG" n WHERE n."MaNhatKy" = p_ma_nhat_ky;
END $$;

CREATE FUNCTION retail_api.fn_phan_bo_ban(p_ma_hoa_don text)
RETURNS TABLE (ma_dong bigint,ma_lan_nhan bigint,so_luong integer)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
BEGIN
    PERFORM retail_security.actor(ARRAY['VT03','VT05']);
    RETURN QUERY SELECT pb."MaChiTietHoaDon",pb."MaLanNhan",pb."SoLuongPhanBo"
    FROM retail_api.fn_chi_tiet_hoa_don(p_ma_hoa_don) d
    JOIN public."PHAN_BO_BAN_HANG" pb USING ("MaChiTietHoaDon");
END $$;

CREATE FUNCTION retail_api.fn_kiem_dem_chuyen(p_ma_phieu text)
RETURNS TABLE (ma_dong bigint,ma_lan_kiem_dem bigint,so_luong integer)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $$
DECLARE v_actor retail_security.actor_context := retail_security.actor(ARRAY['VT03','VT04']);
BEGIN
    RETURN QUERY SELECT DISTINCT ON (d."MaChiTietChuyen")
        d."MaChiTietChuyen", dem."MaLanKiemDem", dem."SoLuongKiemDem"
    FROM public."PHIEU_CHUYEN_KHO" p JOIN public."KHO_HANG" k ON k."MaKho" = p."MaKhoDich"
    JOIN public."CHI_TIET_CHUYEN_KHO" d USING ("MaPhieuChuyen")
    JOIN public."KIEM_DEM_CHUYEN_KHO" dem USING ("MaChiTietChuyen")
    WHERE p."MaPhieuChuyen" = p_ma_phieu AND k."MaChiNhanh" = v_actor.ma_chi_nhanh
    ORDER BY d."MaChiTietChuyen",dem."ThoiGianKiemDem" DESC,dem."MaLanKiemDem" DESC;
END $$;

GRANT SELECT ON public."CHI_TIET_HOA_DON", public."PHAN_BO_BAN_HANG", public."PHIEU_CHUYEN_KHO",
    public."CHI_TIET_CHUYEN_KHO", public."KIEM_DEM_CHUYEN_KHO" TO retail_read_exec;
GRANT USAGE ON SCHEMA retail_api TO retail_read_exec;
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA retail_api FROM PUBLIC;
SELECT format('ALTER ROUTINE retail_api.%I(%s) OWNER TO %I',p.proname,
              pg_get_function_identity_arguments(p.oid),CASE WHEN p.prokind = 'p' THEN 'retail_write_exec' ELSE 'retail_read_exec' END)
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = 'retail_api' \gexec

GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA retail_api TO db_app;
GRANT EXECUTE ON FUNCTION retail_api.fn_hang_hoa(),retail_api.fn_bao_cao_ton(),retail_api.fn_ton_co_the_ban(text),
    retail_api.fn_doanh_thu(),retail_api.fn_hoa_don(text),retail_api.fn_chi_tiet_hoa_don(text),
    retail_api.fn_diem_khach(text),retail_api.fn_trang_thai_doi_soat(uuid),retail_api.fn_nhat_ky(bigint),
    retail_api.fn_phan_bo_ban(text),retail_api.fn_kiem_dem_chuyen(text) TO db_app;
GRANT EXECUTE ON FUNCTION retail_api.fn_doanh_thu(),retail_api.fn_bao_cao_ton() TO db_readonly;
