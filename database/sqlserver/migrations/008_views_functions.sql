SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER VIEW dbo.vw_TonKho AS
SELECT k.MaChiNhanh,t.MaKho,t.MaHangHoa,h.TenHangHoa,t.SoLuongTon,h.GiaBan
FROM dbo.TON_KHO t JOIN dbo.KHO_HANG k ON k.MaKho=t.MaKho JOIN dbo.HANG_HOA h ON h.MaHangHoa=t.MaHangHoa;
GO
CREATE OR ALTER VIEW dbo.vw_DoanhThuNgay AS
SELECT h.MaChiNhanh,CONVERT(date,SWITCHOFFSET(h.ThoiGianHoanTat,'+07:00')) AS Ngay,COUNT_BIG(*) AS SoHoaDon,SUM(t.SoTienThanhToan) AS DoanhThu
FROM dbo.HOA_DON h JOIN dbo.THANH_TOAN t ON t.MaHoaDon=h.MaHoaDon WHERE h.TrangThai='HOAN_TAT'
GROUP BY h.MaChiNhanh,CONVERT(date,SWITCHOFFSET(h.ThoiGianHoanTat,'+07:00'));
GO
-- Intended for read-only catalog access; permissions are granted in migration 010.
CREATE OR ALTER VIEW dbo.vw_DanhMucCongKhai AS
SELECT h.MaHangHoa,h.TenHangHoa,d.TenDanhMuc,h.DonViTinh,h.GiaBan FROM dbo.HANG_HOA h JOIN dbo.DANH_MUC d ON d.MaDanhMuc=h.MaDanhMuc WHERE h.TrangThai=1;
GO
CREATE OR ALTER FUNCTION dbo.fn_TongTienHoaDon(@MaHoaDon varchar(32)) RETURNS decimal(38,0) AS
BEGIN
 RETURN (SELECT COALESCE(SUM(CONVERT(decimal(38,0),SoLuongBan)*DonGiaBan),0) FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon=@MaHoaDon);
END;
GO
-- @ThoiDiemUTC must be UTC, as required by SQL Server temporal history.
CREATE OR ALTER FUNCTION dbo.fn_GiaTaiThoiDiem(@MaHangHoa varchar(32),@ThoiDiemUTC datetime2) RETURNS TABLE AS RETURN
(SELECT MaHangHoa,GiaBan FROM dbo.HANG_HOA FOR SYSTEM_TIME AS OF @ThoiDiemUTC WHERE MaHangHoa=@MaHangHoa);
GO
