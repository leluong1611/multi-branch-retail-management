-- Unique theo dieu kien, bao ve hieu ung o cap co so du lieu.

CREATE UNIQUE INDEX ux_thanh_toan_mot_thanh_cong ON public."THANH_TOAN" ("MaHoaDon")
  WHERE "KetQuaThanhToan" = 'THANH_CONG';

CREATE UNIQUE INDEX ux_phieu_tra_mot_hoan_tat ON public."PHIEU_TRA_HANG" ("MaHoaDonGoc")
  WHERE "TrangThai" = 'HOAN_TAT';

CREATE UNIQUE INDEX ux_doi_soat_nghia_vu_tien ON public."DOI_SOAT_GIAO_DICH" ("KhoaNghiaVu")
  WHERE "TrangThaiTien" IN ('CHUA_THUC_HIEN', 'CHUA_XAC_DINH', 'DA_THUC_HIEN');

CREATE UNIQUE INDEX ux_lich_su_diem_hoa_don_loai ON public."LICH_SU_DIEM" ("MaHoaDon", "LoaiBienDong")
  WHERE "MaHoaDon" IS NOT NULL;

CREATE UNIQUE INDEX ux_lich_su_diem_phieu_tra_loai ON public."LICH_SU_DIEM" ("MaPhieuTra", "LoaiBienDong")
  WHERE "MaPhieuTra" IS NOT NULL;

CREATE UNIQUE INDEX ux_bien_dong_tang_lan_nhan ON public."BIEN_DONG_KHO" ("MaLanNhan")
  WHERE "SoLuongBienDong" > 0;

CREATE UNIQUE INDEX ux_bien_dong_giam_xuat ON public."BIEN_DONG_KHO" ("MaChiTietXuat", "MaLanNhan")
  WHERE "MaChiTietXuat" IS NOT NULL;

CREATE UNIQUE INDEX ux_bien_dong_giam_chuyen ON public."BIEN_DONG_KHO" ("MaChiTietChuyen", "MaLanNhan")
  WHERE "MaChiTietChuyen" IS NOT NULL;

CREATE UNIQUE INDEX ux_bien_dong_giam_hoadon ON public."BIEN_DONG_KHO" ("MaChiTietHoaDon", "MaLanNhan")
  WHERE "MaChiTietHoaDon" IS NOT NULL;
