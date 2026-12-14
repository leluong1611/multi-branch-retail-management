SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE 'RetailCore[_]WebSmoke[_]%' THROW 53000,'Isolated database required.',1;

DECLARE @admin varchar(32),@manager varchar(32),@branchManager varchar(32),@sender varchar(32),
        @receiver varchar(32),@destManager varchar(32),@seller varchar(32),@otherSeller varchar(32),
        @source varchar(32),@destination varchar(32),@branch varchar(32),@destBranch varchar(32),
        @product varchar(32),@supplier varchar(32),@customer varchar(32),@username nvarchar(100),
        @stock int,@price decimal(18,0),@points int,@amount decimal(18,0);

SELECT TOP(1) @admin=MaNhanVien,@username=TenDangNhap FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT01' AND TrangThai=1 ORDER BY MaNhanVien;
SELECT TOP(1) @manager=MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT02' AND TrangThai=1 ORDER BY MaNhanVien;
SELECT TOP(1) @source=k.MaKho,@branch=k.MaChiNhanh,@sender=a.MaNhanVien
FROM dbo.KHO_HANG k JOIN dbo.TAI_KHOAN a ON a.MaChiNhanh=k.MaChiNhanh AND a.MaVaiTro='VT04' AND a.TrangThai=1
WHERE k.TrangThai=1 ORDER BY k.MaKho,a.MaNhanVien;
SELECT TOP(1) @destination=k.MaKho,@destBranch=k.MaChiNhanh,@receiver=a.MaNhanVien
FROM dbo.KHO_HANG k JOIN dbo.TAI_KHOAN a ON a.MaChiNhanh=k.MaChiNhanh AND a.MaVaiTro='VT04' AND a.TrangThai=1
WHERE k.TrangThai=1 AND k.MaChiNhanh<>@branch ORDER BY k.MaKho,a.MaNhanVien;
SELECT TOP(1) @branchManager=MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT03' AND MaChiNhanh=@branch ORDER BY MaNhanVien;
SELECT TOP(1) @destManager=MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT03' AND MaChiNhanh=@destBranch ORDER BY MaNhanVien;
SELECT TOP(1) @seller=MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT05' AND MaChiNhanh=@branch ORDER BY MaNhanVien;
SELECT TOP(1) @otherSeller=MaNhanVien FROM dbo.TAI_KHOAN WHERE MaVaiTro='VT05' AND MaChiNhanh=@destBranch ORDER BY MaNhanVien;
SELECT TOP(1) @product=h.MaHangHoa,@stock=t.SoLuongTon,@price=h.GiaBan
FROM dbo.TON_KHO t JOIN dbo.HANG_HOA h ON h.MaHangHoa=t.MaHangHoa
WHERE t.MaKho=@source AND h.TrangThai=1 AND h.GiaBan>=10000 ORDER BY h.MaHangHoa;
SELECT TOP(1) @supplier=MaNhaCungCap FROM dbo.NHA_CUNG_CAP ORDER BY MaNhaCungCap;
SELECT TOP(1) @customer=MaKhachHang,@points=SoDiemHienCo FROM dbo.KHACH_HANG ORDER BY MaKhachHang;
IF @seller IS NULL OR @receiver IS NULL OR @product IS NULL OR @customer IS NULL
    THROW 53001,'Incomplete fixtures.',1;

DECLARE @id varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-',''),
        @receipt varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-',''),
        @warehouse varchar(32)=REPLACE(CONVERT(varchar(36),NEWID()),'-',''),
        @before datetime2, @start datetimeoffset=DATEADD(day,-1,SYSDATETIMEOFFSET()),
        @end datetimeoffset=DATEADD(day,1,SYSDATETIMEOFFSET()), @line bigint, @items nvarchar(max),
        @category varchar(32)=(SELECT TOP(1) MaDanhMuc FROM dbo.DANH_MUC ORDER BY MaDanhMuc);
