SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TaoHoaDon @MaHoaDon varchar(32), @MaNhanVien varchar(32), @MaKhachHang varchar(32)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @cn varchar(32);
 SELECT @cn=a.MaChiNhanh FROM dbo.TAI_KHOAN a JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=a.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT05' AND a.TrangThai=1 AND c.TrangThai=1;
 IF @cn IS NULL THROW 51201,'Sales access denied.',1;
 INSERT dbo.HOA_DON(MaHoaDon,MaChiNhanh,MaNhanVien,MaKhachHang) VALUES(@MaHoaDon,@cn,@MaNhanVien,@MaKhachHang);
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThemChiTietHoaDon @MaHoaDon varchar(32),@MaNhanVien varchar(32),@MaHangHoa varchar(32),@SoLuongBan int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.HOA_DON h WITH(UPDLOCK,HOLDLOCK) JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=h.MaNhanVien AND a.MaChiNhanh=h.MaChiNhanh WHERE h.MaHoaDon=@MaHoaDon AND h.MaNhanVien=@MaNhanVien AND h.TrangThai='NHAP' AND a.MaVaiTro='VT05' AND a.TrangThai=1) THROW 51202,'Draft or access invalid.',1;
 INSERT dbo.CHI_TIET_HOA_DON(MaHoaDon,MaHangHoa,SoLuongBan,DonGiaBan) SELECT @MaHoaDon,MaHangHoa,@SoLuongBan,GiaBan FROM dbo.HANG_HOA WHERE MaHangHoa=@MaHangHoa AND TrangThai=1;
 IF @@ROWCOUNT<>1 THROW 51203,'Product unavailable.',1;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThanhToanHoaDon @MaHoaDon varchar(32),@MaNhanVien varchar(32),@PhuongThuc varchar(20),@SoTien decimal(18,0)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 DECLARE @k varchar(32),@total decimal(38,0);
 SELECT @k=k.MaKho FROM dbo.HOA_DON h WITH(UPDLOCK,HOLDLOCK) JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=h.MaNhanVien AND a.MaChiNhanh=h.MaChiNhanh JOIN dbo.KHO_HANG k ON k.MaChiNhanh=h.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=h.MaChiNhanh WHERE h.MaHoaDon=@MaHoaDon AND h.MaNhanVien=@MaNhanVien AND h.TrangThai='NHAP' AND a.MaVaiTro='VT05' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1;
 IF @k IS NULL THROW 51202,'Draft or access invalid.',1;
 IF OBJECT_ID('dbo.trg_HoaDon_TichDiem','TR') IS NULL OR EXISTS(SELECT 1 FROM sys.triggers WHERE object_id=OBJECT_ID('dbo.trg_HoaDon_TichDiem') AND is_disabled=1) THROW 51209,'Loyalty trigger required.',1;
 SELECT @total=SUM(CONVERT(decimal(38,0),SoLuongBan)*DonGiaBan) FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon=@MaHoaDon;
 IF @total IS NULL OR @SoTien IS NULL OR @total<>@SoTien THROW 51204,'Empty invoice or incorrect payment.',1;
 IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON d JOIN dbo.HANG_HOA h ON h.MaHangHoa=d.MaHangHoa WHERE d.MaHoaDon=@MaHoaDon AND h.TrangThai=0) THROW 51203,'Product unavailable.',1;
 UPDATE t SET SoLuongTon=t.SoLuongTon-d.SoLuongBan FROM dbo.TON_KHO t JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHangHoa=t.MaHangHoa WHERE t.MaKho=@k AND d.MaHoaDon=@MaHoaDon AND t.SoLuongTon>=d.SoLuongBan;
 IF @@ROWCOUNT<>(SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon=@MaHoaDon) THROW 51205,'Insufficient stock.',1;
 INSERT dbo.BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietHoaDon) SELECT @k,MaHangHoa,'XUAT_BAN',-SoLuongBan,MaChiTietHoaDon FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon=@MaHoaDon;
 INSERT dbo.THANH_TOAN(MaHoaDon,PhuongThucThanhToan,SoTienThanhToan) VALUES(@MaHoaDon,@PhuongThuc,@SoTien);
 UPDATE dbo.HOA_DON SET TrangThai='HOAN_TAT',ThoiGianHoanTat=SYSDATETIMEOFFSET() WHERE MaHoaDon=@MaHoaDon;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH
END;
GO
