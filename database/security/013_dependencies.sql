-- Pool ghi nội bộ. Khóa FOR UPDATE / FOR SHARE cần UPDATE trên ít nhất một cột.
GRANT SELECT ON public."KHO_HANG", public."HANG_HOA", public."LO_HANG", public."PHIEU_NHAP",
    public."PHIEU_XUAT", public."TON_KHO", public."CHI_TIET_PHIEU_NHAP", public."CHI_TIET_PHIEU_XUAT",
    public."BIEN_DONG_KHO", public."PHAN_BO_XUAT_KHO", public."PHIEU_CHUYEN_KHO",
    public."CHI_TIET_CHUYEN_KHO", public."CHENH_LECH_CHUYEN_KHO", public."PHAN_BO_CHUYEN_KHO",
    public."KIEM_DEM_CHUYEN_KHO", public."HOA_DON", public."CHI_TIET_HOA_DON", public."THANH_TOAN",
    public."PHAN_BO_BAN_HANG", public."DOI_SOAT_GIAO_DICH", public."KHACH_HANG", public."LICH_SU_DIEM",
    public."PHIEU_TRA_HANG", public."CHI_TIET_TRA_HANG", public."PHAN_BO_TRA_HANG"
TO retail_write_exec;
GRANT SELECT ("MaDoiTuong","LoaiDoiTuong","LoaiHanhDong","ThoiGianThaoTac","MaNhanVien")
ON public."NHAT_KY_HE_THONG" TO retail_write_exec;
GRANT SELECT ("MaNhanVien","MaVaiTro","MaChiNhanh","TrangThai") ON public."TAI_KHOAN"
TO retail_write_exec, retail_read_exec;
GRANT UPDATE ("HoTen") ON public."TAI_KHOAN" TO retail_write_exec;
GRANT UPDATE ("TenKho") ON public."KHO_HANG" TO retail_write_exec;
GRANT UPDATE ("GiaBan") ON public."HANG_HOA" TO retail_write_exec;
GRANT UPDATE ("HanSuDung") ON public."LO_HANG" TO retail_write_exec;
GRANT UPDATE ("TrangThai","ThoiGianXacNhan") ON public."PHIEU_NHAP" TO retail_write_exec;
GRANT UPDATE ("TrangThai","ThoiGianXacNhan","LyDoXuat") ON public."PHIEU_XUAT" TO retail_write_exec;
GRANT UPDATE ("SoLuongNhap") ON public."CHI_TIET_PHIEU_NHAP" TO retail_write_exec;
GRANT UPDATE ("SoLuongXuat") ON public."CHI_TIET_PHIEU_XUAT" TO retail_write_exec;
GRANT UPDATE ("SoLuongTon") ON public."TON_KHO" TO retail_write_exec;
GRANT UPDATE ("TrangThai","MaNVXuat","ThoiGianXuat","MaNVNhan","ThoiGianNhan") ON public."PHIEU_CHUYEN_KHO" TO retail_write_exec;
GRANT UPDATE ("MaLo","SoLuongThucGui","SoLuongThucNhan","MaLanKiemDemChot") ON public."CHI_TIET_CHUYEN_KHO" TO retail_write_exec;
GRANT UPDATE ("SoLuongThatThoat","LyDoChenhLech","MaNVXuLy","ThoiGianXuLy","TrangThaiXuLy") ON public."CHENH_LECH_CHUYEN_KHO" TO retail_write_exec;
GRANT UPDATE ("SoLuongPhanBo") ON public."PHAN_BO_BAN_HANG" TO retail_write_exec;
GRANT UPDATE ("TrangThai","ThoiGianHoanTat") ON public."HOA_DON" TO retail_write_exec;
GRANT UPDATE ("DonGiaBan") ON public."CHI_TIET_HOA_DON" TO retail_write_exec;
GRANT UPDATE ("SoTienThanhToan") ON public."THANH_TOAN" TO retail_write_exec;
GRANT UPDATE ("TrangThaiTien","TrangThaiNghiepVu","ThoiGianThucHien","BangChungDoiSoat","MaQuanLyXacMinh",
              "ThoiGianXacMinh","KetQuaXuLy","ThoiGianCapNhat") ON public."DOI_SOAT_GIAO_DICH" TO retail_write_exec;
GRANT UPDATE ("SoDiemHienCo") ON public."KHACH_HANG" TO retail_write_exec;
GRANT UPDATE ("SoDiemThayDoi") ON public."LICH_SU_DIEM" TO retail_write_exec;
GRANT UPDATE ("TrangThai","ThoiGianHoanTat","MaQuanLyDuyet") ON public."PHIEU_TRA_HANG" TO retail_write_exec;
GRANT UPDATE ("SoLuongTra") ON public."CHI_TIET_TRA_HANG" TO retail_write_exec;
GRANT UPDATE ("SoLuongNhapLai") ON public."PHAN_BO_TRA_HANG" TO retail_write_exec;

