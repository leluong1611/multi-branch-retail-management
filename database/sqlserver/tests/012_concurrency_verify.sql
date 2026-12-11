SET NOCOUNT ON;
IF DB_NAME()<>'MultiBranchRetailCore_Test' THROW 52000,'Test database only.',1;
DECLARE @h varchar(32)=(SELECT MaHangHoa FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon='CONC_HD_A');
SELECT MaKho,MaHangHoa,SoLuongTon FROM dbo.TON_KHO WHERE MaKho='KH01' AND MaHangHoa=@h;
SELECT h.MaHoaDon,h.TrangThai,p.SoTienThanhToan FROM dbo.HOA_DON h LEFT JOIN dbo.THANH_TOAN p ON p.MaHoaDon=h.MaHoaDon WHERE h.MaHoaDon IN ('CONC_HD_A','CONC_HD_B');
SELECT d.MaHoaDon,b.LoaiBienDong,b.SoLuongBienDong FROM dbo.BIEN_DONG_KHO b JOIN dbo.CHI_TIET_HOA_DON d ON d.MaChiTietHoaDon=b.MaChiTietHoaDon WHERE d.MaHoaDon IN ('CONC_HD_A','CONC_HD_B');
IF NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho='KH01' AND MaHangHoa=@h AND SoLuongTon=0) OR NOT EXISTS(SELECT 1 FROM dbo.HOA_DON WHERE MaHoaDon='CONC_HD_A' AND TrangThai='HOAN_TAT') OR NOT EXISTS(SELECT 1 FROM dbo.HOA_DON WHERE MaHoaDon='CONC_HD_B' AND TrangThai='NHAP') OR (SELECT COUNT(*) FROM dbo.THANH_TOAN WHERE MaHoaDon IN ('CONC_HD_A','CONC_HD_B'))<>1 OR (SELECT COUNT(*) FROM dbo.BIEN_DONG_KHO b JOIN dbo.CHI_TIET_HOA_DON d ON d.MaChiTietHoaDon=b.MaChiTietHoaDon WHERE d.MaHoaDon IN ('CONC_HD_A','CONC_HD_B') AND b.LoaiBienDong='XUAT_BAN' AND b.SoLuongBienDong=-1)<>1 THROW 52004,'Final state check failed.',1;
SELECT 'FINAL_STATE_PASS' AS Result;
