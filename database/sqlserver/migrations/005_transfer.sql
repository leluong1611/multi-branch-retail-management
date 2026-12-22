SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TaoPhieuChuyen @id varchar(32), @nv varchar(32), @nguon varchar(32), @dich varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@nguon) THROW 51001,'Warehouse access denied.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.KHO_HANG k JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE k.MaKho=@dich AND k.TrangThai=1 AND c.TrangThai=1) THROW 51001,'Invalid destination.',1;
INSERT dbo.PHIEU_CHUYEN_KHO(MaPhieuChuyen,MaKhoNguon,MaKhoDich,MaNVLap) VALUES(@id,@nguon,@dich,@nv);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ThemChiTietChuyen @id varchar(32), @nv varchar(32), @hh varchar(32), @qty int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
DECLARE @k varchar(32); SELECT @k=MaKhoNguon FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuChuyen=@id AND TrangThai IN ('NHAP'); IF @k IS NULL THROW 51002,'Invalid transfer state.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@k) THROW 51001,'Warehouse access denied.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.HANG_HOA WHERE MaHangHoa=@hh AND TrangThai=1) THROW 51003,'Inactive product.',1;
INSERT dbo.CHI_TIET_CHUYEN_KHO(MaPhieuChuyen,MaHangHoa,SoLuongYeuCau) VALUES(@id,@hh,@qty);
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XuatChuyen @id varchar(32), @nv varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
DECLARE @k varchar(32); SELECT @k=MaKhoNguon FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuChuyen=@id AND TrangThai IN ('NHAP'); IF @k IS NULL THROW 51002,'Invalid transfer state.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@k) THROW 51001,'Warehouse access denied.',1;
DECLARE @n int; SELECT @n=COUNT(*) FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id;
IF @n=0 THROW 51004,'Empty transfer.',1;
IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_CHUYEN_KHO d JOIN dbo.HANG_HOA h ON h.MaHangHoa=d.MaHangHoa WHERE d.MaPhieuChuyen=@id AND h.TrangThai=0) THROW 51003,'Inactive product.',1;
UPDATE t SET SoLuongTon=t.SoLuongTon-d.SoLuongYeuCau FROM dbo.TON_KHO t JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaHangHoa=t.MaHangHoa WHERE t.MaKho=@k AND d.MaPhieuChuyen=@id AND t.SoLuongTon>=d.SoLuongYeuCau;
IF @@ROWCOUNT<>@n THROW 51005,'Insufficient stock.',1;
UPDATE dbo.CHI_TIET_CHUYEN_KHO SET SoLuongThucGui=SoLuongYeuCau WHERE MaPhieuChuyen=@id;
INSERT dbo.BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietChuyen) SELECT @k,MaHangHoa,'XUAT_CHUYEN',-SoLuongThucGui,MaChiTietChuyen FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id;
UPDATE dbo.PHIEU_CHUYEN_KHO SET TrangThai='DANG_CHUYEN',MaNVXuat=@nv,ThoiGianXuat=SYSDATETIMEOFFSET() WHERE MaPhieuChuyen=@id;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_KiemDemChuyen @id varchar(32), @nv varchar(32), @items nvarchar(max)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
DECLARE @k varchar(32); SELECT @k=MaKhoDich FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuChuyen=@id AND TrangThai IN ('DANG_CHUYEN'); IF @k IS NULL THROW 51002,'Invalid transfer state.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@k) THROW 51001,'Warehouse access denied.',1;
DECLARE @r TABLE(id bigint PRIMARY KEY, qty int NOT NULL CHECK(qty>=0));
INSERT @r SELECT id,qty FROM OPENJSON(@items) WITH(id bigint '$.id',qty int '$.qty');
IF NOT EXISTS(SELECT 1 FROM @r) OR EXISTS(SELECT 1 FROM @r r LEFT JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaChiTietChuyen=r.id AND d.MaPhieuChuyen=@id WHERE d.MaChiTietChuyen IS NULL) OR EXISTS(SELECT 1 FROM dbo.CHI_TIET_CHUYEN_KHO d WHERE d.MaPhieuChuyen=@id AND NOT EXISTS(SELECT 1 FROM @r r WHERE r.id=d.MaChiTietChuyen)) THROW 51006,'Receipt must cover all lines.',1;
UPDATE d SET SoLuongThucNhan=CASE WHEN r.qty=d.SoLuongThucGui THEN r.qty ELSE NULL END FROM dbo.CHI_TIET_CHUYEN_KHO d JOIN @r r ON r.id=d.MaChiTietChuyen WHERE d.MaPhieuChuyen=@id;
INSERT dbo.CHENH_LECH_CHUYEN_KHO(MaChiTietChuyen,SoLuongKiemDem) SELECT d.MaChiTietChuyen,r.qty FROM dbo.CHI_TIET_CHUYEN_KHO d JOIN @r r ON r.id=d.MaChiTietChuyen WHERE d.MaPhieuChuyen=@id AND r.qty<>d.SoLuongThucGui;
UPDATE dbo.PHIEU_CHUYEN_KHO SET TrangThai='CHO_XU_LY' WHERE MaPhieuChuyen=@id;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XuLyChenhLechChuyen @id varchar(32), @nv varchar(32), @line bigint, @actual int, @reason nvarchar(500)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
DECLARE @k varchar(32); SELECT @k=MaKhoDich FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuChuyen=@id AND TrangThai IN ('CHO_XU_LY'); IF @k IS NULL THROW 51002,'Invalid transfer state.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT03' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@k) THROW 51001,'Warehouse access denied.',1;
DECLARE @sent int,@counted int; SELECT @sent=d.SoLuongThucGui,@counted=c.SoLuongKiemDem FROM dbo.CHI_TIET_CHUYEN_KHO d JOIN dbo.CHENH_LECH_CHUYEN_KHO c ON c.MaChiTietChuyen=d.MaChiTietChuyen WHERE d.MaPhieuChuyen=@id AND d.MaChiTietChuyen=@line AND c.TrangThaiXuLy='CHO_XU_LY';
IF @sent IS NULL OR @actual IS NULL OR @actual<0 OR @actual>@sent OR @reason IS NULL OR LEN(TRIM(@reason))=0 OR (@counted>@sent AND @actual<>@sent) THROW 51006,'Invalid reconciliation.',1;
UPDATE dbo.CHI_TIET_CHUYEN_KHO SET SoLuongThucNhan=@actual WHERE MaChiTietChuyen=@line;
UPDATE dbo.CHENH_LECH_CHUYEN_KHO SET SoLuongThatThoat=@sent-@actual,LyDoChenhLech=@reason,MaNVXuLy=@nv,ThoiGianXuLy=SYSDATETIMEOFFSET(),TrangThaiXuLy='DA_XU_LY' WHERE MaChiTietChuyen=@line;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_NhanChuyen @id varchar(32), @nv varchar(32)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
DECLARE @k varchar(32); SELECT @k=MaKhoDich FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuChuyen=@id AND TrangThai IN ('CHO_XU_LY'); IF @k IS NULL THROW 51002,'Invalid transfer state.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.TAI_KHOAN a JOIN dbo.KHO_HANG k ON a.MaChiNhanh=k.MaChiNhanh JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1 AND k.TrangThai=1 AND c.TrangThai=1 AND k.MaKho=@k) THROW 51001,'Warehouse access denied.',1;
IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_CHUYEN_KHO d LEFT JOIN dbo.CHENH_LECH_CHUYEN_KHO c ON c.MaChiTietChuyen=d.MaChiTietChuyen WHERE d.MaPhieuChuyen=@id AND (d.SoLuongThucNhan IS NULL OR c.TrangThaiXuLy='CHO_XU_LY')) THROW 51006,'Unresolved discrepancy.',1;
INSERT dbo.TON_KHO(MaKho,MaHangHoa,SoLuongTon) SELECT @k,d.MaHangHoa,0 FROM dbo.CHI_TIET_CHUYEN_KHO d WHERE d.MaPhieuChuyen=@id AND d.SoLuongThucNhan>0 AND NOT EXISTS(SELECT 1 FROM dbo.TON_KHO t WITH(UPDLOCK,HOLDLOCK) WHERE t.MaKho=@k AND t.MaHangHoa=d.MaHangHoa);
DECLARE @n int; SELECT @n=COUNT(*) FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id AND SoLuongThucNhan>0;
UPDATE t SET SoLuongTon=CONVERT(int,CONVERT(bigint,t.SoLuongTon)+d.SoLuongThucNhan) FROM dbo.TON_KHO t JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaHangHoa=t.MaHangHoa WHERE t.MaKho=@k AND d.MaPhieuChuyen=@id AND d.SoLuongThucNhan>0 AND CONVERT(bigint,t.SoLuongTon)+d.SoLuongThucNhan<=2147483647;
IF @@ROWCOUNT<>@n THROW 51005,'Stock overflow.',1;
INSERT dbo.BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietChuyen) SELECT @k,MaHangHoa,'NHAP_CHUYEN',SoLuongThucNhan,MaChiTietChuyen FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id AND SoLuongThucNhan>0;
UPDATE dbo.PHIEU_CHUYEN_KHO SET TrangThai='HOAN_TAT',MaNVNhan=@nv,ThoiGianNhan=SYSDATETIMEOFFSET() WHERE MaPhieuChuyen=@id;
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO
