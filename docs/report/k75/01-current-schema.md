> Bản trích đối chiếu trước e21b47f. Với ERD, Use Case, Q04 và rubric, dùng kết luận tại [hồ sơ K75](README.md).

# 01 · Lược đồ vật lý SQL Server 2022

Bản đọc 2026-12-15T12:17:31.9458696Z từ dbo của RetailCore_WebSmoke_DemoDT02, phiên bản 16.0.4135.4. Thời điểm do máy chủ SQL trả về, hậu tố Z là UTC. Đối tượng người dùng gồm 21 bảng nghiệp vụ (tính cả hai sổ), 2 kỹ thuật và 1 lịch sử. Phân nhóm theo chức năng. SQL chỉ đánh dấu temporal cho HANG_HOA và HANG_HOA_HISTORY.

Nguồn là sys.tables, schemas, columns, types, computed_columns, default_constraints, indexes, index_columns, check_constraints, foreign_keys, foreign_key_columns, objects, database_permissions và WebComposeMigration. Không đọc giá trị mật khẩu. Đây là ảnh chụp catalog, không chứng minh từng byte DDL trùng Git. [Quan hệ và tên FK](02-entity-relationship-inventory.md) · [Khóa và phụ thuộc](04-functional-dependency-evidence.md).

## Lược đồ quan hệ trích từ catalog

Giữ thứ tự column_id. PK, UQ là ràng buộc toàn bảng. UX lọc chỉ áp dụng cho dòng thỏa điều kiện. Cột không có DEFAULT được đánh dấu —. Không suy nghĩa giá trị NULL từ DEFAULT.

| Bảng | Phân nhóm | Cột | PK | FK đi | CHECK |
| --- | --- | --- | --- | --- | --- |
| BIEN_DONG_KHO | Nghiệp vụ · sổ kho | 10 | MaBienDong | 5 | 4 |
| CHENH_LECH_CHUYEN_KHO | Nghiệp vụ | 8 | MaChenhLech | 2 | 3 |
| CHI_NHANH | Nghiệp vụ | 5 | MaChiNhanh | 0 | 0 |
| CHI_TIET_CHUYEN_KHO | Nghiệp vụ | 6 | MaChiTietChuyen | 2 | 3 |
| CHI_TIET_HOA_DON | Nghiệp vụ | 5 | MaChiTietHoaDon | 2 | 2 |
| CHI_TIET_PHIEU_NHAP | Nghiệp vụ | 5 | MaChiTietNhap | 2 | 2 |
| CHI_TIET_PHIEU_XUAT | Nghiệp vụ | 4 | MaChiTietXuat | 2 | 1 |
| DANH_MUC | Nghiệp vụ | 4 | MaDanhMuc | 1 | 1 |
| HANG_HOA | Nghiệp vụ · temporal hiện hành | 10 | MaHangHoa | 1 | 2 |
| HANG_HOA_HISTORY | Lịch sử temporal | 10 | — | 0 | 0 |
| HOA_DON | Nghiệp vụ | 7 | MaHoaDon | 3 | 2 |
| KHACH_HANG | Nghiệp vụ | 5 | MaKhachHang | 0 | 1 |
| KHO_HANG | Nghiệp vụ | 4 | MaKho | 1 | 0 |
| LICH_SU_DIEM | Nghiệp vụ · sổ điểm | 6 | MaLichSuDiem | 2 | 2 |
| NHA_CUNG_CAP | Nghiệp vụ | 5 | MaNhaCungCap | 0 | 0 |
| NHAT_KY_HE_THONG | Kỹ thuật audit | 9 | MaNhatKy | 1 | 2 |
| PHIEU_CHUYEN_KHO | Nghiệp vụ | 10 | MaPhieuChuyen | 5 | 5 |
| PHIEU_NHAP | Nghiệp vụ | 7 | MaPhieuNhap | 3 | 2 |
| PHIEU_XUAT | Nghiệp vụ | 7 | MaPhieuXuat | 2 | 3 |
| TAI_KHOAN | Nghiệp vụ | 7 | MaNhanVien | 2 | 0 |
| THANH_TOAN | Nghiệp vụ | 5 | MaThanhToan | 1 | 2 |
| TON_KHO | Nghiệp vụ | 3 | MaKho,MaHangHoa | 2 | 1 |
| VAI_TRO | Nghiệp vụ | 3 | MaVaiTro | 0 | 0 |
| WebComposeMigration | Kỹ thuật triển khai | 2 | Name | 0 | 0 |

## BIEN_DONG_KHO

