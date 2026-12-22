SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebDoiMatKhau
    @employee varchar(32), @stamp varchar(64), @hash nvarchar(255)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @stamp IS NULL OR LEN(@stamp)<>64 OR @hash IS NULL OR LEN(@hash)<>60 OR LEFT(@hash,4) NOT IN ('$2a$','$2b$','$2y$')
        THROW 51403,'Invalid credential update.',1;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.TAI_KHOAN SET MatKhauHash=@hash
        WHERE MaNhanVien=@employee AND TrangThai=1
          AND CONVERT(varchar(64),HASHBYTES('SHA2_256',MatKhauHash),2)=@stamp;
        IF @@ROWCOUNT<>1 THROW 51404,'Credential changed or account unavailable.',1;
        INSERT dbo.NHAT_KY_HE_THONG(MaNhanVien,NguonThaoTac,LoaiHanhDong,LoaiDoiTuong,MaDoiTuong)
        VALUES(@employee,N'WEBSITE',N'DOI_MAT_KHAU',N'TAI_KHOAN',@employee);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebChiNhanhTaiKhoan(@employee varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT c.MaChiNhanh AS Id,c.TenChiNhanh AS Name,c.TrangThai AS Active
    FROM dbo.CHI_NHANH c
    WHERE EXISTS (SELECT 1 FROM dbo.TAI_KHOAN
        WHERE MaNhanVien=@employee AND MaVaiTro='VT01' AND TrangThai=1)
);
GO
GRANT EXECUTE ON dbo.sp_WebDoiMatKhau TO db_app;
GRANT SELECT ON dbo.fn_WebChiNhanhTaiKhoan TO db_app;
GO
