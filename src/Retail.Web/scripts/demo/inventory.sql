SET NOCOUNT ON;
SET DATEFIRST 1;
DECLARE @q nvarchar(max);
SELECT @q=STRING_AGG(CONVERT(nvarchar(max),'SELECT '''+name+''',COUNT_BIG(*) FROM dbo.'+QUOTENAME(name)), ' UNION ALL ') WITHIN GROUP(ORDER BY name) FROM sys.tables;
EXEC(@q);
SELECT 'Sales',c.MaChiNhanh,c.TenChiNhanh,COUNT(*),COUNT(h.MaKhachHang),SUM(t.SoTienThanhToan),SUM(ISNULL(l.SoDiemThayDoi,0)) FROM HOA_DON h JOIN CHI_NHANH c ON c.MaChiNhanh=h.MaChiNhanh JOIN THANH_TOAN t ON t.MaHoaDon=h.MaHoaDon LEFT JOIN LICH_SU_DIEM l ON l.MaHoaDon=h.MaHoaDon GROUP BY c.MaChiNhanh,c.TenChiNhanh ORDER BY c.MaChiNhanh;
SELECT 'Stock',MaKho,SUM(SoLuongTon),SUM(IIF(SoLuongTon=0,1,0)),SUM(IIF(SoLuongTon BETWEEN 1 AND 5,1,0)),MAX(SoLuongTon) FROM TON_KHO GROUP BY MaKho ORDER BY MaKho;
SELECT 'Transfer',TrangThai,COUNT(*) FROM PHIEU_CHUYEN_KHO GROUP BY TrangThai;
SELECT 'Pay',PhuongThucThanhToan,COUNT(*),SUM(SoTienThanhToan) FROM THANH_TOAN GROUP BY PhuongThucThanhToan;
SELECT 'Days',MIN(ThoiGianHoanTat),MAX(ThoiGianHoanTat),COUNT(DISTINCT CONVERT(date,ThoiGianHoanTat)),COUNT(DISTINCT MaKhachHang) FROM HOA_DON;
SELECT 'Month',CONVERT(char(7),Ngay,126),SUM(SoHoaDon),SUM(DoanhThu) FROM vw_DoanhThuNgay GROUP BY CONVERT(char(7),Ngay,126) ORDER BY 2;
SELECT 'Weekend',IIF(DATEPART(weekday,Ngay)>5,1,0),COUNT(*),AVG(total) FROM (SELECT Ngay,SUM(DoanhThu) total FROM vw_DoanhThuNgay GROUP BY Ngay) a GROUP BY IIF(DATEPART(weekday,Ngay)>5,1,0);
SELECT TOP 3 'Top',d.MaHangHoa,h.TenHangHoa,SUM(SoLuongBan) FROM CHI_TIET_HOA_DON d JOIN HANG_HOA h ON d.MaHangHoa=h.MaHangHoa GROUP BY d.MaHangHoa,h.TenHangHoa ORDER BY 4 DESC;
SELECT TOP 1 'Slow',d.MaHangHoa,h.TenHangHoa,SUM(SoLuongBan) FROM CHI_TIET_HOA_DON d JOIN HANG_HOA h ON d.MaHangHoa=h.MaHangHoa GROUP BY d.MaHangHoa,h.TenHangHoa ORDER BY 4;
SELECT 'Example',MaHangHoa,SoLuongTon FROM TON_KHO WHERE MaKho='KH01' AND MaHangHoa IN ('HH001','HH099','HH100');
SELECT TOP 1 'OldPrice',MaHoaDon,DonGiaBan FROM CHI_TIET_HOA_DON WHERE MaHangHoa='HH001' ORDER BY MaHoaDon;
SELECT 'Status',p.MaPhieuChuyen,MaKhoNguon,MaKhoDich,TrangThai,MaHangHoa,SoLuongThucGui,SoLuongThucNhan FROM PHIEU_CHUYEN_KHO p JOIN CHI_TIET_CHUYEN_KHO d ON p.MaPhieuChuyen=d.MaPhieuChuyen WHERE p.MaPhieuChuyen IN ('PC1001','PC1002','PC1061','PC1066','PC1071');
SELECT 'Points',COUNT(*),SUM(SoDiemHienCo),MAX(SoDiemHienCo) FROM KHACH_HANG WHERE SoDiemHienCo>0;