BEGIN TRY
    BEGIN TRANSACTION;
    IF @test='active-login'
    BEGIN
        DECLARE @login TABLE(MaNhanVien varchar(32),HoTen nvarchar(150),TenDangNhap nvarchar(100),
            MatKhauHash nvarchar(255),MaVaiTro varchar(32),MaChiNhanh varchar(32),TrangThai bit);
        INSERT @login EXEC dbo.sp_TimTaiKhoanDangNhap @username;
        IF NOT EXISTS(SELECT 1 FROM @login WHERE MaNhanVien=@admin AND TrangThai=1 AND LEN(MatKhauHash)>0)
            THROW 53002,'Login procedure did not return an active account.',1;
    END
    ELSE IF @test='locked-login'
    BEGIN
        UPDATE dbo.TAI_KHOAN SET TrangThai=0 WHERE MaNhanVien=@seller;
        IF EXISTS(SELECT 1 FROM dbo.fn_WebPhien(@seller)) THROW 53003,'Locked account retained access.',1;
    END
    ELSE IF @test='password-stamp'
    BEGIN
        DECLARE @oldStamp varchar(64)=(SELECT CredentialStamp FROM dbo.fn_WebPhien(@seller));
        UPDATE dbo.TAI_KHOAN SET MatKhauHash=@id WHERE MaNhanVien=@seller;
        IF @oldStamp IS NULL OR NOT EXISTS(SELECT 1 FROM dbo.fn_WebPhien(@seller)
            WHERE CredentialStamp<>@oldStamp AND LEN(CredentialStamp)=64)
            THROW 53033,'Updating a credential did not change the session stamp.',1;
    END
    ELSE IF @test='transfer-line-limit'
    BEGIN
        EXEC dbo.sp_TaoPhieuChuyen @id,@sender,@source,@destination;
        INSERT dbo.CHI_TIET_CHUYEN_KHO(MaPhieuChuyen,MaHangHoa,SoLuongYeuCau)
        SELECT TOP (50) @id,MaHangHoa,1 FROM dbo.HANG_HOA WHERE MaHangHoa<>@product AND TrangThai=1 ORDER BY MaHangHoa;
        EXEC dbo.sp_WebThemDongChuyen @sender,@id,@product,1;
        THROW 53034,'Transfer with more than 50 lines was allowed.',1;
    END
    ELSE IF @test='account-audit'
    BEGIN
        EXEC dbo.sp_WebLuuDanhSach @admin,'accounts',1,@id,N'Fixture',@id,'VT05',@branch,NULL,1,@id;
        IF NOT EXISTS(SELECT 1 FROM dbo.NHAT_KY_HE_THONG WHERE MaDoiTuong=@id AND MaNhanVien=@admin AND ISJSON(DuLieuSau)=1)
            THROW 53004,'Missing account audit.',1;
    END
    ELSE IF @test='branch-warehouse'
    BEGIN
        EXEC dbo.sp_WebLuuDanhSach @manager,'branches',1,@id,N'Fixture',N'Fixture','0900000001',@warehouse;
        IF (SELECT COUNT(*) FROM dbo.KHO_HANG WHERE MaChiNhanh=@id AND MaKho=@warehouse)<>1
            THROW 53005,'Branch warehouse was not created.',1;
    END
    ELSE IF @test='category-cycle'
    BEGIN
        EXEC dbo.sp_WebLuuDanhSach @manager,'categories',0,@category,N'Cycle',@category;
        THROW 53006,'Category cycle accepted.',1;
    END
    ELSE IF @test='temporal-price'
    BEGIN
        SET @before=SYSUTCDATETIME();
        ROLLBACK TRANSACTION;
        WAITFOR DELAY '00:00:00.025';
        BEGIN TRANSACTION;
        UPDATE dbo.HANG_HOA SET GiaBan=@price+1 WHERE MaHangHoa=@product;
        IF NOT EXISTS(SELECT 1 FROM dbo.fn_GiaTaiThoiDiem(@product,@before) WHERE GiaBan=@price)
            OR NOT EXISTS(SELECT 1 FROM dbo.HANG_HOA WHERE MaHangHoa=@product AND GiaBan=@price+1)
            THROW 53007,'Temporal function returned an unexpected price.',1;
    END
    ELSE IF @test='supplier-permission'
    BEGIN
        EXEC dbo.sp_WebLuuDanhSach @sender,'suppliers',1,@id,N'Fixture',N'Fixture','0900000002';
        THROW 53008,'Warehouse role modified supplier.',1;
    END
    ELSE IF @test='customer-permission'
    BEGIN
        EXEC dbo.sp_WebLuuDanhSach @branchManager,'customers',1,@id,N'Fixture','0900000003';
        THROW 53009,'Branch manager modified customer.',1;
    END
    ELSE IF @test='branch-scope'
    BEGIN
        IF EXISTS(SELECT 1 FROM dbo.fn_WebDanhSach(@branchManager,'branches') WHERE Id<>@branch)
            THROW 53010,'Branch manager saw another branch.',1;
    END
    ELSE IF @test IN ('ledger-permission','receive-stock','edit-draft-receipt','dispatch-rollback','draft-transfer','transfer-foreign-scope',
                      'transfer-short-receipt','payment-loyalty','runtime-payment','duplicate-payment','invoice-scope','revenue-rollup','stock-balance',
                      'edit-transfer-draft','transfer-in-transit-report','loyalty-rollup')
    BEGIN
        EXEC dbo.sp_TaoPhieuNhap @receipt,@source,@sender,@supplier;
        EXEC dbo.sp_ThemChiTietPhieuNhap @receipt,@sender,@product,3,1000;
        IF @test='edit-draft-receipt'
        BEGIN
            EXEC dbo.sp_WebSuaSoLuongNhapXuat @sender,'nhap',@receipt,@product,4,2000;
            IF NOT EXISTS(SELECT 1 FROM dbo.fn_WebDongPhieuKho(@sender,'nhap',@receipt) WHERE SoLuong=4 AND GiaNhap=2000)
                THROW 53028,'Draft line was not updated.',1;
        END
        EXEC dbo.sp_XacNhanPhieuNhap @receipt,@sender;
        IF @test='edit-draft-receipt' AND NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@source AND MaHangHoa=@product AND SoLuongTon=@stock+4)
            THROW 53029,'Edited draft quantity was not posted.',1;
        IF @test='ledger-permission' AND (EXISTS(SELECT 1 FROM dbo.fn_WebBienDong(@seller))
            OR NOT EXISTS(SELECT 1 FROM dbo.fn_WebBienDong(@sender) WHERE MaChungTu=@receipt)
            OR EXISTS(SELECT 1 FROM dbo.fn_WebBienDong(@receiver) WHERE MaChungTu=@receipt))
            THROW 53011,'Incorrect warehouse ledger scope.',1;
        IF @test='receive-stock' AND NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@source AND MaHangHoa=@product AND SoLuongTon=@stock+3)
            THROW 53012,'Incorrect stock after receipt.',1;
        IF @test='dispatch-rollback'
        BEGIN
            EXEC dbo.sp_TaoPhieuXuat @id,@source,@sender,N'Fixture';
            EXEC dbo.sp_ThemChiTietPhieuXuat @id,@sender,@product,2147483647;
            EXEC dbo.sp_XacNhanPhieuXuat @id,@sender;
            THROW 53013,'Oversized dispatch succeeded.',1;
        END
        IF @test IN ('draft-transfer','transfer-foreign-scope','transfer-short-receipt','edit-transfer-draft','transfer-in-transit-report')
        BEGIN
            EXEC dbo.sp_TaoPhieuChuyen @id,@sender,@source,@destination;
            EXEC dbo.sp_ThemChiTietChuyen @id,@sender,@product,3;
            IF @test='edit-transfer-draft'
            BEGIN
                EXEC dbo.sp_WebSuaDongChuyen @sender,@id,@product,2;
                IF NOT EXISTS(SELECT 1 FROM dbo.fn_WebChiTietChuyen(@sender,@id) WHERE SoLuongYeuCau=2)
                    THROW 53030,'Edited transfer draft quantity missing.',1;
            END
            IF @test='transfer-in-transit-report'
            BEGIN
                EXEC dbo.sp_XuatChuyen @id,@sender;
                IF NOT EXISTS(SELECT 1 FROM dbo.fn_WebHangDangChuyen(@destManager)
                    WHERE MaKhoNguon=@source AND MaKhoDich=@destination AND MaHangHoa=@product AND SoLuong>=3)
                    OR EXISTS(SELECT 1 FROM dbo.fn_WebHangDangChuyen(@seller))
                    THROW 53031,'Incorrect transit totals or scope.',1;
            END
            IF @test='draft-transfer' AND NOT EXISTS(SELECT 1 FROM dbo.fn_WebChuyenKho(@sender) WHERE MaPhieuChuyen=@id AND TrangThai='NHAP')
                THROW 53014,'Transfer draft missing.',1;
            IF @test='transfer-foreign-scope'
            BEGIN
                EXEC dbo.sp_XuatChuyen @id,@receiver;
                THROW 53015,'Receiver was allowed to dispatch.',1;
            END
            IF @test='transfer-short-receipt'
            BEGIN
                EXEC dbo.sp_XuatChuyen @id,@sender;
                SELECT @line=MaChiTietChuyen FROM dbo.CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id;
                SET @items=(SELECT @line AS id,2 AS qty FOR JSON PATH);
                EXEC dbo.sp_KiemDemChuyen @id,@receiver,@items;
                EXEC dbo.sp_XuLyChenhLechChuyen @id,@destManager,@line,2,N'Fixture';
                EXEC dbo.sp_NhanChuyen @id,@receiver;
                IF NOT EXISTS(SELECT 1 FROM dbo.fn_WebChiTietChuyen(@receiver,@id) WHERE SoLuongThucNhan=2 AND SoLuongThatThoat=1)
                    THROW 53016,'Transfer short receipt did not reconcile.',1;
            END
        END
        IF @test IN ('payment-loyalty','runtime-payment','duplicate-payment','invoice-scope','revenue-rollup','loyalty-rollup')
        BEGIN
            SET @amount=@price;
            EXEC dbo.sp_TaoHoaDon @id,@seller,@customer;
            EXEC dbo.sp_ThemChiTietHoaDon @id,@seller,@product,1;
            IF @test='runtime-payment'
            BEGIN
                CREATE USER core_test_runtime WITHOUT LOGIN;
                ALTER ROLE db_app ADD MEMBER core_test_runtime;
                EXECUTE AS USER='core_test_runtime';
                BEGIN TRY
                    IF HAS_PERMS_BY_NAME('dbo.HOA_DON','OBJECT','SELECT')<>0
                        THROW 53027,'Runtime has direct invoice SELECT.',1;
                    EXEC dbo.sp_ThanhToanHoaDon @id,@seller,'TIEN_MAT',@amount;
                    REVERT;
                END TRY
                BEGIN CATCH
                    REVERT;
                    THROW;
                END CATCH;
            END
            ELSE EXEC dbo.sp_ThanhToanHoaDon @id,@seller,'TIEN_MAT',@amount;
            IF @test='duplicate-payment'
            BEGIN
                EXEC dbo.sp_ThanhToanHoaDon @id,@seller,'TIEN_MAT',@amount;
                THROW 53023,'Duplicate payment succeeded.',1;
            END
            IF @test IN ('payment-loyalty','runtime-payment') AND NOT EXISTS(SELECT 1 FROM dbo.KHACH_HANG WHERE MaKhachHang=@customer AND SoDiemHienCo=@points+FLOOR(@amount/10000))
                THROW 53017,'Incorrect loyalty points.',1;
            IF @test='invoice-scope' AND (EXISTS(SELECT 1 FROM dbo.fn_WebHoaDon(@otherSeller) WHERE MaHoaDon=@id)
                OR NOT EXISTS(SELECT 1 FROM dbo.fn_WebChiTietHoaDon(@seller,@id) WHERE DonGiaBan=@price))
                THROW 53018,'Incorrect invoice scope or historical price.',1;
            IF @test='revenue-rollup' AND NOT EXISTS(SELECT 1 FROM dbo.fn_WebHangBanChay(@manager,@start,@end,@branch) WHERE MaHangHoa=@product AND SoLuong>=1)
                THROW 53019,'Completed sale missing from report.',1;
            IF @test='loyalty-rollup' AND (NOT EXISTS(SELECT 1 FROM dbo.fn_WebBaoCaoDiem(@branchManager,@start,@end)
                WHERE MaChiNhanh=@branch AND ThanhVien>=1 AND DiemDaTich>=FLOOR(@amount/10000))
                OR EXISTS(SELECT 1 FROM dbo.fn_WebBaoCaoDiem(@destManager,@start,@end) WHERE MaChiNhanh=@branch))
                THROW 53032,'Incorrect loyalty report totals or scope.',1;
        END
        IF @test='stock-balance' AND NOT EXISTS(SELECT 1 FROM dbo.fn_WebNhapXuatTon(@manager,@start,@end,@source)
            WHERE MaHangHoa=@product AND CuoiKy=DauKy+Nhap-Xuat AND Nhap>=3 AND CuoiKy=@stock+3)
            THROW 53020,'Stock report does not reconcile.',1;
    END
    ELSE THROW 53021,'Unknown test case.',1;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    DECLARE @error int=ERROR_NUMBER();
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    IF NOT ((@test='category-cycle' AND @error=51402)
        OR (@test IN ('supplier-permission','customer-permission') AND @error=51401)
        OR (@test='dispatch-rollback' AND @error=51005)
        OR (@test='duplicate-payment' AND @error=51202)
        OR (@test='transfer-foreign-scope' AND @error=51001)
        OR (@test='transfer-line-limit' AND @error=51007))
        THROW;
    IF @test='dispatch-rollback' AND (
        EXISTS(SELECT 1 FROM dbo.PHIEU_XUAT WHERE MaPhieuXuat=@id) OR
        NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@source AND MaHangHoa=@product AND SoLuongTon=@stock))
        THROW 53022,'Dispatch rollback left traces.',1;
    IF @test='duplicate-payment' AND (EXISTS(SELECT 1 FROM dbo.THANH_TOAN WHERE MaHoaDon=@id)
        OR EXISTS(SELECT 1 FROM dbo.LICH_SU_DIEM WHERE MaHoaDon=@id))
        THROW 53024,'Duplicate payment left traces.',1;
END CATCH;
