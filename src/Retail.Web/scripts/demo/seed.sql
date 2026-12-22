-- Only run through manage.py against the dedicated demo project.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET DATEFIRST 1;
IF DB_NAME()<>'RetailCore_WebSmoke_DemoDT02' THROW 55001,'Demo only',1;
BEGIN TRAN;
IF EXISTS(SELECT 1 FROM HOA_DON WITH(TABLOCKX,HOLDLOCK)) OR EXISTS(SELECT 1 FROM BIEN_DONG_KHO)
 OR EXISTS(SELECT 1 FROM TON_KHO WHERE SoLuongTon<>0)
 OR NOT EXISTS(SELECT 1 FROM WebComposeMigration WHERE Name='020_web_ui_read_models.sql')
 THROW 55002,'Fresh demo 020 required',1;
DECLARE @now datetimeoffset=SWITCHOFFSET(SYSDATETIMEOFFSET(),'+07:00');
DECLARE @today datetimeoffset=TODATETIMEOFFSET(CONVERT(datetime2,CONVERT(date,@now)),'+07:00');
DECLARE @first datetimeoffset=DATEADD(month,-6,@today),@days int;
SET @days=DATEDIFF(day,@first,@today);
-- STAFF
INSERT DANH_MUC(MaDanhMuc,TenDanhMuc,MaDanhMucCha,MoTa) VALUES
('DM11',N'Gia vị','DM01',N'Gia vị dùng trong bếp'),('DM12',N'Hóa mỹ phẩm','DM08',N'Giặt tẩy và vệ sinh');
UPDATE HANG_HOA SET MaDanhMuc='DM12' WHERE MaHangHoa IN ('HH094','HH095','HH096');
INSERT HANG_HOA(MaHangHoa,TenHangHoa,MaDanhMuc,DonViTinh,GiaBan,LoaiQuanLyHSD) VALUES
('HH101',N'Nước mắm cá cơm 500ml','DM11',N'Chai',42000,'CO_HSD'),
('HH102',N'Muối i-ốt 500g','DM11',N'Gói',6500,'CO_HSD'),
('HH103',N'Hạt nêm nấm 200g','DM11',N'Gói',24500,'CO_HSD'),
('HH104',N'Tương ớt 250g','DM11',N'Chai',16000,'CO_HSD'),
('HH105',N'Nước tương 300ml','DM11',N'Chai',19500,'CO_HSD');
UPDATE KHACH_HANG SET NgayDangKy=DATEADD(day,-1-CONVERT(int,RIGHT(MaKhachHang,4))%365,@first);
SELECT CONVERT(int,RIGHT(k.MaKho,2)) b,k.MaKho k,k.MaChiNhanh cn,
 (SELECT MIN(MaNhanVien) FROM TAI_KHOAN WHERE MaChiNhanh=k.MaChiNhanh AND MaVaiTro='VT04' AND TrangThai=1) nv,
 (SELECT MIN(MaNhanVien) FROM TAI_KHOAN WHERE MaChiNhanh=k.MaChiNhanh AND MaVaiTro='VT03' AND TrangThai=1) mgr
 INTO #B FROM KHO_HANG k;
SELECT MaChiNhanh cn,MaNhanVien nv,ROW_NUMBER() OVER(PARTITION BY MaChiNhanh ORDER BY MaNhanVien) rn,COUNT(*) OVER(PARTITION BY MaChiNhanh) cnt INTO #V FROM TAI_KHOAN WHERE MaVaiTro='VT05' AND TrangThai=1;
SELECT TOP(501) CONVERT(int,ROW_NUMBER() OVER(ORDER BY a.MaHangHoa,c.MaHangHoa))-1 n INTO #N FROM HANG_HOA a CROSS JOIN HANG_HOA c ORDER BY a.MaHangHoa,c.MaHangHoa;
-- Stable branch/day/slot identifiers. Limit today's times to the past.
SELECT b.*,d.n dayno,x.n slot,d.n*100+b.b*15+x.n id,
 DATEADD(minute,427+x.n*76+ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',d.n,b.b,x.n,77)))%46),DATEADD(day,d.n,@first)) dt
 INTO #slots FROM #N d CROSS JOIN #B b CROSS JOIN #N x
 WHERE d.n<=@days AND x.n<4+b.b%4+ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',b.b,d.n,43)))%3)+IIF(DATEPART(weekday,DATEADD(day,d.n,@first))>5,3,0);
SELECT s.*,CONCAT('HD',RIGHT('000000'+CONVERT(varchar(8),id),6)) hd,v.nv seller,
 CASE WHEN ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',id,8)))%10)<7 THEN CONCAT('KH',RIGHT('0000'+CONVERT(varchar(5),1+ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',id,41)))%IIF(id%5=0,80,500))),4)) END cust
 INTO #S FROM #slots s JOIN #V v ON v.cn=s.cn AND v.rn=1+s.id%v.cnt WHERE dt<DATEADD(minute,-3,@now);
