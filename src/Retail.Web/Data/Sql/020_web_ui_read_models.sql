SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebUiOptions(@employee varchar(32), @kind varchar(20), @warehouse varchar(32))
RETURNS TABLE AS RETURN
(
    WITH Actor AS (
        SELECT MaVaiTro,MaChiNhanh FROM dbo.TAI_KHOAN WHERE MaNhanVien=@employee AND TrangThai=1
    )
    SELECT h.MaHangHoa AS Code,CONVERT(nvarchar(250),h.TenHangHoa) AS Name,
        CONVERT(nvarchar(250),h.MaVach) AS Detail,h.GiaBan AS Price,
        CASE WHEN @kind='pos' OR @warehouse IS NOT NULL THEN COALESCE(s.SoLuongTon,0) END AS Stock
    FROM dbo.HANG_HOA h CROSS JOIN Actor a
    LEFT JOIN dbo.KHO_HANG k ON k.MaKho=COALESCE(@warehouse,
        (SELECT MaKho FROM dbo.KHO_HANG WHERE MaChiNhanh=a.MaChiNhanh))
        AND k.MaChiNhanh=a.MaChiNhanh AND k.TrangThai=1
    LEFT JOIN dbo.CHI_NHANH cn ON cn.MaChiNhanh=k.MaChiNhanh AND cn.TrangThai=1
    LEFT JOIN dbo.TON_KHO s ON s.MaKho=k.MaKho AND s.MaHangHoa=h.MaHangHoa AND cn.MaChiNhanh IS NOT NULL
    WHERE h.TrangThai=1 AND ((@kind='products' AND a.MaVaiTro IN ('VT02','VT03','VT04','VT05')
        AND (@warehouse IS NULL OR a.MaVaiTro='VT04' AND k.MaKho IS NOT NULL)) OR
        (@kind='pos' AND a.MaVaiTro='VT05' AND @warehouse IS NULL))
    UNION ALL
    SELECT k.MaKho,k.TenKho,c.TenChiNhanh,NULL,NULL
    FROM dbo.KHO_HANG k JOIN dbo.CHI_NHANH c ON c.MaChiNhanh=k.MaChiNhanh CROSS JOIN Actor a
    WHERE k.TrangThai=1 AND c.TrangThai=1 AND a.MaVaiTro='VT04'
      AND (@kind='destinations' OR (@kind='warehouses' AND a.MaChiNhanh=k.MaChiNhanh))
    UNION ALL
    SELECT MaNhaCungCap,TenNhaCungCap,NULL,NULL,NULL FROM dbo.NHA_CUNG_CAP CROSS JOIN Actor a
    WHERE @kind='suppliers' AND a.MaVaiTro IN ('VT02','VT03','VT04')
    UNION ALL
    SELECT MaKhachHang,HoTen,SoDienThoai,NULL,NULL FROM dbo.KHACH_HANG CROSS JOIN Actor a
    WHERE @kind='customers' AND a.MaVaiTro IN ('VT02','VT03','VT05')
    UNION ALL
    SELECT c.MaChiNhanh,c.TenChiNhanh,NULL,NULL,NULL FROM dbo.CHI_NHANH c CROSS JOIN Actor a
    WHERE @kind='branches' AND (a.MaVaiTro IN ('VT01','VT02') OR c.MaChiNhanh=a.MaChiNhanh)
    UNION ALL
    SELECT d.MaDanhMuc,d.TenDanhMuc,NULL,NULL,NULL FROM dbo.DANH_MUC d CROSS JOIN Actor a
    WHERE @kind='categories' AND a.MaVaiTro IN ('VT02','VT03','VT04','VT05')
);
GO
GRANT SELECT ON dbo.fn_WebUiOptions TO db_app;
GO
CREATE OR ALTER FUNCTION dbo.fn_WebGiaGanNhat(@employee varchar(32), @product varchar(32))
RETURNS TABLE AS RETURN
(
    SELECT h.GiaBan AS Price,h.SysStartTime AS FromUtc
    FROM dbo.HANG_HOA FOR SYSTEM_TIME ALL AS h
    WHERE h.MaHangHoa=@product AND EXISTS (SELECT 1 FROM dbo.TAI_KHOAN
        WHERE MaNhanVien=@employee AND MaVaiTro='VT02' AND TrangThai=1)
);
GO
GRANT SELECT ON dbo.fn_WebGiaGanNhat TO db_app;
GO
