-- Chỉ gọi từ security_permissions_validation.py sau khi xác nhận cụm thử.
\set ON_ERROR_STOP on
BEGIN;
CREATE ROLE sec013_admin LOGIN IN ROLE db_admin;
CREATE ROLE sec013_chain LOGIN IN ROLE db_app;
CREATE ROLE sec013_manager LOGIN IN ROLE db_app;
CREATE ROLE sec013_warehouse LOGIN IN ROLE db_app;
CREATE ROLE sec013_warehouse2 LOGIN IN ROLE db_app;
CREATE ROLE sec013_seller LOGIN IN ROLE db_app;
CREATE ROLE sec013_seller2 LOGIN IN ROLE db_app;
CREATE ROLE sec013_blocked LOGIN IN ROLE db_app;
CREATE ROLE sec013_unmapped LOGIN IN ROLE db_app;
CREATE ROLE sec013_report LOGIN IN ROLE db_readonly;
CREATE ROLE sec013_report_chain LOGIN IN ROLE db_readonly;
CREATE ROLE sec013_auditor LOGIN IN ROLE db_app;
UPDATE public."TAI_KHOAN" SET "TrangThai" = 'KHOA' WHERE "MaNhanVien" = 'NV020';
INSERT INTO retail_security.login_binding
SELECT r.rolname,r.oid,v.nv FROM pg_roles r JOIN (
    VALUES ('sec013_chain','NV002'),('sec013_manager','NV003'),('sec013_warehouse','NV008'),
           ('sec013_warehouse2','NV010'),('sec013_seller','NV018'),('sec013_seller2','NV019'),
           ('sec013_blocked','NV020'),('sec013_report','NV003'),('sec013_report_chain','NV002'),('sec013_auditor','NV001')
) v(login,nv) ON r.rolname=v.login;

INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung") VALUES ('HH086','SEC013-LOT',NULL);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('SEC013-IN','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES ('SEC013-IN','HH086','SEC013-LOT',12,1000);
INSERT INTO public."PHIEU_XUAT" ("MaPhieuXuat","MaKho","MaNhanVien","ThoiGianLap","TrangThai","LyDoXuat")
VALUES ('SEC013-OUT','KH01','NV008',clock_timestamp(),'DA_LAP','Kiểm thử');
INSERT INTO public."CHI_TIET_PHIEU_XUAT" ("MaPhieuXuat","MaHangHoa","MaLo","SoLuongXuat")
VALUES ('SEC013-OUT','HH086','SEC013-LOT',1);
INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","ThoiGianLap","TrangThai")
VALUES ('SEC013-XFER','KH01','KH02','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau")
VALUES (21301,'SEC013-XFER','HH086','SEC013-LOT',3);
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","TrangThai")
VALUES ('SEC013-SALE','CN01','NV018','KH0001',clock_timestamp(),'DA_LAP'),
       ('SEC013-COMP','CN01','NV018',NULL,clock_timestamp(),'DA_LAP'),
       ('SEC013-OTHER','CN02','NV019',NULL,clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (21301,'SEC013-SALE','HH086',1,10000),(21302,'SEC013-COMP','HH086',1,10000),
       (21303,'SEC013-OTHER','HH086',1,0);
COMMIT;
