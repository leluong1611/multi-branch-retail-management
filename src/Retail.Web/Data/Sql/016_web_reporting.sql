SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebTonKho(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT s.*
    FROM dbo.vw_TonKho s
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    JOIN dbo.KHO_HANG k ON k.MaKho=s.MaKho
    JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh
    JOIN dbo.HANG_HOA h ON h.MaHangHoa=s.MaHangHoa
    WHERE a.MaVaiTro='VT02'
       OR (a.MaChiNhanh=s.MaChiNhanh AND
          (a.MaVaiTro IN ('VT03','VT04') OR
           (a.MaVaiTro='VT05' AND s.SoLuongTon>0 AND k.TrangThai=1 AND c.TrangThai=1 AND h.TrangThai=1)))
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebBienDong(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT b.MaBienDong,k.MaChiNhanh,b.MaKho,b.MaHangHoa,b.LoaiBienDong,b.SoLuongBienDong,b.ThoiGianBienDong,
           COALESCE(n.MaPhieuNhap,x.MaPhieuXuat,c.MaPhieuChuyen,i.MaHoaDon) AS MaChungTu
    FROM dbo.BIEN_DONG_KHO b
    JOIN dbo.KHO_HANG k ON k.MaKho=b.MaKho
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    LEFT JOIN dbo.CHI_TIET_PHIEU_NHAP n ON n.MaChiTietNhap=b.MaChiTietNhap
    LEFT JOIN dbo.CHI_TIET_PHIEU_XUAT x ON x.MaChiTietXuat=b.MaChiTietXuat
    LEFT JOIN dbo.CHI_TIET_CHUYEN_KHO c ON c.MaChiTietChuyen=b.MaChiTietChuyen
    LEFT JOIN dbo.CHI_TIET_HOA_DON i ON i.MaChiTietHoaDon=b.MaChiTietHoaDon
    WHERE a.MaVaiTro='VT02' OR (a.MaVaiTro IN ('VT03','VT04') AND a.MaChiNhanh=k.MaChiNhanh)
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebNhapXuatTon(@nv varchar(32), @start datetimeoffset, @end datetimeoffset, @warehouse varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT s.MaChiNhanh,s.MaKho,s.MaHangHoa,s.TenHangHoa,
           CONVERT(bigint,s.SoLuongTon)-COALESCE(m.SauDauKy,0) AS DauKy,
           COALESCE(m.Nhap,0) AS Nhap,COALESCE(m.Xuat,0) AS Xuat,
           CONVERT(bigint,s.SoLuongTon)-COALESCE(m.SauCuoiKy,0) AS CuoiKy
    FROM dbo.vw_TonKho s
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    OUTER APPLY (
        SELECT SUM(CONVERT(bigint,b.SoLuongBienDong)) AS SauDauKy,
               SUM(CASE WHEN b.ThoiGianBienDong>=@end THEN CONVERT(bigint,b.SoLuongBienDong) END) AS SauCuoiKy,
               SUM(CASE WHEN b.ThoiGianBienDong<@end AND b.SoLuongBienDong>0 THEN CONVERT(bigint,b.SoLuongBienDong) END) AS Nhap,
               SUM(CASE WHEN b.ThoiGianBienDong<@end AND b.SoLuongBienDong<0 THEN -CONVERT(bigint,b.SoLuongBienDong) END) AS Xuat
        FROM dbo.BIEN_DONG_KHO b
        WHERE b.MaKho=s.MaKho AND b.MaHangHoa=s.MaHangHoa AND b.ThoiGianBienDong>=@start
    ) m
    WHERE (a.MaVaiTro='VT02' OR (a.MaVaiTro='VT03' AND a.MaChiNhanh=s.MaChiNhanh))
      AND (@warehouse IS NULL OR s.MaKho=@warehouse)
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebHangBanChay(@nv varchar(32), @start datetimeoffset, @end datetimeoffset, @branch varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT d.MaHangHoa,g.TenHangHoa,SUM(CONVERT(bigint,d.SoLuongBan)) AS SoLuong,
           SUM(CONVERT(decimal(38,0),d.SoLuongBan)*d.DonGiaBan) AS DoanhThu
    FROM dbo.HOA_DON h
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHoaDon=h.MaHoaDon
    JOIN dbo.HANG_HOA g ON g.MaHangHoa=d.MaHangHoa
    WHERE (a.MaVaiTro='VT02' OR (a.MaVaiTro='VT03' AND a.MaChiNhanh=h.MaChiNhanh))
      AND (@branch IS NULL OR h.MaChiNhanh=@branch)
      AND h.TrangThai='HOAN_TAT' AND h.ThoiGianHoanTat>=@start AND h.ThoiGianHoanTat<@end
    GROUP BY d.MaHangHoa,g.TenHangHoa
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebPhieuKho(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    WITH Documents AS (
        SELECT 'nhap' AS Loai,MaPhieuNhap AS MaPhieu,MaKho,MaNhanVien,ThoiGianLap,TrangThai,CONVERT(nvarchar(255),MaNhaCungCap) AS GhiChu
        FROM dbo.PHIEU_NHAP
        UNION ALL
        SELECT 'xuat',MaPhieuXuat,MaKho,MaNhanVien,ThoiGianLap,TrangThai,LyDoXuat FROM dbo.PHIEU_XUAT
    )
    SELECT d.*,k.MaChiNhanh FROM Documents d
    JOIN dbo.KHO_HANG k ON k.MaKho=d.MaKho
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    WHERE a.MaVaiTro='VT02' OR (a.MaVaiTro IN ('VT03','VT04') AND a.MaChiNhanh=k.MaChiNhanh)
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebDongPhieuKho(@nv varchar(32), @kind varchar(4), @id varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT d.MaHangHoa,d.SoLuongNhap AS SoLuong,d.GiaNhap FROM dbo.fn_WebPhieuKho(@nv) p
    JOIN dbo.CHI_TIET_PHIEU_NHAP d ON d.MaPhieuNhap=p.MaPhieu
    WHERE @kind='nhap' AND p.Loai=@kind AND p.MaPhieu=@id
    UNION ALL
    SELECT d.MaHangHoa,d.SoLuongXuat,NULL FROM dbo.fn_WebPhieuKho(@nv) p
    JOIN dbo.CHI_TIET_PHIEU_XUAT d ON d.MaPhieuXuat=p.MaPhieu
    WHERE @kind='xuat' AND p.Loai=@kind AND p.MaPhieu=@id
);
GO
GRANT SELECT ON dbo.fn_WebBienDong TO db_app;
GRANT SELECT ON dbo.fn_WebTonKho TO db_app;
GRANT SELECT ON dbo.fn_WebNhapXuatTon TO db_app;
GRANT SELECT ON dbo.fn_WebHangBanChay TO db_app;
GRANT SELECT ON dbo.fn_WebPhieuKho TO db_app;
GRANT SELECT ON dbo.fn_WebDongPhieuKho TO db_app;
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebSuaSoLuongNhapXuat
    @nv varchar(32), @kind varchar(4), @id varchar(32), @product varchar(32),
    @quantity int, @cost decimal(18,0)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @quantity IS NULL OR @quantity<1 OR @kind NOT IN ('nhap','xuat')
            THROW 51006,'Invalid draft line.',1;
        DECLARE @warehouse varchar(32);
        IF @kind='nhap'
            SELECT @warehouse=MaKho FROM dbo.PHIEU_NHAP WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuNhap=@id AND TrangThai='NHAP';
        ELSE
            SELECT @warehouse=MaKho FROM dbo.PHIEU_XUAT WITH (UPDLOCK,HOLDLOCK) WHERE MaPhieuXuat=@id AND TrangThai='NHAP';
        IF @warehouse IS NULL THROW 51002,'Draft not found.',1;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.TAI_KHOAN a
            JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh
            JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh
            WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1
              AND c.TrangThai=1 AND k.TrangThai=1 AND k.MaKho=@warehouse
        ) THROW 51001,'Warehouse access denied.',1;
        IF @kind='nhap'
        BEGIN
            IF @cost IS NULL OR @cost<0 THROW 51006,'Invalid unit cost.',1;
            UPDATE dbo.CHI_TIET_PHIEU_NHAP SET SoLuongNhap=@quantity,GiaNhap=@cost
            WHERE MaPhieuNhap=@id AND MaHangHoa=@product;
            IF @@ROWCOUNT<>1 THROW 51006,'Draft line not found.',1;
        END
        ELSE
        BEGIN
            UPDATE dbo.CHI_TIET_PHIEU_XUAT SET SoLuongXuat=@quantity
            WHERE MaPhieuXuat=@id AND MaHangHoa=@product;
            IF @@ROWCOUNT<>1 THROW 51006,'Draft line not found.',1;
        END
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
GRANT EXECUTE ON dbo.sp_WebSuaSoLuongNhapXuat TO db_app;
GO