GRANT INSERT ON public."TON_KHO", public."BIEN_DONG_KHO", public."PHAN_BO_CHUYEN_KHO",
    public."PHAN_BO_XUAT_KHO", public."LICH_SU_DOI_LO_CHUYEN_KHO", public."KIEM_DEM_CHUYEN_KHO",
    public."CHENH_LECH_CHUYEN_KHO", public."THANH_TOAN", public."DOI_SOAT_GIAO_DICH",
    public."PHAN_BO_BAN_HANG", public."LICH_SU_DIEM", public."PHIEU_TRA_HANG",
    public."CHI_TIET_TRA_HANG", public."PHAN_BO_TRA_HANG"
TO retail_write_exec;
GRANT INSERT ("MaNhanVien","NguonThaoTac","ThoiGianThaoTac","LoaiHanhDong","LoaiDoiTuong",
              "MaDoiTuong","DuLieuTruoc","DuLieuSau") ON public."NHAT_KY_HE_THONG" TO retail_write_exec;
-- Các đường INSERT dùng identity ngầm và RETURNING trên bảng, không gọi nextval trực tiếp.

GRANT EXECUTE ON PROCEDURE
    public.sp_xac_nhan_nhap_hang(text,text), public.sp_xac_nhan_xuat_kho(text,text,text),
    public.sp_xac_nhan_xuat_chuyen(text,text,jsonb), public.sp_nhan_chuyen_kho(text,text,text,jsonb,jsonb),
    public.sp_khoi_tao_thu_tien_ban(text,text,uuid,numeric,text),
    public.sp_ghi_nhan_thu_tien_ban(text,uuid,text,text,numeric,timestamptz,jsonb),
    public.sp_hoan_tat_ban_hang(text,text,uuid), public.sp_tiep_nhan_tra_hang(text,text,text,text,jsonb),
    public.sp_khoi_tao_hoan_tien_tra_hang(text,text,uuid),
    public.sp_ghi_nhan_hoan_tien_tra_hang(text,uuid,text,text,numeric,timestamptz,jsonb),
    public.sp_hoan_tat_tra_hang(text,text,uuid),
    public.sp_khoi_tao_hoan_tien_bu_tru(text,text,uuid,uuid,numeric,text,jsonb),
    public.sp_ghi_nhan_hoan_tien_bu_tru(text,uuid,text,text,numeric,timestamptz,jsonb),
    public.sp_hoan_tat_hoan_tien_bu_tru(text,uuid,text)
TO retail_write_exec;
GRANT EXECUTE ON FUNCTION public.fn_tinh_diem_thuong(numeric),
    public.fn_khoa_phieu_tra(text,text,boolean), public.fn_kiem_tra_phieu_tra(public."PHIEU_TRA_HANG",boolean),
    public.fn_hang_tra_du_dieu_kien(text,text,text,date,timestamptz),
    public.fn_bang_chung_hoan_tra(public."PHIEU_TRA_HANG",public."THANH_TOAN",uuid,timestamptz),
    public.fn_hoan_bu_tru_chan_ban(text), public.fn_khoa_hoa_don_hoan_bu_tru(text,text),
    public.fn_khoa_luot_hoan_bu_tru(text,uuid) TO retail_write_exec;

-- View gốc là security_invoker, nên executor đọc cần quyền trên nguồn của view.
GRANT SELECT ON public.v_mat_hang_dang_kinh_doanh, public.v_tong_hop_ton_kho, public.v_doanh_thu_chi_nhanh,
    public."CHI_NHANH", public."DANH_MUC", public."HANG_HOA", public."KHO_HANG", public."LO_HANG",
    public."TON_KHO", public."DINH_MUC_TON_KHO", public."HOA_DON", public."THANH_TOAN", public."PHIEU_TRA_HANG"
TO retail_read_exec;
GRANT SELECT ("MaKhachHang","SoDiemHienCo") ON public."KHACH_HANG" TO retail_read_exec;
GRANT SELECT ("MaHoaDon","MaPhieuTra","MaChiNhanh","MaYeuCau","LoaiGiaoDich","SoTienGiaoDich",
              "TrangThaiTien","TrangThaiNghiepVu") ON public."DOI_SOAT_GIAO_DICH" TO retail_read_exec;
GRANT SELECT ON public."NHAT_KY_HE_THONG" TO retail_read_exec;
