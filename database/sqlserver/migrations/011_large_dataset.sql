-- Synthetic performance fixture; not a production migration.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME() <> 'MultiBranchRetailCore_Perf' THROW 52000,'Perf database only.',1;
IF EXISTS(SELECT 1 FROM dbo.HOA_DON) OR EXISTS(SELECT 1 FROM dbo.BIEN_DONG_KHO) OR EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE SoLuongTon<>0) THROW 52001,'Expected unused fixture.',1;
IF OBJECT_ID('dbo.trg_HoaDon_TichDiem','TR') IS NULL THROW 52002,'Install migration 007 first.',1;
BEGIN TRY
BEGIN TRAN;
SELECT ROW_NUMBER() OVER(ORDER BY MaHangHoa)-1 AS n,MaHangHoa,GiaBan INTO #Products FROM dbo.HANG_HOA WHERE TrangThai=1;
SELECT ROW_NUMBER() OVER(ORDER BY k.MaKho)-1 AS n,k.MaKho,k.MaChiNhanh,a.MaNhanVien INTO #Branches FROM dbo.KHO_HANG k CROSS APPLY(SELECT TOP 1 MaNhanVien FROM dbo.TAI_KHOAN WHERE MaChiNhanh=k.MaChiNhanh AND MaVaiTro='VT05' AND TrangThai=1 ORDER BY MaNhanVien) a;
SELECT ROW_NUMBER() OVER(ORDER BY MaKhachHang)-1 AS n,MaKhachHang INTO #Customers FROM dbo.KHACH_HANG;
IF (SELECT COUNT(*) FROM #Products)<>100 OR (SELECT COUNT(*) FROM #Branches)<>5 OR (SELECT COUNT(*) FROM #Customers)<>500 THROW 52003,'Unexpected master data.',1;
DECLARE @ncc varchar(32)=(SELECT MIN(MaNhaCungCap) FROM dbo.NHA_CUNG_CAP),@now datetimeoffset=SYSDATETIMEOFFSET();
INSERT dbo.PHIEU_NHAP(MaPhieuNhap,MaKho,MaNhaCungCap,MaNhanVien,ThoiGianLap,ThoiGianXacNhan,TrangThai)
SELECT 'PERF_PN'+b.MaKho,b.MaKho,@ncc,a.MaNhanVien,DATEADD(day,-366,@now),DATEADD(day,-366,@now),'XAC_NHAN' FROM #Branches b CROSS APPLY(SELECT TOP 1 MaNhanVien FROM dbo.TAI_KHOAN WHERE MaChiNhanh=b.MaChiNhanh AND MaVaiTro='VT04' AND TrangThai=1 ORDER BY MaNhanVien) a;
INSERT dbo.CHI_TIET_PHIEU_NHAP(MaPhieuNhap,MaHangHoa,SoLuongNhap,GiaNhap) SELECT h.MaPhieuNhap,p.MaHangHoa,1000,p.GiaBan FROM dbo.PHIEU_NHAP h CROSS JOIN #Products p;
UPDATE dbo.TON_KHO SET SoLuongTon=1000;
INSERT dbo.BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietNhap,ThoiGianBienDong) SELECT h.MaKho,d.MaHangHoa,'NHAP_KHO',d.SoLuongNhap,d.MaChiTietNhap,h.ThoiGianXacNhan FROM dbo.CHI_TIET_PHIEU_NHAP d JOIN dbo.PHIEU_NHAP h ON h.MaPhieuNhap=d.MaPhieuNhap;
;WITH digits AS (SELECT n FROM (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)) SELECT a.n+10*b.n+100*c.n+1000*d.n AS n INTO #Nums FROM digits a CROSS JOIN digits b CROSS JOIN digits c CROSS JOIN digits d;
INSERT dbo.HOA_DON(MaHoaDon,MaChiNhanh,MaNhanVien,MaKhachHang,ThoiGianLap) SELECT CONCAT('PERF_HD',n.n),b.MaChiNhanh,b.MaNhanVien,c.MaKhachHang,DATEADD(day,-(n.n%365),@now) FROM #Nums n JOIN #Branches b ON b.n=n.n%5 JOIN #Customers c ON c.n=n.n%500;
INSERT dbo.CHI_TIET_HOA_DON(MaHoaDon,MaHangHoa,SoLuongBan,DonGiaBan) SELECT CONCAT('PERF_HD',n.n),p.MaHangHoa,1,p.GiaBan FROM #Nums n CROSS JOIN (VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(i) JOIN #Products p ON p.n=(n.n/5+v.i)%100;
UPDATE t SET SoLuongTon=t.SoLuongTon-s.qty FROM dbo.TON_KHO t JOIN (SELECT b.MaKho,d.MaHangHoa,SUM(d.SoLuongBan) qty FROM dbo.CHI_TIET_HOA_DON d JOIN dbo.HOA_DON h ON h.MaHoaDon=d.MaHoaDon JOIN #Branches b ON b.MaChiNhanh=h.MaChiNhanh GROUP BY b.MaKho,d.MaHangHoa) s ON s.MaKho=t.MaKho AND s.MaHangHoa=t.MaHangHoa;
INSERT dbo.BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietHoaDon,ThoiGianBienDong) SELECT b.MaKho,d.MaHangHoa,'XUAT_BAN',-d.SoLuongBan,d.MaChiTietHoaDon,h.ThoiGianLap FROM dbo.CHI_TIET_HOA_DON d JOIN dbo.HOA_DON h ON h.MaHoaDon=d.MaHoaDon JOIN #Branches b ON b.MaChiNhanh=h.MaChiNhanh;
INSERT dbo.THANH_TOAN(MaHoaDon,PhuongThucThanhToan,SoTienThanhToan,ThoiGianThanhToan) SELECT h.MaHoaDon,CASE WHEN SUM(d.SoLuongBan*d.DonGiaBan)=0 THEN NULL ELSE 'TIEN_MAT' END,SUM(d.SoLuongBan*d.DonGiaBan),h.ThoiGianLap FROM dbo.HOA_DON h JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHoaDon=h.MaHoaDon GROUP BY h.MaHoaDon,h.ThoiGianLap;
UPDATE dbo.HOA_DON SET TrangThai='HOAN_TAT',ThoiGianHoanTat=ThoiGianLap;
IF (SELECT COUNT(*) FROM dbo.HOA_DON)<>10000 OR (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON)<>100000 OR (SELECT SUM(SoLuongTon) FROM dbo.TON_KHO)<>400000 THROW 52004,'Fixture count mismatch.',1;
IF EXISTS(SELECT 1 FROM dbo.TON_KHO t OUTER APPLY(SELECT SUM(b.SoLuongBienDong) qty FROM dbo.BIEN_DONG_KHO b WHERE b.MaKho=t.MaKho AND b.MaHangHoa=t.MaHangHoa) s WHERE t.SoLuongTon<>COALESCE(s.qty,0)) THROW 52005,'Stock ledger mismatch.',1;
IF EXISTS(SELECT 1 FROM dbo.KHACH_HANG k OUTER APPLY(SELECT SUM(l.SoDiemThayDoi) pts FROM dbo.LICH_SU_DIEM l WHERE l.MaKhachHang=k.MaKhachHang) s WHERE k.SoDiemHienCo<>COALESCE(s.pts,0)) THROW 52006,'Loyalty mismatch.',1;
COMMIT;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
SELECT (SELECT COUNT(*) FROM dbo.HOA_DON) AS HoaDon,(SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON) AS ChiTiet,(SELECT COUNT(*) FROM dbo.THANH_TOAN) AS ThanhToan,(SELECT SUM(SoLuongTon) FROM dbo.TON_KHO) AS TonKho;
