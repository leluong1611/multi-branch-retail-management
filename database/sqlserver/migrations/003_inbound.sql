-- SQL Server 2022. Warehouse procedures. Execute with sqlcmd -b.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TaoPhieuNhap @MaPhieuNhap varchar(32), @MaKho varchar(32), @MaNhanVien varchar(32), @MaNhaCungCap varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 INSERT dbo.PHIEU_NHAP (MaPhieuNhap,MaKho,MaNhanVien,MaNhaCungCap) VALUES (@MaPhieuNhap,@MaKho,@MaNhanVien,@MaNhaCungCap);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThemChiTietPhieuNhap @MaPhieuNhap varchar(32), @MaNhanVien varchar(32), @MaHangHoa varchar(32), @SoLuongNhap int, @GiaNhap decimal(18,0)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @MaKho varchar(32); SELECT @MaKho=MaKho FROM dbo.PHIEU_NHAP WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuNhap=@MaPhieuNhap AND TrangThai='NHAP'; IF @MaKho IS NULL THROW 51002, 'Draft not found.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 IF NOT EXISTS (SELECT 1 FROM dbo.HANG_HOA WHERE MaHangHoa=@MaHangHoa AND TrangThai=1) THROW 51003, 'Inactive or missing product.', 1;
 INSERT dbo.CHI_TIET_PHIEU_NHAP (MaPhieuNhap,MaHangHoa,SoLuongNhap,GiaNhap) VALUES (@MaPhieuNhap,@MaHangHoa,@SoLuongNhap,@GiaNhap);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XacNhanPhieuNhap @MaPhieuNhap varchar(32), @MaNhanVien varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @MaKho varchar(32); SELECT @MaKho=MaKho FROM dbo.PHIEU_NHAP WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuNhap=@MaPhieuNhap AND TrangThai='NHAP'; IF @MaKho IS NULL THROW 51002, 'Draft not found.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@MaNhanVien AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.MaKho=@MaKho AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001, 'Warehouse access denied.', 1;
 IF NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_PHIEU_NHAP WHERE MaPhieuNhap=@MaPhieuNhap) THROW 51004, 'Empty document.', 1;
 IF EXISTS (SELECT 1 FROM dbo.CHI_TIET_PHIEU_NHAP d JOIN dbo.HANG_HOA h ON h.MaHangHoa=d.MaHangHoa WHERE d.MaPhieuNhap=@MaPhieuNhap AND h.TrangThai=0) THROW 51003, 'Inactive product.', 1;
 DECLARE @items TABLE (MaHangHoa varchar(32) PRIMARY KEY, Qty bigint NOT NULL);
 INSERT @items SELECT MaHangHoa,SUM(CONVERT(bigint,SoLuongNhap)) FROM dbo.CHI_TIET_PHIEU_NHAP WHERE MaPhieuNhap=@MaPhieuNhap GROUP BY MaHangHoa;
 INSERT dbo.TON_KHO (MaKho,MaHangHoa,SoLuongTon) SELECT @MaKho,i.MaHangHoa,0 FROM @items i WHERE NOT EXISTS (SELECT 1 FROM dbo.TON_KHO t WITH (UPDLOCK,HOLDLOCK) WHERE t.MaKho=@MaKho AND t.MaHangHoa=i.MaHangHoa);
UPDATE t SET SoLuongTon=CONVERT(int,CONVERT(bigint,t.SoLuongTon)+i.Qty) FROM dbo.TON_KHO t JOIN @items i ON i.MaHangHoa=t.MaHangHoa WHERE t.MaKho=@MaKho AND CONVERT(bigint,t.SoLuongTon)+i.Qty<=2147483647;
 IF @@ROWCOUNT<>(SELECT COUNT(*) FROM @items) THROW 51005, 'Insufficient stock or quantity overflow.', 1;
 INSERT dbo.BIEN_DONG_KHO (MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietNhap) SELECT @MaKho,MaHangHoa,'NHAP_KHO',SoLuongNhap,MaChiTietNhap FROM dbo.CHI_TIET_PHIEU_NHAP WHERE MaPhieuNhap=@MaPhieuNhap;
 UPDATE dbo.PHIEU_NHAP SET TrangThai='XAC_NHAN',ThoiGianXacNhan=SYSDATETIMEOFFSET() WHERE MaPhieuNhap=@MaPhieuNhap;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
