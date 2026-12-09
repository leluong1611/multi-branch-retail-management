-- Run only in a separate test database. Fixtures are rolled back.
BEGIN;
SET LOCAL search_path TO pg_catalog, public;

DO $$
BEGIN
  IF (SELECT count(*) FROM information_schema.tables
      WHERE table_schema = 'public' AND table_type = 'BASE TABLE') <> 35
     OR (SELECT count(*) FROM information_schema.columns
         JOIN information_schema.tables USING (table_catalog, table_schema, table_name)
         WHERE table_schema = 'public' AND table_type = 'BASE TABLE') <> 218
     OR (SELECT count(*) FROM retail_migration.schema_version WHERE version BETWEEN 1 AND 3) <> 3 THEN
    RAISE EXCEPTION 'Unexpected schema or migration count';
  END IF;
END
$$;

INSERT INTO public."CHI_NHANH" VALUES
  ('T20-C1', 'Test one', 'Synthetic address', '0000000001', 'HOAT_DONG'),
  ('T20-C2', 'Test two', 'Synthetic address', '0000000002', 'HOAT_DONG');
INSERT INTO public."KHO_HANG" VALUES
  ('T20-K1', 'T20-C1', 'Test warehouse one', 'HOAT_DONG'),
  ('T20-K2', 'T20-C2', 'Test warehouse two', 'HOAT_DONG');
INSERT INTO public."VAI_TRO" ("MaVaiTro", "TenVaiTro") VALUES ('T20-V', 'Smoke test');
INSERT INTO public."TAI_KHOAN"
  ("MaNhanVien", "HoTen", "TenDangNhap", "MatKhauHash", "MaVaiTro", "MaChiNhanh", "TrangThai")
VALUES ('T20-NV', 'Synthetic tester', 't20-smoke', '[synthetic hash placeholder]', 'T20-V', 'T20-C1', 'HOAT_DONG');
INSERT INTO public."DANH_MUC" ("MaDanhMuc", "TenDanhMuc") VALUES ('T20-DM', 'Test category');
INSERT INTO public."HANG_HOA"
  ("MaHangHoa", "TenHangHoa", "MaDanhMuc", "DonViTinh", "GiaBan", "LoaiQuanLyHSD", "TrangThai")
VALUES ('T20-HH', 'Test product', 'T20-DM', 'unit', 0, 'KHONG_HSD', 'HOAT_DONG');
INSERT INTO public."LO_HANG" ("MaHangHoa", "MaLo") VALUES ('T20-HH', 'T20-L1');
INSERT INTO public."NHA_CUNG_CAP"
  ("MaNhaCungCap", "TenNhaCungCap", "DiaChi", "SoDienThoai")
VALUES ('T20-NCC', 'Test supplier', 'Synthetic address', '0000000003');
INSERT INTO public."PHIEU_NHAP"
  ("MaPhieuNhap", "MaKho", "MaNhaCungCap", "MaNhanVien", "ThoiGianLap", "ThoiGianXacNhan", "TrangThai")
VALUES ('T20-PN', 'T20-K1', 'T20-NCC', 'T20-NV', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'HOAN_TAT');
INSERT INTO public."CHI_TIET_PHIEU_NHAP"
  ("MaChiTietNhap", "MaPhieuNhap", "MaHangHoa", "MaLo", "SoLuongNhap", "GiaNhap")
VALUES (-2001, 'T20-PN', 'T20-HH', 'T20-L1', 2, 0);
INSERT INTO public."TON_KHO"
  ("MaLanNhan", "MaKho", "MaHangHoa", "MaLo", "ThoiGianNhan", "SoLuongNhan", "SoLuongTon", "MaChiTietNhap")
VALUES (-2002, 'T20-K1', 'T20-HH', 'T20-L1', CURRENT_TIMESTAMP, 2, 2, -2001);
-- Unselected composite FKs share a non-null receipt. This valid insert exercises MATCH SIMPLE.
INSERT INTO public."BIEN_DONG_KHO"
  ("MaBienDong", "MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong")
VALUES (-2003, -2002, 'NHAP_KHO', 2, CURRENT_TIMESTAMP);

INSERT INTO public."PHIEU_CHUYEN_KHO"
  ("MaPhieuChuyen", "MaKhoNguon", "MaKhoDich", "MaNVLap", "ThoiGianLap", "TrangThai")
VALUES ('T20-PC', 'T20-K1', 'T20-K2', 'T20-NV', CURRENT_TIMESTAMP, 'NHAP');
INSERT INTO public."CHI_TIET_CHUYEN_KHO"
  ("MaChiTietChuyen", "MaPhieuChuyen", "MaHangHoa", "MaLo", "SoLuongYeuCau")
VALUES (-2004, 'T20-PC', 'T20-HH', 'T20-L1', 1),
       (-2005, 'T20-PC', 'T20-HH', 'T20-L1', 1);
INSERT INTO public."KIEM_DEM_CHUYEN_KHO"
  ("MaLanKiemDem", "MaChiTietChuyen", "MaNhanVien", "SoLuongKiemDem", "ThoiGianKiemDem")
VALUES (-2006, -2004, 'T20-NV', 1, CURRENT_TIMESTAMP);
UPDATE public."CHI_TIET_CHUYEN_KHO" SET "MaLanKiemDemChot" = -2006
WHERE "MaChiTietChuyen" = -2004;

INSERT INTO public."HOA_DON"
  ("MaHoaDon", "MaChiNhanh", "MaNhanVien", "ThoiGianLap", "TrangThai")
