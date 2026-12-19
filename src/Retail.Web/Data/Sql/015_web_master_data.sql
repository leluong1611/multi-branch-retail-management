SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebDanhSach(@nv varchar(32), @section varchar(12))
RETURNS TABLE AS RETURN
(
    WITH Actor AS (SELECT MaVaiTro,MaChiNhanh FROM dbo.TAI_KHOAN WHERE MaNhanVien=@nv AND TrangThai=1)
    SELECT t.MaNhanVien AS Id,t.HoTen AS Name,t.TenDangNhap AS FirstField,
           CONVERT(nvarchar(255),t.MaVaiTro) AS SecondField,CONVERT(nvarchar(150),t.MaChiNhanh) AS ThirdField,
           CONVERT(decimal(18,0),NULL) AS Amount,CONVERT(bit,t.TrangThai) AS Active
    FROM dbo.TAI_KHOAN t CROSS JOIN Actor a WHERE @section='accounts' AND a.MaVaiTro='VT01'
    UNION ALL
    SELECT c.MaChiNhanh,c.TenChiNhanh,c.DiaChi,c.SoDienThoai,k.MaKho,NULL,c.TrangThai
    FROM dbo.CHI_NHANH c LEFT JOIN dbo.KHO_HANG k ON k.MaChiNhanh=c.MaChiNhanh CROSS JOIN Actor a
    WHERE @section='branches' AND (a.MaVaiTro='VT02' OR (a.MaVaiTro='VT03' AND a.MaChiNhanh=c.MaChiNhanh))
    UNION ALL
    SELECT d.MaDanhMuc,d.TenDanhMuc,d.MaDanhMucCha,d.MoTa,NULL,NULL,NULL
    FROM dbo.DANH_MUC d CROSS JOIN Actor a WHERE @section='categories' AND a.MaVaiTro IN ('VT02','VT03','VT04','VT05')
    UNION ALL
    SELECT h.MaHangHoa,h.TenHangHoa,h.MaDanhMuc,h.DonViTinh,h.MaVach,h.GiaBan,h.TrangThai
    FROM dbo.HANG_HOA h CROSS JOIN Actor a
    WHERE @section='products' AND (a.MaVaiTro='VT02' OR (a.MaVaiTro IN ('VT03','VT04','VT05') AND h.TrangThai=1))
    UNION ALL
    SELECT n.MaNhaCungCap,n.TenNhaCungCap,n.DiaChi,n.SoDienThoai,n.NguoiLienHe,NULL,NULL
    FROM dbo.NHA_CUNG_CAP n CROSS JOIN Actor a WHERE @section='suppliers' AND a.MaVaiTro IN ('VT02','VT03','VT04')
    UNION ALL
    SELECT k.MaKhachHang,k.HoTen,k.SoDienThoai,NULL,NULL,k.SoDiemHienCo,NULL
    FROM dbo.KHACH_HANG k CROSS JOIN Actor a WHERE @section='customers' AND a.MaVaiTro IN ('VT02','VT03','VT05')
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebDiem(@nv varchar(32), @customer varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT l.SoDiemThayDoi, CASE WHEN h.MaHoaDon IS NOT NULL THEN l.MaHoaDon END AS MaHoaDon,
           COALESCE(i.ThoiGianHoanTat,i.ThoiGianLap) AS ThoiGian
    FROM dbo.fn_WebDanhSach(@nv,'customers') k
    JOIN dbo.LICH_SU_DIEM l ON l.MaKhachHang=k.Id
    JOIN dbo.HOA_DON i ON i.MaHoaDon=l.MaHoaDon
    LEFT JOIN dbo.fn_WebHoaDon(@nv) h ON h.MaHoaDon=l.MaHoaDon
    WHERE k.Id=@customer
);
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebLuuDanhSach
    @nv varchar(32), @section varchar(12), @create bit, @id varchar(32),
    @name nvarchar(500), @first nvarchar(500)=NULL, @second nvarchar(500)=NULL,
    @third nvarchar(500)=NULL, @amount decimal(18,0)=NULL,
    @active bit=1, @hash nvarchar(255)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @role varchar(32), @lock int;
        SELECT @role=MaVaiTro FROM dbo.TAI_KHOAN WITH (UPDLOCK,HOLDLOCK) WHERE MaNhanVien=@nv AND TrangThai=1;
        IF @role IS NULL OR NOT (
             (@section='accounts' AND @role='VT01') OR
             (@section IN ('branches','categories','products') AND @role='VT02') OR
             (@section='suppliers' AND @role IN ('VT02','VT03')) OR
             (@section='customers' AND @role='VT05'))
            THROW 51401,'Master data access denied.',1;
        IF NULLIF(TRIM(@id),'') IS NULL OR NULLIF(TRIM(@name),'') IS NULL
            THROW 51402,'Required fields are missing.',1;
        IF @create=0 AND NOT EXISTS(SELECT 1 FROM dbo.fn_WebDanhSach(@nv,@section) WHERE Id=@id)
            THROW 51402,'Record does not exist.',1;

        IF @section='accounts'
        BEGIN
            IF @second IS NULL OR @second NOT IN ('VT01','VT02','VT03','VT04','VT05')
                OR (@second IN ('VT03','VT04','VT05') AND @third IS NULL)
                OR (@second IN ('VT01','VT02') AND @third IS NOT NULL)
                OR LEN(@third)>32 OR LEN(@first)>100
                OR NULLIF(TRIM(@first),'') IS NULL OR (@create=1 AND @hash IS NULL)
                OR (@id=@nv AND (@active=0 OR @second<>'VT01'))
                THROW 51402,'Invalid account settings.',1;
            DECLARE @before nvarchar(max)=
                (SELECT MaVaiTro, MaChiNhanh, TrangThai FROM dbo.TAI_KHOAN WHERE MaNhanVien=@id FOR JSON PATH,WITHOUT_ARRAY_WRAPPER);
            IF @create=1
                INSERT dbo.TAI_KHOAN(MaNhanVien,HoTen,TenDangNhap,MaVaiTro,MaChiNhanh,TrangThai,MatKhauHash)
                VALUES(@id,@name,@first,@second,@third,@active,@hash);
            ELSE
                UPDATE dbo.TAI_KHOAN SET HoTen=@name,TenDangNhap=@first,MaVaiTro=@second,MaChiNhanh=@third,
                    TrangThai=@active,MatKhauHash=COALESCE(@hash,MatKhauHash) WHERE MaNhanVien=@id;
            INSERT dbo.NHAT_KY_HE_THONG(MaNhanVien,NguonThaoTac,LoaiHanhDong,LoaiDoiTuong,MaDoiTuong,DuLieuTruoc,DuLieuSau)
            SELECT @nv,N'WEBSITE',IIF(@create=1,N'THEM',N'CAP_NHAT'),N'TAI_KHOAN',@id,NULLIF(@before,''),
                   (SELECT MaVaiTro, MaChiNhanh, TrangThai FROM dbo.TAI_KHOAN WHERE MaNhanVien=@id FOR JSON PATH,WITHOUT_ARRAY_WRAPPER);
        END
        ELSE IF @section='branches'
        BEGIN
            IF NULLIF(TRIM(@first),'') IS NULL OR NULLIF(TRIM(@second),'') IS NULL
                OR (@create=1 AND NULLIF(TRIM(@third),'') IS NULL)
                OR LEN(@third)>32
                THROW 51402,'Address, phone and warehouse code are required.',1;
            IF @create=1
            BEGIN
                INSERT dbo.CHI_NHANH(MaChiNhanh,TenChiNhanh,DiaChi,SoDienThoai,TrangThai)
                VALUES(@id,@name,@first,@second,@active);
                INSERT dbo.KHO_HANG(MaKho,MaChiNhanh,TenKho,TrangThai)
                VALUES(@third,@id,@name,1);
            END
            ELSE
                UPDATE dbo.CHI_NHANH SET TenChiNhanh=@name,DiaChi=@first,SoDienThoai=@second,TrangThai=@active WHERE MaChiNhanh=@id;
        END
        ELSE IF @section='categories'
        BEGIN
            IF LEN(@first)>32 THROW 51402,'Invalid parent category code.',1;
            EXEC @lock=sys.sp_getapplock @Resource='Core.CategoryHierarchy',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
            IF @lock<0 THROW 51402,'Category tree is busy.',1;
            DECLARE @parent varchar(32)=@first, @depth int=0;
            WHILE @parent IS NOT NULL
            BEGIN
                IF @parent=@id OR @depth>=100 THROW 51402,'Category hierarchy is invalid.',1;
                SELECT @parent=MaDanhMucCha FROM dbo.DANH_MUC WHERE MaDanhMuc=@parent;
                IF @@ROWCOUNT=0 THROW 51402,'Parent category does not exist.',1;
                SET @depth+=1;
            END
            IF @create=1
                INSERT dbo.DANH_MUC(MaDanhMuc,TenDanhMuc,MaDanhMucCha,MoTa) VALUES(@id,@name,@first,@second);
            ELSE
                UPDATE dbo.DANH_MUC SET TenDanhMuc=@name,MaDanhMucCha=@first,MoTa=@second WHERE MaDanhMuc=@id;
        END
        ELSE IF @section='products'
        BEGIN
            IF @first IS NULL OR NULLIF(TRIM(@second),'') IS NULL OR @amount IS NULL OR @amount<0
                OR LEN(@first)>32 OR LEN(@second)>50 OR LEN(@third)>64
                THROW 51402,'Product category, unit and price are required.',1;
            IF @create=1
                INSERT dbo.HANG_HOA(MaHangHoa,TenHangHoa,MaDanhMuc,DonViTinh,GiaBan,TrangThai,MaVach,LoaiQuanLyHSD)
                VALUES(@id,@name,@first,@second,@amount,@active,@third,'KHONG_HSD');
            ELSE
                UPDATE dbo.HANG_HOA SET TenHangHoa=@name,MaDanhMuc=@first,DonViTinh=@second,
                    GiaBan=@amount,TrangThai=@active,MaVach=@third WHERE MaHangHoa=@id;
        END
        ELSE IF @section='suppliers'
        BEGIN
            IF NULLIF(TRIM(@first),'') IS NULL OR NULLIF(TRIM(@second),'') IS NULL
                THROW 51402,'Supplier address and phone are required.',1;
            IF @create=1
                INSERT dbo.NHA_CUNG_CAP(MaNhaCungCap,TenNhaCungCap,DiaChi,SoDienThoai,NguoiLienHe)
                VALUES(@id,@name,@first,@second,@third);
            ELSE
                UPDATE dbo.NHA_CUNG_CAP SET TenNhaCungCap=@name,DiaChi=@first,SoDienThoai=@second,NguoiLienHe=@third WHERE MaNhaCungCap=@id;
        END
        ELSE IF @section='customers'
        BEGIN
            IF NULLIF(TRIM(@first),'') IS NULL THROW 51402,'Customer phone is required.',1;
            IF @create=1
                INSERT dbo.KHACH_HANG(MaKhachHang,HoTen,SoDienThoai) VALUES(@id,@name,@first);
            ELSE
                UPDATE dbo.KHACH_HANG SET HoTen=@name,SoDienThoai=@first WHERE MaKhachHang=@id;
        END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebPhien(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT MaVaiTro, MaChiNhanh, TenDangNhap FROM dbo.TAI_KHOAN WHERE MaNhanVien=@nv AND TrangThai=1
);
GO
GRANT SELECT ON dbo.fn_WebDanhSach TO db_app;
GRANT SELECT ON dbo.fn_WebDiem TO db_app;
GRANT SELECT ON dbo.fn_WebPhien TO db_app;
GRANT EXECUTE ON dbo.sp_WebLuuDanhSach TO db_app;
GO
