SET NOCOUNT ON;
-- Q01: inventory with three-table join
SELECT * FROM dbo.vw_TonKho;
-- Q02: daily revenue
SELECT * FROM dbo.vw_DoanhThuNgay;
-- Q03: products without sales (outer join)
SELECT h.MaHangHoa,h.TenHangHoa FROM dbo.HANG_HOA h LEFT JOIN dbo.CHI_TIET_HOA_DON d ON d.MaHangHoa=h.MaHangHoa LEFT JOIN dbo.HOA_DON a ON a.MaHoaDon=d.MaHoaDon AND a.TrangThai='HOAN_TAT' GROUP BY h.MaHangHoa,h.TenHangHoa HAVING COUNT(a.MaHoaDon)=0;
-- Q04: completed sales by branch
SELECT c.MaChiNhanh,c.TenChiNhanh,SUM(t.SoTienThanhToan) AS DoanhThu FROM dbo.CHI_NHANH c JOIN dbo.HOA_DON h ON h.MaChiNhanh=c.MaChiNhanh JOIN dbo.THANH_TOAN t ON t.MaHoaDon=h.MaHoaDon WHERE h.TrangThai='HOAN_TAT' GROUP BY c.MaChiNhanh,c.TenChiNhanh;
-- Q05: customers with points
SELECT MaKhachHang,HoTen,SoDiemHienCo FROM dbo.KHACH_HANG WHERE SoDiemHienCo>0;
-- Q06: correlated subquery, products above category average
SELECT h.MaHangHoa,h.GiaBan FROM dbo.HANG_HOA h WHERE h.GiaBan>(SELECT AVG(x.GiaBan) FROM dbo.HANG_HOA x WHERE x.MaDanhMuc=h.MaDanhMuc);
-- Q07: recursive category tree; cycle guard
;WITH Tree AS (SELECT MaDanhMuc,TenDanhMuc,MaDanhMucCha,0 AS Cap,CAST('/'+MaDanhMuc+'/' AS varchar(max)) AS DuongDan FROM dbo.DANH_MUC WHERE MaDanhMucCha IS NULL UNION ALL SELECT d.MaDanhMuc,d.TenDanhMuc,d.MaDanhMucCha,t.Cap+1,CAST(t.DuongDan+d.MaDanhMuc+'/' AS varchar(max)) FROM dbo.DANH_MUC d JOIN Tree t ON d.MaDanhMucCha=t.MaDanhMuc WHERE CHARINDEX('/'+d.MaDanhMuc+'/',t.DuongDan)=0) SELECT * FROM Tree OPTION(MAXRECURSION 100);
-- Q08: rank products by completed sales
SELECT d.MaHangHoa,SUM(CONVERT(bigint,d.SoLuongBan)) AS SoLuong,DENSE_RANK() OVER(ORDER BY SUM(CONVERT(bigint,d.SoLuongBan)) DESC) AS Hang FROM dbo.CHI_TIET_HOA_DON d JOIN dbo.HOA_DON h ON h.MaHoaDon=d.MaHoaDon WHERE h.TrangThai='HOAN_TAT' GROUP BY d.MaHangHoa;
-- Q09: customers without completed invoices
SELECT k.MaKhachHang,k.HoTen FROM dbo.KHACH_HANG k WHERE NOT EXISTS(SELECT 1 FROM dbo.HOA_DON h WHERE h.MaKhachHang=k.MaKhachHang AND h.TrangThai='HOAN_TAT');
-- Q10: products stocked in every active warehouse (relational division)
SELECT h.MaHangHoa FROM dbo.HANG_HOA h WHERE EXISTS(SELECT 1 FROM dbo.KHO_HANG WHERE TrangThai=1) AND NOT EXISTS(SELECT 1 FROM dbo.KHO_HANG k WHERE k.TrangThai=1 AND NOT EXISTS(SELECT 1 FROM dbo.TON_KHO t WHERE t.MaKho=k.MaKho AND t.MaHangHoa=h.MaHangHoa AND t.SoLuongTon>0));
-- Q11: inbound totals
SELECT p.MaKho,SUM(CONVERT(bigint,d.SoLuongNhap)) AS TongNhap FROM dbo.PHIEU_NHAP p JOIN dbo.CHI_TIET_PHIEU_NHAP d ON d.MaPhieuNhap=p.MaPhieuNhap WHERE p.TrangThai='XAC_NHAN' GROUP BY p.MaKho;
-- Q12: outbound totals
SELECT p.MaKho,SUM(CONVERT(bigint,d.SoLuongXuat)) AS TongXuat FROM dbo.PHIEU_XUAT p JOIN dbo.CHI_TIET_PHIEU_XUAT d ON d.MaPhieuXuat=p.MaPhieuXuat WHERE p.TrangThai='XAC_NHAN' GROUP BY p.MaKho;
-- Q13: pending transfers
SELECT MaPhieuChuyen,MaKhoNguon,MaKhoDich,TrangThai FROM dbo.PHIEU_CHUYEN_KHO WHERE TrangThai IN ('DANG_CHUYEN','CHO_XU_LY');
-- Q14: discrepancies
SELECT p.MaPhieuChuyen,d.MaHangHoa,c.SoLuongKiemDem,c.SoLuongThatThoat,c.TrangThaiXuLy FROM dbo.CHENH_LECH_CHUYEN_KHO c JOIN dbo.CHI_TIET_CHUYEN_KHO d ON d.MaChiTietChuyen=c.MaChiTietChuyen JOIN dbo.PHIEU_CHUYEN_KHO p ON p.MaPhieuChuyen=d.MaPhieuChuyen;
-- Q15: invoice totals
SELECT MaHoaDon,dbo.fn_TongTienHoaDon(MaHoaDon) AS TongTien FROM dbo.HOA_DON;
-- Q16: price history
SELECT MaHangHoa,GiaBan,SysStartTime,SysEndTime FROM dbo.HANG_HOA FOR SYSTEM_TIME ALL WHERE MaHangHoa='HH001' ORDER BY SysStartTime;
-- Q17: running revenue by branch
SELECT MaChiNhanh,Ngay,DoanhThu,SUM(DoanhThu) OVER(PARTITION BY MaChiNhanh ORDER BY Ngay ROWS UNBOUNDED PRECEDING) AS LuyKe FROM dbo.vw_DoanhThuNgay;
-- Q18: stock ledger reconciliation (initial stock zero)
SELECT t.MaKho,t.MaHangHoa,t.SoLuongTon,COALESCE(SUM(CONVERT(bigint,b.SoLuongBienDong)),0) AS SoLuongSoCai FROM dbo.TON_KHO t LEFT JOIN dbo.BIEN_DONG_KHO b ON b.MaKho=t.MaKho AND b.MaHangHoa=t.MaHangHoa GROUP BY t.MaKho,t.MaHangHoa,t.SoLuongTon HAVING t.SoLuongTon<>COALESCE(SUM(CONVERT(bigint,b.SoLuongBienDong)),0);
-- Q19: loyalty reconciliation
SELECT k.MaKhachHang,k.SoDiemHienCo FROM dbo.KHACH_HANG k LEFT JOIN dbo.LICH_SU_DIEM l ON l.MaKhachHang=k.MaKhachHang GROUP BY k.MaKhachHang,k.SoDiemHienCo HAVING k.SoDiemHienCo<>COALESCE(SUM(CONVERT(bigint,l.SoDiemThayDoi)),0);
-- Q20: payment method statistics
SELECT t.PhuongThucThanhToan,COUNT_BIG(*) AS SoGiaoDich,SUM(t.SoTienThanhToan) AS TongTien FROM dbo.THANH_TOAN t JOIN dbo.HOA_DON h ON h.MaHoaDon=t.MaHoaDon WHERE h.TrangThai='HOAN_TAT' GROUP BY t.PhuongThucThanhToan;