VALUES ('T20-HD', 'T20-C1', 'T20-NV', CURRENT_TIMESTAMP, 'DA_LAP');
INSERT INTO public."THANH_TOAN"
  ("MaThanhToan", "MaHoaDon", "SoTienThanhToan", "ThoiGianThanhToan", "KetQuaThanhToan")
VALUES (-2007, 'T20-HD', 0, CURRENT_TIMESTAMP, 'THANH_CONG'),
       (-2008, 'T20-HD', NULL, CURRENT_TIMESTAMP, 'THAT_BAI');

-- An unresolved receipt blocks another attempt on the same obligation even with another UUID.
INSERT INTO public."DOI_SOAT_GIAO_DICH"
  ("MaDoiSoat", "MaYeuCau", "KhoaNghiaVu", "MaChiNhanh", "MaNhanVien", "LoaiGiaoDich",
   "SoTienGiaoDich", "PhuongThucThanhToan", "TrangThaiTien", "TrangThaiNghiepVu",
   "ThoiGianKhoiTao", "ThoiGianCapNhat")
VALUES (-2011, '00000000-0000-4000-8000-000000002011', 'T20-OBLIGATION', 'T20-C1', 'T20-NV',
        'NHAN_TIEN_BAN', 20000, 'TIEN_MAT', 'CHUA_XAC_DINH', 'CHO_DOI_SOAT',
        CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

DO $$
DECLARE
  actual text;
BEGIN
  IF (SELECT "SoDiemSuDung" FROM public."HOA_DON" WHERE "MaHoaDon" = 'T20-HD') <> 0 THEN
    RAISE EXCEPTION 'Expected SoDiemSuDung DEFAULT 0';
  END IF;

  BEGIN
    UPDATE public."TON_KHO" SET "SoLuongTon" = -1 WHERE "MaLanNhan" = -2002;
    RAISE EXCEPTION 'Negative stock was accepted';
  EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ck_ton_kho_soluongton' THEN RAISE; END IF;
  END;

  BEGIN
    UPDATE public."CHI_TIET_CHUYEN_KHO" SET "MaLanKiemDemChot" = -2006
    WHERE "MaChiTietChuyen" = -2005;
    RAISE EXCEPTION 'Count from another transfer line was accepted';
  EXCEPTION WHEN foreign_key_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'fk_chi_tiet_chuyen_kho_machitietchuyen' THEN RAISE; END IF;
  END;

  BEGIN
    INSERT INTO public."THANH_TOAN"
      ("MaThanhToan", "MaHoaDon", "SoTienThanhToan", "ThoiGianThanhToan", "KetQuaThanhToan")
    VALUES (-2009, 'T20-HD', 0, CURRENT_TIMESTAMP, 'THANH_CONG');
    RAISE EXCEPTION 'Duplicate successful payment was accepted';
  EXCEPTION WHEN unique_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ux_thanh_toan_mot_thanh_cong' THEN RAISE; END IF;
  END;

  BEGIN
    UPDATE public."THANH_TOAN" SET "PhuongThucThanhToan" = 'TIEN_MAT' WHERE "MaThanhToan" = -2007;
    RAISE EXCEPTION 'Zero payment with a method was accepted';
  EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ck_thanh_toan_thanh_cong' THEN RAISE; END IF;
  END;

  BEGIN
    UPDATE public."TON_KHO" SET "MaChiTietTra" = -2099 WHERE "MaLanNhan" = -2002;
    RAISE EXCEPTION 'Incomplete return source was accepted';
  EXCEPTION WHEN check_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ck_ton_kho_mot_nguon' THEN RAISE; END IF;
  END;

  BEGIN
    INSERT INTO public."BIEN_DONG_KHO"
      ("MaBienDong", "MaLanNhan", "LoaiBienDong", "SoLuongBienDong", "ThoiGianBienDong")
    VALUES (-2010, -2002, 'NHAP_KHO', 2, CURRENT_TIMESTAMP);
    RAISE EXCEPTION 'Duplicate receipt movement was accepted';
  EXCEPTION WHEN unique_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ux_bien_dong_tang_lan_nhan' THEN RAISE; END IF;
  END;

  BEGIN
    INSERT INTO public."DOI_SOAT_GIAO_DICH"
      ("MaDoiSoat", "MaYeuCau", "KhoaNghiaVu", "MaChiNhanh", "MaNhanVien", "LoaiGiaoDich",
       "SoTienGiaoDich", "PhuongThucThanhToan", "TrangThaiTien", "TrangThaiNghiepVu",
       "ThoiGianKhoiTao", "ThoiGianCapNhat")
    VALUES (-2012, '00000000-0000-4000-8000-000000002012', 'T20-OBLIGATION', 'T20-C1', 'T20-NV',
            'NHAN_TIEN_BAN', 20000, 'TIEN_MAT', 'CHUA_THUC_HIEN', 'CHUA_XU_LY',
            CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);
    RAISE EXCEPTION 'Duplicate unresolved money obligation was accepted';
  EXCEPTION WHEN unique_violation THEN
    GET STACKED DIAGNOSTICS actual = CONSTRAINT_NAME;
    IF actual <> 'ux_doi_soat_nghia_vu_tien' THEN RAISE; END IF;
  END;
  RAISE NOTICE 'Smoke passed: schema counts, default, MATCH SIMPLE, selected count, zero payment and 7 rejected violations';
END
$$;

ROLLBACK;
