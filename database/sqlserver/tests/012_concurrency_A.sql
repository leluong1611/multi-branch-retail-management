SET NOCOUNT ON; SET XACT_ABORT ON;
IF DB_NAME()<>'MultiBranchRetailCore_Test' THROW 52000,'Test database only.',1;
DECLARE @nv varchar(32),@t decimal(18,0);
SELECT @nv=MaNhanVien FROM dbo.HOA_DON WHERE MaHoaDon='CONC_HD_A';
SELECT @t=SUM(SoLuongBan*DonGiaBan) FROM dbo.CHI_TIET_HOA_DON WHERE MaHoaDon='CONC_HD_A';
BEGIN TRY
BEGIN TRAN;
EXEC dbo.sp_ThanhToanHoaDon 'CONC_HD_A',@nv,'TIEN_MAT',@t;
RAISERROR('A: payment executed, holding transaction for 30 seconds. Start B now.',0,1) WITH NOWAIT;
WAITFOR DELAY '00:00:30';
COMMIT;
SELECT 'A_COMMITTED' AS Result,SYSDATETIMEOFFSET() AS Finished;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
