SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF DATABASE_PRINCIPAL_ID(N'db_app') IS NULL
        THROW 50013, 'Apply migration 010_security before authentication.', 1;

    EXEC sys.sp_executesql N'
        CREATE OR ALTER PROCEDURE dbo.sp_TimTaiKhoanDangNhap
            @TenDangNhap nvarchar(100)
        AS
        BEGIN
            SET NOCOUNT ON;

            SELECT MaNhanVien, HoTen, TenDangNhap, MatKhauHash, MaVaiTro,
                   MaChiNhanh, TrangThai
            FROM dbo.TAI_KHOAN
            WHERE TenDangNhap = @TenDangNhap;
        END;
    ';

    GRANT EXECUTE ON OBJECT::dbo.sp_TimTaiKhoanDangNhap TO db_app;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
