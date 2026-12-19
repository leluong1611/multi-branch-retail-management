SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebChuyenKho(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT p.MaPhieuChuyen, p.MaKhoNguon, p.MaKhoDich, p.ThoiGianLap, p.TrangThai,
           CONVERT(bit, CASE WHEN a.MaVaiTro='VT04' AND a.MaChiNhanh=s.MaChiNhanh THEN 1 ELSE 0 END) AS CanSend,
           CONVERT(bit, CASE WHEN a.MaVaiTro='VT04' AND a.MaChiNhanh=d.MaChiNhanh THEN 1 ELSE 0 END) AS CanReceive,
           CONVERT(bit, CASE WHEN a.MaVaiTro='VT03' AND a.MaChiNhanh=d.MaChiNhanh THEN 1 ELSE 0 END) AS CanResolve
    FROM dbo.PHIEU_CHUYEN_KHO p
    JOIN dbo.KHO_HANG s ON s.MaKho=p.MaKhoNguon
    JOIN dbo.KHO_HANG d ON d.MaKho=p.MaKhoDich
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    WHERE a.MaVaiTro='VT02' OR (a.MaVaiTro IN ('VT03','VT04') AND a.MaChiNhanh IN (s.MaChiNhanh,d.MaChiNhanh))
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebChiTietChuyen(@nv varchar(32), @id varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT l.MaChiTietChuyen, l.MaHangHoa, l.SoLuongYeuCau, l.SoLuongThucGui,
           l.SoLuongThucNhan, c.SoLuongKiemDem, c.SoLuongThatThoat, c.LyDoChenhLech, c.TrangThaiXuLy
    FROM dbo.fn_WebChuyenKho(@nv) p
    JOIN dbo.CHI_TIET_CHUYEN_KHO l ON l.MaPhieuChuyen=p.MaPhieuChuyen
    LEFT JOIN dbo.CHENH_LECH_CHUYEN_KHO c ON c.MaChiTietChuyen=l.MaChiTietChuyen
    WHERE p.MaPhieuChuyen=@id
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebHoaDon(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT h.MaHoaDon, h.MaChiNhanh, h.MaKhachHang, h.ThoiGianLap, h.TrangThai,
           t.PhuongThucThanhToan,t.SoTienThanhToan,l.SoDiemThayDoi
    FROM dbo.HOA_DON h
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    LEFT JOIN dbo.THANH_TOAN t ON t.MaHoaDon=h.MaHoaDon
    LEFT JOIN dbo.LICH_SU_DIEM l ON l.MaHoaDon=h.MaHoaDon
    WHERE a.MaVaiTro='VT02' OR (a.MaVaiTro IN ('VT03','VT05') AND a.MaChiNhanh=h.MaChiNhanh)
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebChiTietHoaDon(@nv varchar(32), @id varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT d.MaHangHoa,d.SoLuongBan,d.DonGiaBan
    FROM dbo.fn_WebHoaDon(@nv) h
    JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHoaDon=h.MaHoaDon
    WHERE h.MaHoaDon=@id
);
GO
GRANT SELECT ON dbo.fn_WebChuyenKho TO db_app;
GRANT SELECT ON dbo.fn_WebChiTietChuyen TO db_app;
GRANT SELECT ON dbo.fn_WebHoaDon TO db_app;
GRANT SELECT ON dbo.fn_WebChiTietHoaDon TO db_app;
-- The existing payment procedure checks loyalty-trigger metadata before writing.
GRANT VIEW DEFINITION ON OBJECT::dbo.HOA_DON TO db_app;
GO
