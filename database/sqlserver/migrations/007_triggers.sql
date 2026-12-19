SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER dbo.trg_HoaDon_TichDiem ON dbo.HOA_DON AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.MaHoaDon=i.MaHoaDon WHERE d.TrangThai='HOAN_TAT' AND i.TrangThai<>'HOAN_TAT') THROW 51301,'Completed invoice cannot be reopened.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.MaHoaDon=i.MaHoaDon WHERE i.TrangThai='HOAN_TAT' AND d.TrangThai<>'HOAN_TAT' AND NOT EXISTS(SELECT 1 FROM dbo.THANH_TOAN t WHERE t.MaHoaDon=i.MaHoaDon)) THROW 51302,'Payment required.',1;
 DECLARE @earned TABLE(MaKhachHang varchar(32),Diem int);
 INSERT dbo.LICH_SU_DIEM(MaKhachHang,MaHoaDon,SoDiemThayDoi)
 OUTPUT inserted.MaKhachHang,inserted.SoDiemThayDoi INTO @earned
 SELECT i.MaKhachHang,i.MaHoaDon,CONVERT(int,FLOOR(t.SoTienThanhToan/10000.0)) FROM inserted i JOIN deleted d ON d.MaHoaDon=i.MaHoaDon JOIN dbo.THANH_TOAN t ON t.MaHoaDon=i.MaHoaDon WHERE i.TrangThai='HOAN_TAT' AND d.TrangThai<>'HOAN_TAT' AND i.MaKhachHang IS NOT NULL AND t.SoTienThanhToan>=10000;
 UPDATE k SET SoDiemHienCo=k.SoDiemHienCo+e.Diem FROM dbo.KHACH_HANG k JOIN (SELECT MaKhachHang,SUM(CONVERT(bigint,Diem)) Diem FROM @earned GROUP BY MaKhachHang) e ON e.MaKhachHang=k.MaKhachHang;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_HangHoa_Audit ON dbo.HANG_HOA AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.NHAT_KY_HE_THONG(NguonThaoTac,LoaiHanhDong,LoaiDoiTuong,MaDoiTuong,DuLieuTruoc,DuLieuSau)
 SELECT N'DATABASE',N'CAP_NHAT_GIA',N'HANG_HOA',i.MaHangHoa,(SELECT d.GiaBan AS GiaBan FOR JSON PATH,WITHOUT_ARRAY_WRAPPER),(SELECT i.GiaBan AS GiaBan FOR JSON PATH,WITHOUT_ARRAY_WRAPPER) FROM inserted i JOIN deleted d ON d.MaHangHoa=i.MaHangHoa WHERE i.GiaBan<>d.GiaBan;
END;
GO