`BIEN_DONG_KHO(MaBienDong, MaKho, MaHangHoa, LoaiBienDong, SoLuongBienDong, ThoiGianBienDong, MaChiTietNhap, MaChiTietXuat, MaChiTietChuyen, MaChiTietHoaDon)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaBienDong` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaKho` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHangHoa` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `LoaiBienDong` | varchar(30) | NOT NULL | UX lọc | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `SoLuongBienDong` | int | NOT NULL | — | — | — |
| 6 | `ThoiGianBienDong` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__BIEN_DONG__ThoiG__38B96646 | — |
| 7 | `MaChiTietNhap` | bigint | NULL | UX lọc, FK | — | — |
| 8 | `MaChiTietXuat` | bigint | NULL | UX lọc, FK | — | — |
| 9 | `MaChiTietChuyen` | bigint | NULL | UX lọc, FK | — | — |
| 10 | `MaChiTietHoaDon` | bigint | NULL | UX lọc, FK | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| IX_BDK_KHO_HH_TIME | IX NONCLUSTERED | MaKho, MaHangHoa, ThoiGianBienDong | LoaiBienDong,SoLuongBienDong | — |
| PK_BIEN_DONG_KHO | PK CLUSTERED | MaBienDong | — | — |
| UX_BDK_BAN | UX lọc NONCLUSTERED | MaChiTietHoaDon | — | `([MaChiTietHoaDon] IS NOT NULL)` |
| UX_BDK_CHUYEN | UX lọc NONCLUSTERED | MaChiTietChuyen, LoaiBienDong | — | `([MaChiTietChuyen] IS NOT NULL)` |
| UX_BDK_NHAP | UX lọc NONCLUSTERED | MaChiTietNhap | — | `([MaChiTietNhap] IS NOT NULL)` |
| UX_BDK_XUAT | UX lọc NONCLUSTERED | MaChiTietXuat | — | `([MaChiTietXuat] IS NOT NULL)` |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_BDK_CHIEU | `([LoaiBienDong]='NHAP_KHO' AND [MaChiTietNhap] IS NOT NULL AND [SoLuongBienDong]>(0) OR [LoaiBienDong]='XUAT_KHO' AND [MaChiTietXuat] IS NOT NULL AND [SoLuongBienDong]<(0) OR [LoaiBienDong]='XUAT_CHUYEN' AND [MaChiTietChuyen] IS NOT NULL AND [SoLuongBienDong]<(0) OR [LoaiBienDong]='NHAP_CHUYEN' AND [MaChiTietChuyen] IS NOT NULL AND [SoLuongBienDong]>(0) OR [LoaiBienDong]='XUAT_BAN' AND [MaChiTietHoaDon] IS NOT NULL AND [SoLuongBienDong]<(0))` |
| CK_BDK_LOAI | `([LoaiBienDong]='XUAT_BAN' OR [LoaiBienDong]='NHAP_CHUYEN' OR [LoaiBienDong]='XUAT_CHUYEN' OR [LoaiBienDong]='XUAT_KHO' OR [LoaiBienDong]='NHAP_KHO')` |
| CK_BDK_NGUON | `((((case when [MaChiTietNhap] IS NOT NULL then (1) else (0) end+case when [MaChiTietXuat] IS NOT NULL then (1) else (0) end)+case when [MaChiTietChuyen] IS NOT NULL then (1) else (0) end)+case when [MaChiTietHoaDon] IS NOT NULL then (1) else (0) end)=(1))` |
| CK_BDK_SOLUONG | `([SoLuongBienDong]<>(0))` |

## CHENH_LECH_CHUYEN_KHO

