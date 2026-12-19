SET NOCOUNT ON;
SET DATEFIRST 1;
IF DB_NAME()<>'RetailCore_WebSmoke_DemoDT02' AND DB_NAME() NOT LIKE 'RetailCore[_]WebSmoke[_]DemoDT02[_]R%' THROW 55005,'Demo only',1;
SELECT DB_NAME(),SYSDATETIMEOFFSET();
DBCC CHECKDB WITH NO_INFOMSGS,ALL_ERRORMSGS;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
DECLARE @x TABLE(test varchar(60),errors int);
INSERT @x
SELECT 'FK/check disabled or untrusted',COUNT(*) FROM (SELECT is_disabled,is_not_trusted FROM sys.foreign_keys UNION ALL SELECT is_disabled,is_not_trusted FROM sys.check_constraints) q WHERE is_disabled=1 OR is_not_trusted=1
UNION ALL SELECT 'Disabled triggers',COUNT(*) FROM sys.triggers WHERE is_disabled=1
UNION ALL SELECT 'Duplicate phones',COUNT(*) FROM (SELECT SoDienThoai FROM KHACH_HANG GROUP BY SoDienThoai HAVING COUNT(*)>1) x
UNION ALL SELECT 'Disabled unique indexes',COUNT(*) FROM sys.indexes WHERE is_unique=1 AND is_disabled=1
UNION ALL SELECT 'Stock vs ledger',COUNT(*) FROM TON_KHO t OUTER APPLY(SELECT SUM(SoLuongBienDong) q FROM BIEN_DONG_KHO m WHERE m.MaKho=t.MaKho AND m.MaHangHoa=t.MaHangHoa) s WHERE SoLuongTon<0 OR SoLuongTon<>ISNULL(q,0)
UNION ALL SELECT 'Negative stock over time',COUNT(*) FROM (SELECT SUM(SoLuongBienDong) OVER(PARTITION BY MaKho,MaHangHoa ORDER BY ThoiGianBienDong,MaBienDong) bal FROM BIEN_DONG_KHO) a WHERE bal<0
UNION ALL SELECT 'Invoice/payment/lines',COUNT(*) FROM HOA_DON h OUTER APPLY(SELECT SUM(SoLuongBan*DonGiaBan) amt FROM CHI_TIET_HOA_DON d WHERE d.MaHoaDon=h.MaHoaDon) q OUTER APPLY(SELECT COUNT(*) n,SUM(SoTienThanhToan) paid FROM THANH_TOAN t WHERE t.MaHoaDon=h.MaHoaDon) p WHERE h.TrangThai<>'HOAN_TAT' OR amt IS NULL OR n<>1 OR amt<>paid
UNION ALL SELECT 'Sale movements',COUNT(*) FROM CHI_TIET_HOA_DON d JOIN HOA_DON h ON h.MaHoaDon=d.MaHoaDon JOIN KHO_HANG k ON k.MaChiNhanh=h.MaChiNhanh LEFT JOIN BIEN_DONG_KHO m ON m.MaChiTietHoaDon=d.MaChiTietHoaDon WHERE m.MaBienDong IS NULL OR m.LoaiBienDong<>'XUAT_BAN' OR m.SoLuongBienDong<>-d.SoLuongBan OR m.MaKho<>k.MaKho OR m.MaHangHoa<>d.MaHangHoa
UNION ALL SELECT 'Points per invoice',COUNT(*) FROM HOA_DON h JOIN THANH_TOAN t ON t.MaHoaDon=h.MaHoaDon OUTER APPLY(SELECT COUNT(*) n,SUM(SoDiemThayDoi) pts,MAX(MaKhachHang) c FROM LICH_SU_DIEM l WHERE l.MaHoaDon=h.MaHoaDon) l WHERE n<>IIF(h.MaKhachHang IS NOT NULL AND SoTienThanhToan>=10000,1,0) OR (n=1 AND (pts<>FLOOR(SoTienThanhToan/10000.0) OR c<>h.MaKhachHang))
UNION ALL SELECT 'Points balance',COUNT(*) FROM KHACH_HANG k OUTER APPLY(SELECT SUM(SoDiemThayDoi) pts FROM LICH_SU_DIEM l WHERE l.MaKhachHang=k.MaKhachHang) s WHERE k.SoDiemHienCo<>ISNULL(pts,0)
UNION ALL SELECT 'Empty receipts',COUNT(*) FROM PHIEU_NHAP p WHERE NOT EXISTS(SELECT 1 FROM CHI_TIET_PHIEU_NHAP d WHERE d.MaPhieuNhap=p.MaPhieuNhap)
UNION ALL SELECT 'Empty dispatches',COUNT(*) FROM PHIEU_XUAT p WHERE NOT EXISTS(SELECT 1 FROM CHI_TIET_PHIEU_XUAT d WHERE d.MaPhieuXuat=p.MaPhieuXuat)
UNION ALL SELECT 'Empty transfers',COUNT(*) FROM PHIEU_CHUYEN_KHO p WHERE NOT EXISTS(SELECT 1 FROM CHI_TIET_CHUYEN_KHO d WHERE d.MaPhieuChuyen=p.MaPhieuChuyen)
UNION ALL SELECT 'Inbound proof',COUNT(*) FROM CHI_TIET_PHIEU_NHAP d JOIN PHIEU_NHAP p ON p.MaPhieuNhap=d.MaPhieuNhap LEFT JOIN BIEN_DONG_KHO m ON d.MaChiTietNhap=m.MaChiTietNhap WHERE m.MaBienDong IS NULL OR m.SoLuongBienDong<>d.SoLuongNhap OR p.MaKho<>m.MaKho OR d.MaHangHoa<>m.MaHangHoa
UNION ALL SELECT 'Outbound proof',COUNT(*) FROM CHI_TIET_PHIEU_XUAT d JOIN PHIEU_XUAT p ON p.MaPhieuXuat=d.MaPhieuXuat LEFT JOIN BIEN_DONG_KHO m ON d.MaChiTietXuat=m.MaChiTietXuat WHERE m.MaBienDong IS NULL OR m.SoLuongBienDong<>-d.SoLuongXuat OR p.MaKho<>m.MaKho OR d.MaHangHoa<>m.MaHangHoa
UNION ALL SELECT 'Transfer proof',COUNT(*) FROM PHIEU_CHUYEN_KHO p JOIN CHI_TIET_CHUYEN_KHO d ON d.MaPhieuChuyen=p.MaPhieuChuyen LEFT JOIN CHENH_LECH_CHUYEN_KHO c ON c.MaChiTietChuyen=d.MaChiTietChuyen OUTER APPLY(SELECT COUNT(*) n,SUM(IIF(LoaiBienDong='XUAT_CHUYEN',-SoLuongBienDong,0)) sent,SUM(IIF(LoaiBienDong='NHAP_CHUYEN',SoLuongBienDong,0)) received FROM BIEN_DONG_KHO m WHERE m.MaChiTietChuyen=d.MaChiTietChuyen AND m.MaHangHoa=d.MaHangHoa AND m.MaKho=IIF(m.LoaiBienDong='XUAT_CHUYEN',p.MaKhoNguon,p.MaKhoDich)) s
WHERE n<>CASE p.TrangThai WHEN 'NHAP' THEN 0 WHEN 'HOAN_TAT' THEN 2 ELSE 1 END OR (p.TrangThai<>'NHAP' AND sent<>d.SoLuongThucGui) OR (p.TrangThai='HOAN_TAT' AND (received<>d.SoLuongThucNhan OR received+ISNULL(c.SoLuongThatThoat,0)<>sent)) OR (p.TrangThai='CHO_XU_LY' AND ISNULL(c.TrangThaiXuLy,'')<>'CHO_XU_LY') OR (p.TrangThai<>'HOAN_TAT' AND received>0)
UNION ALL SELECT 'Revenue vs detail',COUNT(*) FROM (SELECT MaChiNhanh,SUM(DoanhThu) total FROM vw_DoanhThuNgay GROUP BY MaChiNhanh) v FULL JOIN (SELECT h.MaChiNhanh,SUM(SoLuongBan*DonGiaBan) total FROM HOA_DON h JOIN CHI_TIET_HOA_DON d ON d.MaHoaDon=h.MaHoaDon WHERE h.TrangThai='HOAN_TAT' GROUP BY h.MaChiNhanh) a ON a.MaChiNhanh=v.MaChiNhanh WHERE ISNULL(a.total,-1)<>ISNULL(v.total,-2)
UNION ALL SELECT 'Runtime privilege',IIF(IS_ROLEMEMBER('db_app','retail_app')=1 AND IS_ROLEMEMBER('db_owner','retail_app')=0,0,1);
SELECT * FROM @x;
IF EXISTS(SELECT 1 FROM @x WHERE errors<>0) THROW 55010,'Integrity error',1;
SELECT 'PASS DBCC and consistency';

