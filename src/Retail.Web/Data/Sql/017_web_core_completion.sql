SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_WebSuaDongChuyen
    @nv varchar(32), @id varchar(32), @product varchar(32), @quantity int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @warehouse varchar(32);
        SELECT @warehouse=MaKhoNguon
        FROM dbo.PHIEU_CHUYEN_KHO WITH (UPDLOCK,HOLDLOCK)
        WHERE MaPhieuChuyen=@id AND TrangThai='NHAP';
        IF @warehouse IS NULL THROW 51002,'Transfer draft not found.',1;
        IF NOT EXISTS (
            SELECT 1 FROM dbo.TAI_KHOAN a
            JOIN dbo.KHO_HANG k ON k.MaChiNhanh=a.MaChiNhanh
            JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh
            WHERE a.MaNhanVien=@nv AND a.MaVaiTro='VT04' AND a.TrangThai=1
              AND k.MaKho=@warehouse AND k.TrangThai=1 AND c.TrangThai=1
        ) THROW 51001,'Warehouse access denied.',1;
        IF @quantity IS NULL OR @quantity<1 THROW 51006,'Invalid transfer quantity.',1;
        UPDATE dbo.CHI_TIET_CHUYEN_KHO SET SoLuongYeuCau=@quantity
        WHERE MaPhieuChuyen=@id AND MaHangHoa=@product;
        IF @@ROWCOUNT<>1 THROW 51006,'Transfer line not found.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebBaoCaoDiem(@nv varchar(32), @start datetimeoffset, @end datetimeoffset)
RETURNS TABLE AS RETURN
(
    SELECT h.MaChiNhanh, COUNT_BIG(DISTINCT h.MaKhachHang) AS ThanhVien,
           COUNT_BIG(*) AS HoaDonThanhVien,
           COALESCE(SUM(CONVERT(bigint,l.SoDiemThayDoi)),0) AS DiemDaTich
    FROM dbo.HOA_DON h
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.TrangThai=1
    LEFT JOIN dbo.LICH_SU_DIEM l ON l.MaHoaDon=h.MaHoaDon
    WHERE (a.MaVaiTro='VT02' OR (a.MaVaiTro='VT03' AND a.MaChiNhanh=h.MaChiNhanh))
      AND h.TrangThai='HOAN_TAT' AND h.MaKhachHang IS NOT NULL
      AND h.ThoiGianHoanTat>=@start AND h.ThoiGianHoanTat<@end
    GROUP BY h.MaChiNhanh
);
GO
CREATE OR ALTER FUNCTION dbo.fn_WebHangDangChuyen(@nv varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT p.MaKhoNguon,p.MaKhoDich,d.MaHangHoa,h.TenHangHoa,
           SUM(CONVERT(bigint,d.SoLuongThucGui)) AS SoLuong,COUNT_BIG(*) AS SoPhieu
    FROM dbo.fn_WebChuyenKho(@nv) p
    JOIN dbo.TAI_KHOAN a ON a.MaNhanVien=@nv AND a.MaVaiTro IN ('VT02','VT03')
    JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaPhieuChuyen=p.MaPhieuChuyen
    JOIN dbo.HANG_HOA h ON h.MaHangHoa=d.MaHangHoa
    WHERE p.TrangThai IN ('DANG_CHUYEN','CHO_XU_LY') AND d.SoLuongThucGui>0
    GROUP BY p.MaKhoNguon,p.MaKhoDich,d.MaHangHoa,h.TenHangHoa
);
GO
GRANT EXECUTE ON dbo.sp_WebSuaDongChuyen TO db_app;
GRANT SELECT ON dbo.fn_WebBaoCaoDiem TO db_app;
GRANT SELECT ON dbo.fn_WebHangDangChuyen TO db_app;
GO
