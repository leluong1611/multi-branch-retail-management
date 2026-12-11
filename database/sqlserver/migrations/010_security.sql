-- SQL Server: database roles only; no server login or password created.
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
BEGIN TRY
BEGIN TRANSACTION;
IF DATABASE_PRINCIPAL_ID('db_admin') IS NULL CREATE ROLE db_admin AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID('db_app') IS NULL CREATE ROLE db_app AUTHORIZATION dbo;
IF DATABASE_PRINCIPAL_ID('db_readonly') IS NULL CREATE ROLE db_readonly AUTHORIZATION dbo;
DECLARE @grant nvarchar(max)=N'GRANT CONTROL ON DATABASE::'+QUOTENAME(DB_NAME())+N' TO db_admin'; EXEC sys.sp_executesql @grant;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoPhieuNhap TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ThemChiTietPhieuNhap TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_XacNhanPhieuNhap TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoPhieuXuat TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ThemChiTietPhieuXuat TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_XacNhanPhieuXuat TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoPhieuChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ThemChiTietChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_XuatChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_KiemDemChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_XuLyChenhLechChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_NhanChuyen TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_TaoHoaDon TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ThemChiTietHoaDon TO db_app;
GRANT EXECUTE ON OBJECT::dbo.sp_ThanhToanHoaDon TO db_app;
GRANT SELECT ON OBJECT::dbo.vw_TonKho TO db_app;
GRANT SELECT ON OBJECT::dbo.vw_DoanhThuNgay TO db_app;
GRANT SELECT ON OBJECT::dbo.vw_DanhMucCongKhai TO db_app;
GRANT SELECT ON OBJECT::dbo.vw_DanhMucCongKhai TO db_readonly;
GRANT EXECUTE ON OBJECT::dbo.fn_TongTienHoaDon TO db_app;
GRANT SELECT ON OBJECT::dbo.fn_GiaTaiThoiDiem TO db_app;
COMMIT;
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK;
THROW;
END CATCH;