-- One hot product plus distinct items from a rotating basket.
SELECT s.id,s.hd,s.k,s.dayno,s.dt,h.MaHangHoa hh,h.GiaBan price,
 1+IIF(ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',s.id,n.n,37)))%10)<3,1,0) qty INTO #L
 FROM #S s JOIN #N n ON n.n<2+ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',s.id,15)))%4)
 JOIN HANG_HOA h ON h.MaHangHoa=CONCAT('HH',RIGHT('000'+CONVERT(varchar(4),
 CASE WHEN n.n=0 THEN 1+ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',s.id,121)))%12) ELSE 13+(ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',s.id,343)))%93)+n.n*23)%93 END),3));
IF (SELECT COUNT(*) FROM #S) NOT BETWEEN 5000 AND 10000 OR (SELECT COUNT(*) FROM #L) NOT BETWEEN 15000 AND 40000 THROW 55003,'Volume',1;
-- Five supply cycles per warehouse. Inbound quantity covers demand plus a documented reserve.
SELECT b.*,n.n cycle,h.MaHangHoa hh,CONVERT(int,RIGHT(h.MaHangHoa,3)) item,h.GiaBan,
 CASE WHEN h.MaDanhMuc='DM02' THEN 1 WHEN h.MaDanhMuc='DM03' THEN 2 WHEN h.MaDanhMuc='DM04' THEN 3
 WHEN h.MaDanhMuc='DM06' THEN 4 WHEN h.MaDanhMuc='DM07' THEN 5 WHEN h.MaDanhMuc='DM09' THEN 6
 WHEN h.MaDanhMuc='DM12' THEN 7 WHEN h.MaDanhMuc='DM11' THEN 8 WHEN h.MaHangHoa<'HH094' THEN 9 ELSE 10 END grp
 INTO #supply FROM #B b CROSS JOIN HANG_HOA h JOIN #N n ON n.n<5;
SELECT a.*,CONCAT('PN',a.b,a.cycle,RIGHT('0'+CONVERT(varchar(2),grp),2)) pn,
 DATEADD(minute,300+a.grp*10+a.b,DATEADD(day,a.cycle*37,@first)) received,
 COALESCE(l.units,0)+CASE WHEN a.item=100 THEN 0 WHEN a.item=99 THEN IIF(a.cycle=0,2,0)
 WHEN a.cycle=0 THEN 20+(a.b*13+a.item*17)%50 ELSE 1+(a.b*7+a.item*3+a.cycle)%9 END units
 INTO #inbound FROM #supply a LEFT JOIN
 (SELECT k,hh,dayno/37 cycle,SUM(qty) units FROM #L GROUP BY k,hh,dayno/37) l ON a.k=l.k AND a.hh=l.hh AND a.cycle=l.cycle;
INSERT PHIEU_NHAP(MaPhieuNhap,MaKho,MaNhaCungCap,MaNhanVien,ThoiGianLap,ThoiGianXacNhan,TrangThai)
 SELECT DISTINCT pn,k,CONCAT('NCC',RIGHT('0'+CONVERT(varchar(2),CASE grp WHEN 1 THEN 1+cycle%2 WHEN 2 THEN 3+cycle%2 WHEN 3 THEN 12 WHEN 4 THEN 5+cycle%2 WHEN 5 THEN 7+cycle%2 WHEN 6 THEN 9 WHEN 7 THEN 10 WHEN 8 THEN 13 WHEN 9 THEN 14 ELSE IIF(cycle%2=0,11,15) END),2)),
 nv,DATEADD(minute,-8,received),received,'XAC_NHAN' FROM #inbound WHERE units>0;
INSERT CHI_TIET_PHIEU_NHAP(MaPhieuNhap,MaHangHoa,SoLuongNhap,GiaNhap)
 SELECT pn,hh,units,ROUND(GiaBan*(70+(item+cycle)%15)/100,-2) FROM #inbound WHERE units>0;
INSERT TON_KHO(MaKho,MaHangHoa,SoLuongTon) SELECT k,hh,0 FROM #supply WHERE cycle=0 AND item>100;
INSERT BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietNhap,ThoiGianBienDong)
 SELECT p.MaKho,d.MaHangHoa,'NHAP_KHO',d.SoLuongNhap,d.MaChiTietNhap,p.ThoiGianXacNhan FROM PHIEU_NHAP p JOIN CHI_TIET_PHIEU_NHAP d ON p.MaPhieuNhap=d.MaPhieuNhap;
UPDATE t SET SoLuongTon=x.qty FROM TON_KHO t JOIN (SELECT MaKho,MaHangHoa,SUM(SoLuongBienDong) qty FROM BIEN_DONG_KHO GROUP BY MaKho,MaHangHoa)x ON t.MaKho=x.MaKho AND t.MaHangHoa=x.MaHangHoa;
INSERT HOA_DON(MaHoaDon,MaChiNhanh,MaNhanVien,MaKhachHang,ThoiGianLap,TrangThai) SELECT hd,cn,seller,cust,dt,'NHAP' FROM #S;
INSERT CHI_TIET_HOA_DON(MaHoaDon,MaHangHoa,SoLuongBan,DonGiaBan) SELECT hd,hh,qty,price FROM #L;
INSERT BIEN_DONG_KHO(MaKho,MaHangHoa,LoaiBienDong,SoLuongBienDong,MaChiTietHoaDon,ThoiGianBienDong)
 SELECT s.k,d.MaHangHoa,'XUAT_BAN',-d.SoLuongBan,d.MaChiTietHoaDon,DATEADD(minute,2,s.dt) FROM CHI_TIET_HOA_DON d JOIN #S s ON s.hd=d.MaHoaDon;
UPDATE t SET SoLuongTon=t.SoLuongTon+x.delta FROM TON_KHO t JOIN (SELECT MaKho,MaHangHoa,SUM(SoLuongBienDong) delta FROM BIEN_DONG_KHO WHERE LoaiBienDong='XUAT_BAN' GROUP BY MaKho,MaHangHoa)x ON t.MaKho=x.MaKho AND t.MaHangHoa=x.MaHangHoa;
INSERT THANH_TOAN(MaHoaDon,PhuongThucThanhToan,SoTienThanhToan,ThoiGianThanhToan)
 SELECT hd,IIF(ABS(CONVERT(int,HASHBYTES('SHA2_256',CONCAT_WS(':',id,22)))%10)<6,'TIEN_MAT','CHUYEN_KHOAN'),SUM(qty*price),DATEADD(minute,2,dt) FROM #L GROUP BY hd,id,dt;
UPDATE HOA_DON SET TrangThai='HOAN_TAT',ThoiGianHoanTat=DATEADD(minute,2,ThoiGianLap);
UPDATE l SET ThoiGianBienDong=h.ThoiGianHoanTat FROM LICH_SU_DIEM l JOIN HOA_DON h ON l.MaHoaDon=h.MaHoaDon;

-- Use the existing stock procedures for outbounds and transfers. Only the simulated business dates are shifted.
DECLARE @i int=0,@b int,@id varchar(32),@nv varchar(32),@r varchar(32),@mgr varchar(32),@k varchar(32),@dest varchar(32),@h varchar(32),@qty int,@dt datetimeoffset,@why nvarchar(255),@line bigint,@j nvarchar(max),@state int;
WHILE @i<75
BEGIN
 SET @b=1+@i%5;
 SELECT @nv=nv,@k=k FROM #B WHERE b=@b;
 SELECT @r=nv,@mgr=mgr,@dest=k FROM #B WHERE b=1+@b%5;
 SET @id=CONCAT('PX',1001+@i);
 SET @h=CONCAT('HH',RIGHT('000'+CONVERT(varchar(3),16+(@i*7)%75),3));
 SET @qty=1+@i%3;
 SET @why=CHOOSE(@qty,N'Bao bì hư hỏng',N'Xuất dùng nội bộ',N'Thất thoát sau kiểm kê');
 SET @dt=DATEADD(hour,10+@i%8,DATEADD(day,1+@i*12/5,@first));
 EXEC sp_TaoPhieuXuat @id,@k,@nv,@why;
 EXEC sp_ThemChiTietPhieuXuat @id,@nv,@h,@qty;
 EXEC sp_XacNhanPhieuXuat @id,@nv;
 UPDATE PHIEU_XUAT SET ThoiGianLap=DATEADD(minute,-15,@dt),ThoiGianXacNhan=@dt WHERE MaPhieuXuat=@id;
 UPDATE m SET ThoiGianBienDong=@dt FROM BIEN_DONG_KHO m JOIN CHI_TIET_PHIEU_XUAT d ON m.MaChiTietXuat=d.MaChiTietXuat WHERE d.MaPhieuXuat=@id;
 SET @id=CONCAT('PC',1001+@i);
 SET @h=CONCAT('HH',RIGHT('000'+CONVERT(varchar(3),1+(@i*11)%74),3));
 SET @state=@i/60+IIF(@i>=65,1,0)+IIF(@i>=70,1,0);
 SET @dt=IIF(@state=0,DATEADD(hour,8+@i%4,DATEADD(day,2+@i*3,@first)),DATEADD(hour,@i-77,@now));
 EXEC sp_TaoPhieuChuyen @id,@nv,@k,@dest;
 EXEC sp_ThemChiTietChuyen @id,@nv,@h,6;
 IF @state<3 EXEC sp_XuatChuyen @id,@nv;
 IF @state<2
 BEGIN
  SELECT @line=MaChiTietChuyen FROM CHI_TIET_CHUYEN_KHO WHERE MaPhieuChuyen=@id;
  SET @qty=IIF(@state=1 OR @i%4=0,5,6);
  SET @j=(SELECT @line id,@qty qty FOR JSON PATH);
  EXEC sp_KiemDemChuyen @id,@r,@j;
  IF @state=0
  BEGIN
   IF @qty=5 EXEC sp_XuLyChenhLechChuyen @id,@mgr,@line,5,N'Xác nhận hao hụt một đơn vị trên đường';
   EXEC sp_NhanChuyen @id,@r;
   UPDATE CHENH_LECH_CHUYEN_KHO SET ThoiGianXuLy=DATEADD(minute,100,@dt) WHERE MaChiTietChuyen=@line;
  END
 END
 UPDATE PHIEU_CHUYEN_KHO SET ThoiGianLap=@dt,ThoiGianXuat=IIF(@state<3,DATEADD(minute,20,@dt),NULL),ThoiGianNhan=IIF(@state=0,DATEADD(hour,2,@dt),NULL) WHERE MaPhieuChuyen=@id;
 UPDATE m SET ThoiGianBienDong=IIF(m.LoaiBienDong='XUAT_CHUYEN',p.ThoiGianXuat,p.ThoiGianNhan) FROM BIEN_DONG_KHO m JOIN CHI_TIET_CHUYEN_KHO d ON m.MaChiTietChuyen=d.MaChiTietChuyen JOIN PHIEU_CHUYEN_KHO p ON p.MaPhieuChuyen=d.MaPhieuChuyen WHERE p.MaPhieuChuyen=@id;
 SET @i+=1;
END;
IF EXISTS(SELECT 1 FROM (SELECT SUM(SoLuongBienDong) OVER(PARTITION BY MaKho,MaHangHoa ORDER BY ThoiGianBienDong,MaBienDong) bal FROM BIEN_DONG_KHO) x WHERE bal<0) THROW 55004,'Historical stock negative',1;
COMMIT;
DECLARE @before datetime2=SYSUTCDATETIME();
WAITFOR DELAY '00:00:01';
UPDATE HANG_HOA SET GiaBan=GiaBan+500 WHERE MaHangHoa IN ('HH001','HH002','HH046','HH066','HH101');
DECLARE @after datetime2=SYSUTCDATETIME();
SELECT @before,@after,a.MaHangHoa,a.GiaBan,b.GiaBan,MIN(d.DonGiaBan),MAX(d.DonGiaBan)
FROM HANG_HOA FOR SYSTEM_TIME AS OF @before a JOIN HANG_HOA FOR SYSTEM_TIME AS OF @after b ON a.MaHangHoa=b.MaHangHoa JOIN CHI_TIET_HOA_DON d ON a.MaHangHoa=d.MaHangHoa WHERE a.GiaBan<>b.GiaBan GROUP BY a.MaHangHoa,a.GiaBan,b.GiaBan;

