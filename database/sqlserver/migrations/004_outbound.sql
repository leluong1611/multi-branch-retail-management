-- SQL Server 2022. Warehouse procedures. Execute with sqlcmd -b.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TaoPhieuXuat @MaPhieuXuat varchar(32), @MaKho varchar(32), @MaNhanVien varchar(32), @LyDoXuat nvarchar(255)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 INSERT dbo.PHIEU_XUAT (MaPhieuXuat,MaKho,MaNhanVien,LyDoXuat) VALUES (@MaPhieuXuat,@MaKho,@MaNhanVien,@LyDoXuat);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThemChiTietPhieuXuat @MaPhieuXuat varchar(32), @MaNhanVien varchar(32), @MaHangHoa varchar(32), @SoLuongXuat int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @MaKho varchar(32); SELECT @MaKho=MaKho FROM dbo.PHIEU_XUAT WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuXuat=@MaPhieuXuat AND TrangThai='NHAP'; IF @MaKho IS NULL THROW 51002, 'Draft not found.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 IF NOT EXISTS (SELECT 1 FROM dbo.HANG_HOA WHERE MaHangHoa=@MaHangHoa AND TrangThai=1) THROW 51003, 'Inactive or missing product.', 1;
 INSERT dbo.CHI_TIET_PHIEU_XUAT (MaPhieuXuat,MaHangHoa,SoLuongXuat) VALUES (@MaPhieuXuat,@MaHangHoa,@SoLuongXuat);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XacNhanPhieuXuat @MaPhieuXuat varchar(32), @MaNhanVien varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @MaKho varchar(32); SELECT @MaKho=MaKho FROM dbo.PHIEU_XUAT WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuXuat=@MaPhieuXuat AND TrangThai='NHAP'; IF @MaKho IS NULL THROW 51002, 'Draft not found.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 IF NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_PHIEU_XUAT WHERE MaPhieuXuat=@MaPhieuXuat) THROW 51004, 'Empty document.', 1;
 IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_PHIEU_XUAT d JOIN dbo.HANG_HOA h ON h.MaHangHoa=d.MaHangHoa WHERE d.MaPhieuXuat=@MaPhieuXuat AND h.TrangThai=0) THROW 51003, 'Inactive product.', 1;
 DECLARE @items TABLE (MaHangHoa varchar(32) PRIMARY KEY, Qty bigint NOT NULL);
 INSERT @items SELECT MaHangHoa,SUM(CONVERT(bigint,SoLuongXuat)) FROM dbo.CHI_TIET_PHIEU_XUAT WHERE MaPhieuXuat=@MaPhieuXuat GROUP BY MaHangHoa;
 UPDATE t SET SoLuongTon=CONVERT(int,CONVERT(bigint,t.SoLuongTon)-i.Qty) FROM dbo.TON_KHO t JOIN @items i ON i.MaHangHoa=t.MaHangHoa WHERE t.MaKho=@MaKho AND t.SoLuongTon>=i.Qty;
 IF @@ROWCOUNT<>(SELECT COUNT(*) FROM @items) THROW 51005, 'Insufficient stock or quantity overflow.', 1;
 INSERT dbo.BIEN_DONG_KHO (MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietXuat) SELECT @MaKho,MaHangHoa,'XUAT_KHO',-SoLuongXuat,MaChiTietXuat FROM dbo.CHI_TIET_PHIEU_XUAT WHERE MaPhieuXuat=@MaPhieuXuat;
 UPDATE dbo.PHIEU_XUAT SET TrangThai='XAC_NHAN',ThoiGianXacNhan=SYSDATETIMEOFFSET() WHERE MaPhieuXuat=@MaPhieuXuat;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
