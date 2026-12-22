SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebPhien(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT MaVaiTro, MaChiNhanh, TenDangNhap,
           CONVERT(varchar(64),HASHBYTES('SHA2_256',MatKhauHash),2) AS CredentialStamp
    FROM dbo.TAI_KHOAN WHERE MaNhanVien=@nv AND TrangThai=1
);
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebThemDongChuyen
    @nv varchar(32), @id varchar(32), @product varchar(32), @quantity int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @warehouse varchar(32);
        SELECT @warehouse=MaKhoNguon FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK)
        WHERE MaPhieuChuyen=@id AND TrangThai='NHAP';
        IF @warehouse IS NULL THROW 51002,'Transfer draft not found.',1;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.TAI_KHOAN a
            JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh
            JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh
            WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1
              AND k.MaKho=@warehouse AND k.TrangThai=1 AND c.TrangThai=1
        ) THROW 51001,'Warehouse access denied.',1;
        IF (SELECT COUNT(*) FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id)>=50
            THROW 51007,'Transfer document is limited to 50 lines.',1;
        EXEC dbo.sp_ThemChiTietChuyen @id,@nv,@product,@quantity;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.sp_WebThemDongChuyen TO db_app;
GO