`CHENH_LECH_CHUYEN_KHO(MaChenhLech, MaChiTietChuyen, SoLuongKiemDem, SoLuongThatThoat, LyDoChenhLech, MaNVXuLy, ThoiGianXuLy, TrangThaiXuLy)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChenhLech` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaChiTietChuyen` | bigint | NOT NULL | UQ, FK | — | — |
| 3 | `SoLuongKiemDem` | int | NOT NULL | — | — | — |
| 4 | `SoLuongThatThoat` | int | NOT NULL | — | `((0))` DF__CHENH_LEC__SoLuo__451F3D2B | — |
| 5 | `LyDoChenhLech` | nvarchar(500) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 6 | `MaNVXuLy` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `ThoiGianXuLy` | datetimeoffset(7) | NULL | — | — | — |
| 8 | `TrangThaiXuLy` | varchar(20) | NOT NULL | — | `('CHO_XU_LY')` DF__CHENH_LEC__Trang__46136164 | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_CHENH_LECH_CHUYEN_KHO | PK CLUSTERED | MaChenhLech | — | — |
| UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen | UQ NONCLUSTERED | MaChiTietChuyen | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_CLCK_SOLUONG | `([SoLuongKiemDem]>=(0) AND [SoLuongThatThoat]>=(0))` |
| CK_CLCK_TRANGTHAI | `([TrangThaiXuLy]='DA_XU_LY' OR [TrangThaiXuLy]='CHO_XU_LY')` |
| CK_CLCK_XULY | `([TrangThaiXuLy]='CHO_XU_LY' AND [MaNVXuLy] IS NULL AND [ThoiGianXuLy] IS NULL AND [SoLuongThatThoat]=(0) OR [TrangThaiXuLy]='DA_XU_LY' AND [MaNVXuLy] IS NOT NULL AND [ThoiGianXuLy] IS NOT NULL AND [LyDoChenhLech] IS NOT NULL AND len(Trim([LyDoChenhLech]))>(0))` |

## CHI_NHANH

`CHI_NHANH(MaChiNhanh, TenChiNhanh, DiaChi, SoDienThoai, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChiNhanh` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenChiNhanh` | nvarchar(150) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `DiaChi` | nvarchar(255) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoDienThoai` | varchar(32) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `TrangThai` | bit | NOT NULL | — | `((1))` DF__CHI_NHANH__Trang__3AD6B8E2 | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_CHI_NHANH | PK CLUSTERED | MaChiNhanh | — | — |

## CHI_TIET_CHUYEN_KHO

`CHI_TIET_CHUYEN_KHO(MaChiTietChuyen, MaPhieuChuyen, MaHangHoa, SoLuongYeuCau, SoLuongThucGui, SoLuongThucNhan)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChiTietChuyen` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaPhieuChuyen` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHangHoa` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoLuongYeuCau` | int | NOT NULL | — | — | — |
| 5 | `SoLuongThucGui` | int | NULL | — | — | — |
| 6 | `SoLuongThucNhan` | int | NULL | — | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_CHI_TIET_CHUYEN_KHO | PK CLUSTERED | MaChiTietChuyen | — | — |
| UQ_CTCK_HANGHOA | UQ NONCLUSTERED | MaPhieuChuyen, MaHangHoa | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_CTCK_THUCGUI | `([SoLuongThucGui] IS NULL OR [SoLuongThucGui]>(0))` |
| CK_CTCK_THUCNHAN | `([SoLuongThucNhan] IS NULL OR [SoLuongThucGui] IS NOT NULL AND [SoLuongThucNhan]>=(0) AND [SoLuongThucNhan]<=[SoLuongThucGui])` |
| CK_CTCK_YEUCAU | `([SoLuongYeuCau]>(0))` |

## CHI_TIET_HOA_DON

`CHI_TIET_HOA_DON(MaChiTietHoaDon, MaHoaDon, MaHangHoa, SoLuongBan, DonGiaBan)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChiTietHoaDon` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaHoaDon` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHangHoa` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoLuongBan` | int | NOT NULL | — | — | — |
| 5 | `DonGiaBan` | decimal(18,0) | NOT NULL | — | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| IX_CTHD_HH | IX NONCLUSTERED | MaHangHoa | MaHoaDon,SoLuongBan,DonGiaBan | — |
| PK_CHI_TIET_HOA_DON | PK CLUSTERED | MaChiTietHoaDon | — | — |
| UQ_CTHD_HANGHOA | UQ NONCLUSTERED | MaHoaDon, MaHangHoa | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_CTHD_DONGIA | `([DonGiaBan]>=(0))` |
| CK_CTHD_SOLUONG | `([SoLuongBan]>(0))` |

## CHI_TIET_PHIEU_NHAP

`CHI_TIET_PHIEU_NHAP(MaChiTietNhap, MaPhieuNhap, MaHangHoa, SoLuongNhap, GiaNhap)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChiTietNhap` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaPhieuNhap` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHangHoa` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoLuongNhap` | int | NOT NULL | — | — | — |
| 5 | `GiaNhap` | decimal(18,0) | NOT NULL | — | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_CHI_TIET_PHIEU_NHAP | PK CLUSTERED | MaChiTietNhap | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_CTPN_GIANHAP | `([GiaNhap]>=(0))` |
| CK_CTPN_SOLUONG | `([SoLuongNhap]>(0))` |

## CHI_TIET_PHIEU_XUAT

`CHI_TIET_PHIEU_XUAT(MaChiTietXuat, MaPhieuXuat, MaHangHoa, SoLuongXuat)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaChiTietXuat` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaPhieuXuat` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHangHoa` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoLuongXuat` | int | NOT NULL | — | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_CHI_TIET_PHIEU_XUAT | PK CLUSTERED | MaChiTietXuat | — | — |
| UQ_CTPX_HANGHOA | UQ NONCLUSTERED | MaPhieuXuat, MaHangHoa | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_CTPX_SOLUONG | `([SoLuongXuat]>(0))` |

## DANH_MUC

`DANH_MUC(MaDanhMuc, TenDanhMuc, MoTa, MaDanhMucCha)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaDanhMuc` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenDanhMuc` | nvarchar(150) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MoTa` | nvarchar(500) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `MaDanhMucCha` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_DANH_MUC | PK CLUSTERED | MaDanhMuc | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_DANHMUC_CHA | `([MaDanhMucCha]<>[MaDanhMuc])` |

## HANG_HOA

`HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach, SysStartTime, SysEndTime)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaHangHoa` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenHangHoa` | nvarchar(200) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaDanhMuc` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `DonViTinh` | nvarchar(50) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `GiaBan` | decimal(18,0) | NOT NULL | — | — | — |
| 6 | `LoaiQuanLyHSD` | varchar(20) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `TrangThai` | bit | NOT NULL | — | `((1))` DF__HANG_HOA__TrangT__4C0144E4 | — |
| 8 | `MaVach` | varchar(64) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 9 | `SysStartTime` | datetime2(7) | NOT NULL | AS_ROW_START | — | — |
| 10 | `SysEndTime` | datetime2(7) | NOT NULL | AS_ROW_END | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_HANG_HOA | PK CLUSTERED | MaHangHoa | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_HANGHOA_GIABAN | `([GiaBan]>=(0))` |
| CK_HANGHOA_HSD | `([LoaiQuanLyHSD]='KHONG_HSD' OR [LoaiQuanLyHSD]='CO_HSD')` |

## HANG_HOA_HISTORY

`HANG_HOA_HISTORY(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach, SysStartTime, SysEndTime)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaHangHoa` | varchar(32) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenHangHoa` | nvarchar(200) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaDanhMuc` | varchar(32) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `DonViTinh` | nvarchar(50) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `GiaBan` | decimal(18,0) | NOT NULL | — | — | — |
| 6 | `LoaiQuanLyHSD` | varchar(20) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `TrangThai` | bit | NOT NULL | — | — | — |
| 8 | `MaVach` | varchar(64) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 9 | `SysStartTime` | datetime2(7) | NOT NULL | — | — | — |
| 10 | `SysEndTime` | datetime2(7) | NOT NULL | — | — | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| ix_HANG_HOA_HISTORY | IX CLUSTERED | SysEndTime, SysStartTime | — | — |

## HOA_DON

`HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, MaKhachHang, ThoiGianLap, ThoiGianHoanTat, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaHoaDon` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaChiNhanh` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaNhanVien` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `MaKhachHang` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `ThoiGianLap` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__HOA_DON__ThoiGia__62E4AA3C | — |
| 6 | `ThoiGianHoanTat` | datetimeoffset(7) | NULL | — | — | — |
| 7 | `TrangThai` | varchar(20) | NOT NULL | — | `('NHAP')` DF__HOA_DON__TrangTh__63D8CE75 | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| IX_HD_CN_TIME | IX NONCLUSTERED | MaChiNhanh, ThoiGianHoanTat | MaHoaDon,TrangThai,MaKhachHang | — |
| PK_HOA_DON | PK CLUSTERED | MaHoaDon | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_HD_THOIGIAN | `([TrangThai]='HOAN_TAT' AND [ThoiGianHoanTat] IS NOT NULL AND [ThoiGianHoanTat]>=[ThoiGianLap] OR ([TrangThai]='HUY' OR [TrangThai]='NHAP') AND [ThoiGianHoanTat] IS NULL)` |
| CK_HD_TRANGTHAI | `([TrangThai]='HUY' OR [TrangThai]='HOAN_TAT' OR [TrangThai]='NHAP')` |

## KHACH_HANG

`KHACH_HANG(MaKhachHang, HoTen, SoDienThoai, NgayDangKy, SoDiemHienCo)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaKhachHang` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `HoTen` | nvarchar(150) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `SoDienThoai` | varchar(32) | NOT NULL | UQ | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `NgayDangKy` | date | NOT NULL | — | `(CONVERT([date],sysdatetime()))` DF__KHACH_HAN__NgayD__3EA749C6 | — |
| 5 | `SoDiemHienCo` | int | NOT NULL | — | `((0))` DF__KHACH_HAN__SoDie__3F9B6DFF | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_KHACH_HANG | PK CLUSTERED | MaKhachHang | — | — |
| UQ_KHACH_HANG_SoDienThoai | UQ NONCLUSTERED | SoDienThoai | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_KH_DIEM | `([SoDiemHienCo]>=(0))` |

## KHO_HANG

`KHO_HANG(MaKho, MaChiNhanh, TenKho, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaKho` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaChiNhanh` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `TenKho` | nvarchar(150) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `TrangThai` | bit | NOT NULL | — | `((1))` DF__KHO_HANG__TrangT__53A266AC | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_KHO_HANG | PK CLUSTERED | MaKho | — | — |
| UQ_KHO_HANG_MaChiNhanh | UQ NONCLUSTERED | MaChiNhanh | — | — |

## LICH_SU_DIEM

`LICH_SU_DIEM(MaLichSuDiem, MaKhachHang, MaHoaDon, LoaiBienDong, SoDiemThayDoi, ThoiGianBienDong)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaLichSuDiem` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaKhachHang` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaHoaDon` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `LoaiBienDong` | varchar(20) | NOT NULL | — | `('TICH_DIEM')` DF__LICH_SU_D__LoaiB__6C6E1476 | SQL_Latin1_General_CP1_CI_AS |
| 5 | `SoDiemThayDoi` | int | NOT NULL | — | — | — |
| 6 | `ThoiGianBienDong` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__LICH_SU_D__ThoiG__6D6238AF | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_LICH_SU_DIEM | PK CLUSTERED | MaLichSuDiem | — | — |
| UQ_LICH_SU_DIEM_MaHoaDon | UQ NONCLUSTERED | MaHoaDon | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_LSD_DIEM | `([SoDiemThayDoi]>(0))` |
| CK_LSD_LOAI | `([LoaiBienDong]='TICH_DIEM')` |

## NHA_CUNG_CAP

`NHA_CUNG_CAP(MaNhaCungCap, TenNhaCungCap, DiaChi, SoDienThoai, NguoiLienHe)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaNhaCungCap` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenNhaCungCap` | nvarchar(200) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `DiaChi` | nvarchar(255) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoDienThoai` | varchar(32) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `NguoiLienHe` | nvarchar(150) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_NHA_CUNG_CAP | PK CLUSTERED | MaNhaCungCap | — | — |

## NHAT_KY_HE_THONG

`NHAT_KY_HE_THONG(MaNhatKy, MaNhanVien, NguonThaoTac, ThoiGianThaoTac, LoaiHanhDong, LoaiDoiTuong, MaDoiTuong, DuLieuTruoc, DuLieuSau)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaNhatKy` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaNhanVien` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `NguonThaoTac` | nvarchar(30) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `ThoiGianThaoTac` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__NHAT_KY_H__ThoiG__740F363E | — |
| 5 | `LoaiHanhDong` | nvarchar(100) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 6 | `LoaiDoiTuong` | nvarchar(100) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `MaDoiTuong` | varchar(256) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 8 | `DuLieuTruoc` | nvarchar(max) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 9 | `DuLieuSau` | nvarchar(max) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_NHAT_KY_HE_THONG | PK CLUSTERED | MaNhatKy | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_NK_JSON_SAU | `([DuLieuSau] IS NULL OR isjson([DuLieuSau])=(1))` |
| CK_NK_JSON_TRUOC | `([DuLieuTruoc] IS NULL OR isjson([DuLieuTruoc])=(1))` |

## PHIEU_CHUYEN_KHO

`PHIEU_CHUYEN_KHO(MaPhieuChuyen, MaKhoNguon, MaKhoDich, MaNVLap, MaNVXuat, MaNVNhan, ThoiGianLap, ThoiGianXuat, ThoiGianNhan, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaPhieuChuyen` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaKhoNguon` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaKhoDich` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `MaNVLap` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `MaNVXuat` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 6 | `MaNVNhan` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `ThoiGianLap` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__PHIEU_CHU__ThoiG__79C80F94 | — |
| 8 | `ThoiGianXuat` | datetimeoffset(7) | NULL | — | — | — |
| 9 | `ThoiGianNhan` | datetimeoffset(7) | NULL | — | — | — |
| 10 | `TrangThai` | varchar(20) | NOT NULL | — | `('NHAP')` DF__PHIEU_CHU__Trang__7ABC33CD | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| IX_PCK_DICH_STATUS | IX NONCLUSTERED | MaKhoDich, TrangThai | MaKhoNguon,ThoiGianXuat | — |
| PK_PHIEU_CHUYEN_KHO | PK CLUSTERED | MaPhieuChuyen | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_PCK_GIAIDOAN | `(([TrangThai]='HUY' OR [TrangThai]='NHAP') AND [ThoiGianXuat] IS NULL AND [ThoiGianNhan] IS NULL OR ([TrangThai]='CHO_XU_LY' OR [TrangThai]='DANG_CHUYEN') AND [ThoiGianXuat] IS NOT NULL AND [ThoiGianNhan] IS NULL OR [TrangThai]='HOAN_TAT' AND [ThoiGianXuat] IS NOT NULL AND [ThoiGianNhan] IS NOT NULL)` |
| CK_PCK_KHO | `([MaKhoNguon]<>[MaKhoDich])` |
| CK_PCK_NHANVIEN | `(([MaNVXuat] IS NULL AND [ThoiGianXuat] IS NULL OR [MaNVXuat] IS NOT NULL AND [ThoiGianXuat] IS NOT NULL) AND ([MaNVNhan] IS NULL AND [ThoiGianNhan] IS NULL OR [MaNVNhan] IS NOT NULL AND [ThoiGianNhan] IS NOT NULL))` |
| CK_PCK_THOIGIAN | `(([ThoiGianXuat] IS NULL OR [ThoiGianXuat]>=[ThoiGianLap]) AND ([ThoiGianNhan] IS NULL OR [ThoiGianXuat] IS NOT NULL AND [ThoiGianNhan]>=[ThoiGianXuat]))` |
| CK_PCK_TRANGTHAI | `([TrangThai]='HUY' OR [TrangThai]='HOAN_TAT' OR [TrangThai]='CHO_XU_LY' OR [TrangThai]='DANG_CHUYEN' OR [TrangThai]='NHAP')` |

## PHIEU_NHAP

`PHIEU_NHAP(MaPhieuNhap, MaKho, MaNhaCungCap, MaNhanVien, ThoiGianLap, ThoiGianXacNhan, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaPhieuNhap` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaKho` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaNhaCungCap` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `MaNhanVien` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `ThoiGianLap` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__PHIEU_NHA__ThoiG__07220AB2 | — |
| 6 | `ThoiGianXacNhan` | datetimeoffset(7) | NULL | — | — | — |
| 7 | `TrangThai` | varchar(20) | NOT NULL | — | `('NHAP')` DF__PHIEU_NHA__Trang__08162EEB | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| IX_PN_KHO_TIME | IX NONCLUSTERED | MaKho, ThoiGianXacNhan | MaNhaCungCap,TrangThai | — |
| PK_PHIEU_NHAP | PK CLUSTERED | MaPhieuNhap | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_PN_THOIGIAN | `([TrangThai]='XAC_NHAN' AND [ThoiGianXacNhan] IS NOT NULL AND [ThoiGianXacNhan]>=[ThoiGianLap] OR ([TrangThai]='HUY' OR [TrangThai]='NHAP') AND [ThoiGianXacNhan] IS NULL)` |
| CK_PN_TRANGTHAI | `([TrangThai]='HUY' OR [TrangThai]='XAC_NHAN' OR [TrangThai]='NHAP')` |

## PHIEU_XUAT

`PHIEU_XUAT(MaPhieuXuat, MaKho, MaNhanVien, ThoiGianLap, ThoiGianXacNhan, LyDoXuat, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaPhieuXuat` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaKho` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MaNhanVien` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `ThoiGianLap` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__PHIEU_XUA__ThoiG__0FB750B3 | — |
| 5 | `ThoiGianXacNhan` | datetimeoffset(7) | NULL | — | — | — |
| 6 | `LyDoXuat` | nvarchar(255) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `TrangThai` | varchar(20) | NOT NULL | — | `('NHAP')` DF__PHIEU_XUA__Trang__10AB74EC | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_PHIEU_XUAT | PK CLUSTERED | MaPhieuXuat | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_PX_LYDO | `(len(Trim([LyDoXuat]))>(0))` |
| CK_PX_THOIGIAN | `([TrangThai]='XAC_NHAN' AND [ThoiGianXacNhan] IS NOT NULL AND [ThoiGianXacNhan]>=[ThoiGianLap] OR ([TrangThai]='HUY' OR [TrangThai]='NHAP') AND [ThoiGianXacNhan] IS NULL)` |
| CK_PX_TRANGTHAI | `([TrangThai]='HUY' OR [TrangThai]='XAC_NHAN' OR [TrangThai]='NHAP')` |

## TAI_KHOAN

`TAI_KHOAN(MaNhanVien, HoTen, TenDangNhap, MatKhauHash, MaVaiTro, MaChiNhanh, TrangThai)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaNhanVien` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `HoTen` | nvarchar(150) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `TenDangNhap` | nvarchar(100) | NOT NULL | UQ | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `MatKhauHash` | nvarchar(255) | NOT NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 5 | `MaVaiTro` | varchar(32) | NOT NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 6 | `MaChiNhanh` | varchar(32) | NULL | FK | — | SQL_Latin1_General_CP1_CI_AS |
| 7 | `TrangThai` | bit | NOT NULL | — | `((1))` DF__TAI_KHOAN__Trang__58671BC9 | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_TAI_KHOAN | PK CLUSTERED | MaNhanVien | — | — |
| UQ_TAI_KHOAN_TenDangNhap | UQ NONCLUSTERED | TenDangNhap | — | — |

## THANH_TOAN

`THANH_TOAN(MaThanhToan, MaHoaDon, PhuongThucThanhToan, SoTienThanhToan, ThoiGianThanhToan)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaThanhToan` | bigint | NOT NULL | PK, IDENTITY | — | — |
| 2 | `MaHoaDon` | varchar(32) | NOT NULL | UQ, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `PhuongThucThanhToan` | varchar(20) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |
| 4 | `SoTienThanhToan` | decimal(18,0) | NOT NULL | — | — | — |
| 5 | `ThoiGianThanhToan` | datetimeoffset(7) | NOT NULL | — | `(sysdatetimeoffset())` DF__THANH_TOA__ThoiG__1940BAED | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_THANH_TOAN | PK CLUSTERED | MaThanhToan | — | — |
| UQ_THANH_TOAN_MaHoaDon | UQ NONCLUSTERED | MaHoaDon | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_TT_PHUONGTHUC | `([SoTienThanhToan]>(0) AND [PhuongThucThanhToan] IS NOT NULL AND ([PhuongThucThanhToan]='CHUYEN_KHOAN' OR [PhuongThucThanhToan]='TIEN_MAT') OR [SoTienThanhToan]=(0) AND [PhuongThucThanhToan] IS NULL)` |
| CK_TT_SOTIEN | `([SoTienThanhToan]>=(0))` |

## TON_KHO

`TON_KHO(MaKho, MaHangHoa, SoLuongTon)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaKho` | varchar(32) | NOT NULL | PK, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `MaHangHoa` | varchar(32) | NOT NULL | PK, FK | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `SoLuongTon` | int | NOT NULL | — | `((0))` DF__TON_KHO__SoLuong__5D2BD0E6 | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_TONKHO | PK CLUSTERED | MaKho, MaHangHoa | — | — |


| CHECK | Biểu thức catalog |
| --- | --- |
| CK_TKHO_SOLUONG | `([SoLuongTon]>=(0))` |

## VAI_TRO

`VAI_TRO(MaVaiTro, TenVaiTro, MoTa)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `MaVaiTro` | varchar(32) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `TenVaiTro` | nvarchar(100) | NOT NULL | UQ | — | SQL_Latin1_General_CP1_CI_AS |
| 3 | `MoTa` | nvarchar(500) | NULL | — | — | SQL_Latin1_General_CP1_CI_AS |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK_VAI_TRO | PK CLUSTERED | MaVaiTro | — | — |
| UQ_VAI_TRO_TenVaiTro | UQ NONCLUSTERED | TenVaiTro | — | — |

## WebComposeMigration

`WebComposeMigration(Name, AppliedAt)`

| # | Thuộc tính | Kiểu | Miền NULL | Vai trò | DEFAULT và tên | Collation |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `Name` | nvarchar(128) | NOT NULL | PK | — | SQL_Latin1_General_CP1_CI_AS |
| 2 | `AppliedAt` | datetime2(7) | NOT NULL | — | `(sysutcdatetime())` DF__WebCompos__Appli__4DB4832C | — |


| Ràng buộc / chỉ mục | Loại | Cột khóa, mặc định ASC | INCLUDE | Bộ lọc |
| --- | --- | --- | --- | --- |
| PK__WebCompo__737584F7A89DC7A7 | PK CLUSTERED | Name | — | — |

## Migration đã ghi nhận

Đường dẫn từ gốc repo. SQL nghiệp vụ 008, benchmark 009, sinh dữ liệu lớn 011 và kịch bản hai phiên 012 là script riêng.

| STT | Tệp |
| --- | --- |
| 1 | database/sqlserver/migrations/001_foundation.sql |
| 2 | database/sqlserver/migrations/002_seed_master_data.sql |
| 3 | database/sqlserver/migrations/003_inbound.sql |
| 4 | database/sqlserver/migrations/004_outbound.sql |
| 5 | database/sqlserver/migrations/005_transfer.sql |
| 6 | database/sqlserver/migrations/006_sales.sql |
| 7 | database/sqlserver/migrations/007_triggers.sql |
| 8 | database/sqlserver/migrations/008_views_functions.sql |
| 9 | database/sqlserver/migrations/009_indexes.sql |
| 10 | database/sqlserver/migrations/010_security.sql |
| 11 | database/sqlserver/migrations/013_web_authentication.sql |
| 12 | src/Retail.Web/Data/Sql/014_web_transactions.sql |
| 13 | src/Retail.Web/Data/Sql/015_web_master_data.sql |
| 14 | src/Retail.Web/Data/Sql/016_web_reporting.sql |
| 15 | src/Retail.Web/Data/Sql/017_web_core_completion.sql |
| 16 | src/Retail.Web/Data/Sql/018_web_final_audit.sql |
| 17 | src/Retail.Web/Data/Sql/019_web_self_password.sql |
| 18 | src/Retail.Web/Data/Sql/020_web_ui_read_models.sql |

## Module theo catalog

P là procedure, FN là hàm vô hướng, IF là hàm bảng nội tuyến, TR là trigger, V là view. Vị trí là khai báo gần nhất tìm được trong chuỗi migration.

| Loại | Tên | Bảng trigger | Vị trí trong mã |
| --- | --- | --- | --- |
| FN | fn_TongTienHoaDon | — | 008_views_functions.sql L17 |
| IF | fn_GiaTaiThoiDiem | — | 008_views_functions.sql L23 |
| IF | fn_WebBaoCaoDiem | — | 017_web_core_completion.sql L36 |
| IF | fn_WebBienDong | — | 016_web_reporting.sql L19 |
| IF | fn_WebChiNhanhTaiKhoan | — | 019_web_self_password.sql L28 |
| IF | fn_WebChiTietChuyen | — | 014_web_transactions.sql L18 |
| IF | fn_WebChiTietHoaDon | — | 014_web_transactions.sql L41 |
| IF | fn_WebChuyenKho | — | 014_web_transactions.sql L4 |
| IF | fn_WebDanhSach | — | 015_web_master_data.sql L4 |
| IF | fn_WebDiem | — | 015_web_master_data.sql L31 |
| IF | fn_WebDongPhieuKho | — | 016_web_reporting.sql L85 |
| IF | fn_WebGiaGanNhat | — | 020_web_ui_read_models.sql L43 |
| IF | fn_WebHangBanChay | — | 016_web_reporting.sql L55 |
| IF | fn_WebHangDangChuyen | — | 017_web_core_completion.sql L51 |
| IF | fn_WebHoaDon | — | 014_web_transactions.sql L29 |
| IF | fn_WebNhapXuatTon | — | 016_web_reporting.sql L34 |
| IF | fn_WebPhien | — | 018_web_final_audit.sql L4 |
| IF | fn_WebPhieuKho | — | 016_web_reporting.sql L70 |
| IF | fn_WebTonKho | — | 016_web_reporting.sql L4 |
| IF | fn_WebUiOptions | — | 020_web_ui_read_models.sql L4 |
| P | sp_KiemDemChuyen | — | 005_transfer.sql L63 |
| P | sp_NhanChuyen | — | 005_transfer.sql L105 |
| P | sp_TaoHoaDon | — | 006_sales.sql L4 |
| P | sp_TaoPhieuChuyen | — | 005_transfer.sql L4 |
| P | sp_TaoPhieuNhap | — | 003_inbound.sql L5 |
| P | sp_TaoPhieuXuat | — | 004_outbound.sql L5 |
| P | sp_ThanhToanHoaDon | — | 006_sales.sql L27 |
| P | sp_ThemChiTietChuyen | — | 005_transfer.sql L21 |
| P | sp_ThemChiTietHoaDon | — | 006_sales.sql L14 |
| P | sp_ThemChiTietPhieuNhap | — | 003_inbound.sql L21 |
| P | sp_ThemChiTietPhieuXuat | — | 004_outbound.sql L21 |
| P | sp_TimTaiKhoanDangNhap | — | 013_web_authentication.sql L12 |
| P | sp_WebDoiMatKhau | — | 019_web_self_password.sql L4 |
| P | sp_WebLuuDanhSach | — | 015_web_master_data.sql L43 |
| P | sp_WebSuaDongChuyen | — | 017_web_core_completion.sql L4 |
| P | sp_WebSuaSoLuongNhapXuat | — | 016_web_reporting.sql L104 |
| P | sp_WebThemDongChuyen | — | 018_web_final_audit.sql L12 |
| P | sp_XacNhanPhieuNhap | — | 003_inbound.sql L39 |
| P | sp_XacNhanPhieuXuat | — | 004_outbound.sql L39 |
| P | sp_XuatChuyen | — | 005_transfer.sql L39 |
| P | sp_XuLyChenhLechChuyen | — | 005_transfer.sql L85 |
| TR | trg_HangHoa_Audit | HANG_HOA | 007_triggers.sql L16 |
| TR | trg_HoaDon_TichDiem | HOA_DON | 007_triggers.sql L4 |
| V | vw_DanhMucCongKhai | — | 008_views_functions.sql L14 |
| V | vw_DoanhThuNgay | — | 008_views_functions.sql L8 |
| V | vw_TonKho | — | 008_views_functions.sql L4 |

## Quyền trực tiếp của ba role

Không tính quyền server, quyền kế thừa hay ánh xạ tài khoản cá nhân.

| Role | Thao tác | Đối tượng |
| --- | --- | --- |
| db_admin | GRANT CONTROL | DATABASE |
| db_app | GRANT SELECT | fn_GiaTaiThoiDiem |
| db_app | GRANT EXECUTE | fn_TongTienHoaDon |
| db_app | GRANT SELECT | fn_WebBaoCaoDiem |
| db_app | GRANT SELECT | fn_WebBienDong |
| db_app | GRANT SELECT | fn_WebChiNhanhTaiKhoan |
| db_app | GRANT SELECT | fn_WebChiTietChuyen |
| db_app | GRANT SELECT | fn_WebChiTietHoaDon |
| db_app | GRANT SELECT | fn_WebChuyenKho |
| db_app | GRANT SELECT | fn_WebDanhSach |
| db_app | GRANT SELECT | fn_WebDiem |
| db_app | GRANT SELECT | fn_WebDongPhieuKho |
| db_app | GRANT SELECT | fn_WebGiaGanNhat |
| db_app | GRANT SELECT | fn_WebHangBanChay |
| db_app | GRANT SELECT | fn_WebHangDangChuyen |
| db_app | GRANT SELECT | fn_WebHoaDon |
| db_app | GRANT SELECT | fn_WebNhapXuatTon |
| db_app | GRANT SELECT | fn_WebPhien |
| db_app | GRANT SELECT | fn_WebPhieuKho |
| db_app | GRANT SELECT | fn_WebTonKho |
| db_app | GRANT SELECT | fn_WebUiOptions |
| db_app | GRANT VIEW DEFINITION | HOA_DON |
| db_app | GRANT EXECUTE | sp_KiemDemChuyen |
| db_app | GRANT EXECUTE | sp_NhanChuyen |
| db_app | GRANT EXECUTE | sp_TaoHoaDon |
| db_app | GRANT EXECUTE | sp_TaoPhieuChuyen |
| db_app | GRANT EXECUTE | sp_TaoPhieuNhap |
| db_app | GRANT EXECUTE | sp_TaoPhieuXuat |
| db_app | GRANT EXECUTE | sp_ThanhToanHoaDon |
| db_app | GRANT EXECUTE | sp_ThemChiTietChuyen |
| db_app | GRANT EXECUTE | sp_ThemChiTietHoaDon |
| db_app | GRANT EXECUTE | sp_ThemChiTietPhieuNhap |
| db_app | GRANT EXECUTE | sp_ThemChiTietPhieuXuat |
| db_app | GRANT EXECUTE | sp_TimTaiKhoanDangNhap |
| db_app | GRANT EXECUTE | sp_WebDoiMatKhau |
| db_app | GRANT EXECUTE | sp_WebLuuDanhSach |
| db_app | GRANT EXECUTE | sp_WebSuaDongChuyen |
| db_app | GRANT EXECUTE | sp_WebSuaSoLuongNhapXuat |
| db_app | GRANT EXECUTE | sp_WebThemDongChuyen |
| db_app | GRANT EXECUTE | sp_XacNhanPhieuNhap |
| db_app | GRANT EXECUTE | sp_XacNhanPhieuXuat |
| db_app | GRANT EXECUTE | sp_XuatChuyen |
| db_app | GRANT EXECUTE | sp_XuLyChenhLechChuyen |
| db_app | GRANT SELECT | vw_DanhMucCongKhai |
| db_app | GRANT SELECT | vw_DoanhThuNgay |
| db_app | GRANT SELECT | vw_TonKho |
| db_readonly | GRANT SELECT | vw_DanhMucCongKhai |
