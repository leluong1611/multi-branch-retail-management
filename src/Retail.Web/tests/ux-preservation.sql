SET NOCOUNT ON;
IF OBJECT_ID(N'dbo.WebComposeMigration',N'U') IS NULL THROW 53500,'Expected local demo database.',1;
SELECT MaKho,SoLuongTon FROM dbo.TON_KHO WHERE MaHangHoa='HH001' AND MaKho IN ('KH01','KH02') ORDER BY MaKho;
SELECT DISTINCT GiaBan FROM dbo.HANG_HOA FOR SYSTEM_TIME ALL WHERE MaHangHoa='HH001' ORDER BY GiaBan;
SELECT MaChiNhanh,SUM(DoanhThu) AS DoanhThu FROM dbo.vw_DoanhThuNgay
WHERE MaChiNhanh IN ('CN01','CN02') GROUP BY MaChiNhanh ORDER BY MaChiNhanh;
SELECT MaKhachHang,SoDiemHienCo FROM dbo.KHACH_HANG WHERE MaKhachHang='KH0001';
SELECT p.MaPhieuChuyen,p.TrangThai,d.SoLuongThucGui,d.SoLuongThucNhan
FROM dbo.PHIEU_CHUYEN_KHO p JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaPhieuChuyen=p.MaPhieuChuyen
WHERE p.MaKhoNguon='KH01' AND p.MaKhoDich='KH02' AND d.MaHangHoa='HH001' AND d.SoLuongThucGui=20
ORDER BY p.MaPhieuChuyen;
