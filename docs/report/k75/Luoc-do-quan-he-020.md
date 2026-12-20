> Mốc trước 021. Xem [nâng cấp](Migration-021.md) và [lược đồ hiện hành](Luoc-do-quan-he-021.md).

# Phiếu đối chiếu lược đồ quan hệ · Retail Core 020

**Chưa có xác nhận của sinh viên.** Đây là bản trích cấu trúc vật lý để kiểm tra bài tự làm. Đánh dấu từng bảng sau khi đối chiếu thuộc tính, thứ tự khóa, lực lượng và quy tắc nghiệp vụ. Ghi chênh lệch kèm căn cứ trước khi kết luận.

Nguồn gồm [catalog dbo](01-current-schema.md), [từ điển](04-data-dictionary.csv), [đối chiếu FK](ERD-020.md) và [sơ đồ tái dựng](DBeaver/00-Tong-the.erd). Metadata lưu từ SQL Server 020 cung cấp kiểu và NULL của 145 cột, tên và hai bảng đầu cuối của 39 FK. Chi tiết cột khóa và bộ lọc lấy từ catalog demo.

| Phạm vi | Bảng | Cột | PK | FK | UNIQUE | Index duy nhất có lọc |
|---|---:|---:|---:|---:|---:|---:|
| Nghiệp vụ | 21 | 126 | 21 | 38 | 10 | 4 |
| Kỹ thuật kiểm toán trong ERD | 1 | 9 | 1 | 1 | 0 | 0 |
| Lịch sử Temporal trong ERD | 1 | 10 | 0 | 0 | 0 | 0 |
| Tổng ERD | 23 | 145 | 22 | 39 | 10 | 4 |
| Kỹ thuật triển khai ngoài ERD | 1 | 2 | 1 | 0 | 0 | 0 |
| Tổng catalog dbo | 24 | 147 | 23 | 39 | 10 | 4 |

Thuộc tính theo thứ tự column_id. Một cặp trong cùng dấu ngoặc là một khóa ghép. UNIQUE được đếm tách khỏi PK và chỉ mục duy nhất có lọc. FK dùng NO ACTION khi cập nhật hoặc xóa khóa cha. Dấu — nghĩa là không có ràng buộc loại đó.

## Nghiệp vụ

### BIEN_DONG_KHO · 10 cột

`BIEN_DONG_KHO(MaBienDong, MaKho, MaHangHoa, LoaiBienDong, SoLuongBienDong, ThoiGianBienDong, MaChiTietNhap, MaChiTietXuat, MaChiTietChuyen, MaChiTietHoaDon)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaBienDong` | bigint | Không |
| `MaKho` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `LoaiBienDong` | varchar(30) | Không |
| `SoLuongBienDong` | int | Không |
| `ThoiGianBienDong` | datetimeoffset(7) | Không |
| `MaChiTietNhap` | bigint | Có |
| `MaChiTietXuat` | bigint | Có |
| `MaChiTietChuyen` | bigint | Có |
| `MaChiTietHoaDon` | bigint | Có |

- PK · `PK_BIEN_DONG_KHO` `(MaBienDong)`
- UNIQUE · —
- Index duy nhất có lọc · `UX_BDK_BAN` `(MaChiTietHoaDon)` khi `([MaChiTietHoaDon] IS NOT NULL)`
- Index duy nhất có lọc · `UX_BDK_CHUYEN` `(MaChiTietChuyen, LoaiBienDong)` khi `([MaChiTietChuyen] IS NOT NULL)`
- Index duy nhất có lọc · `UX_BDK_NHAP` `(MaChiTietNhap)` khi `([MaChiTietNhap] IS NOT NULL)`
- Index duy nhất có lọc · `UX_BDK_XUAT` `(MaChiTietXuat)` khi `([MaChiTietXuat] IS NOT NULL)`
- FK · `FK_BDK_BAN` `(MaChiTietHoaDon)` → `CHI_TIET_HOA_DON(MaChiTietHoaDon)`
- FK · `FK_BDK_CHUYEN` `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)`
- FK · `FK_BDK_NHAP` `(MaChiTietNhap)` → `CHI_TIET_PHIEU_NHAP(MaChiTietNhap)`
- FK · `FK_BDK_TONKHO` `(MaKho, MaHangHoa)` → `TON_KHO(MaKho, MaHangHoa)`
- FK · `FK_BDK_XUAT` `(MaChiTietXuat)` → `CHI_TIET_PHIEU_XUAT(MaChiTietXuat)`
- FK_BDK_TONKHO kiểm tra đồng thời kho và hàng. Chỉ mục chuyển kho giới hạn theo cả dòng chuyển và loại biến động khi có mã dòng chuyển.

- [ ] Sinh viên đã đối chiếu bảng `BIEN_DONG_KHO`. Nhận xét hoặc sai khác …

### CHENH_LECH_CHUYEN_KHO · 8 cột

`CHENH_LECH_CHUYEN_KHO(MaChenhLech, MaChiTietChuyen, SoLuongKiemDem, SoLuongThatThoat, LyDoChenhLech, MaNVXuLy, ThoiGianXuLy, TrangThaiXuLy)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChenhLech` | bigint | Không |
| `MaChiTietChuyen` | bigint | Không |
| `SoLuongKiemDem` | int | Không |
| `SoLuongThatThoat` | int | Không |
| `LyDoChenhLech` | nvarchar(500) | Có |
| `MaNVXuLy` | varchar(32) | Có |
| `ThoiGianXuLy` | datetimeoffset(7) | Có |
| `TrangThaiXuLy` | varchar(20) | Không |

- PK · `PK_CHENH_LECH_CHUYEN_KHO` `(MaChenhLech)`
- UNIQUE · `UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen` `(MaChiTietChuyen)`
- FK · `FK_CLCK_CHITIET` `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)`
- FK · `FK_CLCK_NHANVIEN` `(MaNVXuLy)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `CHENH_LECH_CHUYEN_KHO`. Nhận xét hoặc sai khác …

### CHI_NHANH · 5 cột

`CHI_NHANH(MaChiNhanh, TenChiNhanh, DiaChi, SoDienThoai, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChiNhanh` | varchar(32) | Không |
| `TenChiNhanh` | nvarchar(150) | Không |
| `DiaChi` | nvarchar(255) | Không |
| `SoDienThoai` | varchar(32) | Không |
| `TrangThai` | bit | Không |

- PK · `PK_CHI_NHANH` `(MaChiNhanh)`
- UNIQUE · —
- FK · —

- [ ] Sinh viên đã đối chiếu bảng `CHI_NHANH`. Nhận xét hoặc sai khác …

### CHI_TIET_CHUYEN_KHO · 6 cột

`CHI_TIET_CHUYEN_KHO(MaChiTietChuyen, MaPhieuChuyen, MaHangHoa, SoLuongYeuCau, SoLuongThucGui, SoLuongThucNhan)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChiTietChuyen` | bigint | Không |
| `MaPhieuChuyen` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `SoLuongYeuCau` | int | Không |
| `SoLuongThucGui` | int | Có |
| `SoLuongThucNhan` | int | Có |

- PK · `PK_CHI_TIET_CHUYEN_KHO` `(MaChiTietChuyen)`
- UNIQUE · `UQ_CTCK_HANGHOA` `(MaPhieuChuyen, MaHangHoa)`
- FK · `FK_CTCK_HANGHOA` `(MaHangHoa)` → `HANG_HOA(MaHangHoa)`
- FK · `FK_CTCK_PHIEUCHUYEN` `(MaPhieuChuyen)` → `PHIEU_CHUYEN_KHO(MaPhieuChuyen)`

- [ ] Sinh viên đã đối chiếu bảng `CHI_TIET_CHUYEN_KHO`. Nhận xét hoặc sai khác …

### CHI_TIET_HOA_DON · 5 cột

`CHI_TIET_HOA_DON(MaChiTietHoaDon, MaHoaDon, MaHangHoa, SoLuongBan, DonGiaBan)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChiTietHoaDon` | bigint | Không |
| `MaHoaDon` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `SoLuongBan` | int | Không |
| `DonGiaBan` | decimal(18,0) | Không |

- PK · `PK_CHI_TIET_HOA_DON` `(MaChiTietHoaDon)`
- UNIQUE · `UQ_CTHD_HANGHOA` `(MaHoaDon, MaHangHoa)`
- FK · `FK_CTHD_HANGHOA` `(MaHangHoa)` → `HANG_HOA(MaHangHoa)`
- FK · `FK_CTHD_HOADON` `(MaHoaDon)` → `HOA_DON(MaHoaDon)`

- [ ] Sinh viên đã đối chiếu bảng `CHI_TIET_HOA_DON`. Nhận xét hoặc sai khác …

### CHI_TIET_PHIEU_NHAP · 5 cột

`CHI_TIET_PHIEU_NHAP(MaChiTietNhap, MaPhieuNhap, MaHangHoa, SoLuongNhap, GiaNhap)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChiTietNhap` | bigint | Không |
| `MaPhieuNhap` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `SoLuongNhap` | int | Không |
| `GiaNhap` | decimal(18,0) | Không |

- PK · `PK_CHI_TIET_PHIEU_NHAP` `(MaChiTietNhap)`
- UNIQUE · —
- FK · `FK_CTPN_HANGHOA` `(MaHangHoa)` → `HANG_HOA(MaHangHoa)`
- FK · `FK_CTPN_PHIEUNHAP` `(MaPhieuNhap)` → `PHIEU_NHAP(MaPhieuNhap)`

- [ ] Sinh viên đã đối chiếu bảng `CHI_TIET_PHIEU_NHAP`. Nhận xét hoặc sai khác …

### CHI_TIET_PHIEU_XUAT · 4 cột

`CHI_TIET_PHIEU_XUAT(MaChiTietXuat, MaPhieuXuat, MaHangHoa, SoLuongXuat)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaChiTietXuat` | bigint | Không |
| `MaPhieuXuat` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `SoLuongXuat` | int | Không |

- PK · `PK_CHI_TIET_PHIEU_XUAT` `(MaChiTietXuat)`
- UNIQUE · `UQ_CTPX_HANGHOA` `(MaPhieuXuat, MaHangHoa)`
- FK · `FK_CTPX_HANGHOA` `(MaHangHoa)` → `HANG_HOA(MaHangHoa)`
- FK · `FK_CTPX_PHIEUXUAT` `(MaPhieuXuat)` → `PHIEU_XUAT(MaPhieuXuat)`

- [ ] Sinh viên đã đối chiếu bảng `CHI_TIET_PHIEU_XUAT`. Nhận xét hoặc sai khác …

### DANH_MUC · 4 cột

`DANH_MUC(MaDanhMuc, TenDanhMuc, MoTa, MaDanhMucCha)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaDanhMuc` | varchar(32) | Không |
| `TenDanhMuc` | nvarchar(150) | Không |
| `MoTa` | nvarchar(500) | Có |
| `MaDanhMucCha` | varchar(32) | Có |

- PK · `PK_DANH_MUC` `(MaDanhMuc)`
- UNIQUE · —
- FK · `FK_DANHMUC_CHA` `(MaDanhMucCha)` → `DANH_MUC(MaDanhMuc)`

- [ ] Sinh viên đã đối chiếu bảng `DANH_MUC`. Nhận xét hoặc sai khác …

### HANG_HOA · 10 cột

`HANG_HOA(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach, SysStartTime, SysEndTime)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaHangHoa` | varchar(32) | Không |
| `TenHangHoa` | nvarchar(200) | Không |
| `MaDanhMuc` | varchar(32) | Không |
| `DonViTinh` | nvarchar(50) | Không |
| `GiaBan` | decimal(18,0) | Không |
| `LoaiQuanLyHSD` | varchar(20) | Không |
| `TrangThai` | bit | Không |
| `MaVach` | varchar(64) | Có |
| `SysStartTime` | datetime2(7) | Không |
| `SysEndTime` | datetime2(7) | Không |

- PK · `PK_HANG_HOA` `(MaHangHoa)`
- UNIQUE · —
- FK · `FK_HANGHOA_DANHMUC` `(MaDanhMuc)` → `DANH_MUC(MaDanhMuc)`

- [ ] Sinh viên đã đối chiếu bảng `HANG_HOA`. Nhận xét hoặc sai khác …

### HOA_DON · 7 cột

`HOA_DON(MaHoaDon, MaChiNhanh, MaNhanVien, MaKhachHang, ThoiGianLap, ThoiGianHoanTat, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaHoaDon` | varchar(32) | Không |
| `MaChiNhanh` | varchar(32) | Không |
| `MaNhanVien` | varchar(32) | Không |
| `MaKhachHang` | varchar(32) | Có |
| `ThoiGianLap` | datetimeoffset(7) | Không |
| `ThoiGianHoanTat` | datetimeoffset(7) | Có |
| `TrangThai` | varchar(20) | Không |

- PK · `PK_HOA_DON` `(MaHoaDon)`
- UNIQUE · —
- FK · `FK_HD_CHINHANH` `(MaChiNhanh)` → `CHI_NHANH(MaChiNhanh)`
- FK · `FK_HD_KHACHHANG` `(MaKhachHang)` → `KHACH_HANG(MaKhachHang)`
- FK · `FK_HD_NHANVIEN` `(MaNhanVien)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `HOA_DON`. Nhận xét hoặc sai khác …

### KHACH_HANG · 5 cột

`KHACH_HANG(MaKhachHang, HoTen, SoDienThoai, NgayDangKy, SoDiemHienCo)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaKhachHang` | varchar(32) | Không |
| `HoTen` | nvarchar(150) | Không |
| `SoDienThoai` | varchar(32) | Không |
| `NgayDangKy` | date | Không |
| `SoDiemHienCo` | int | Không |

- PK · `PK_KHACH_HANG` `(MaKhachHang)`
- UNIQUE · `UQ_KHACH_HANG_SoDienThoai` `(SoDienThoai)`
- FK · —

- [ ] Sinh viên đã đối chiếu bảng `KHACH_HANG`. Nhận xét hoặc sai khác …

### KHO_HANG · 4 cột

`KHO_HANG(MaKho, MaChiNhanh, TenKho, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaKho` | varchar(32) | Không |
| `MaChiNhanh` | varchar(32) | Không |
| `TenKho` | nvarchar(150) | Không |
| `TrangThai` | bit | Không |

- PK · `PK_KHO_HANG` `(MaKho)`
- UNIQUE · `UQ_KHO_HANG_MaChiNhanh` `(MaChiNhanh)`
- FK · `FK_KHO_CHINHANH` `(MaChiNhanh)` → `CHI_NHANH(MaChiNhanh)`

- [ ] Sinh viên đã đối chiếu bảng `KHO_HANG`. Nhận xét hoặc sai khác …

### LICH_SU_DIEM · 6 cột

`LICH_SU_DIEM(MaLichSuDiem, MaKhachHang, MaHoaDon, LoaiBienDong, SoDiemThayDoi, ThoiGianBienDong)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaLichSuDiem` | bigint | Không |
| `MaKhachHang` | varchar(32) | Không |
| `MaHoaDon` | varchar(32) | Không |
| `LoaiBienDong` | varchar(20) | Không |
| `SoDiemThayDoi` | int | Không |
| `ThoiGianBienDong` | datetimeoffset(7) | Không |

- PK · `PK_LICH_SU_DIEM` `(MaLichSuDiem)`
- UNIQUE · `UQ_LICH_SU_DIEM_MaHoaDon` `(MaHoaDon)`
- FK · `FK_LSD_HOADON` `(MaHoaDon)` → `HOA_DON(MaHoaDon)`
- FK · `FK_LSD_KHACHHANG` `(MaKhachHang)` → `KHACH_HANG(MaKhachHang)`

- [ ] Sinh viên đã đối chiếu bảng `LICH_SU_DIEM`. Nhận xét hoặc sai khác …

### NHA_CUNG_CAP · 5 cột

`NHA_CUNG_CAP(MaNhaCungCap, TenNhaCungCap, DiaChi, SoDienThoai, NguoiLienHe)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaNhaCungCap` | varchar(32) | Không |
| `TenNhaCungCap` | nvarchar(200) | Không |
| `DiaChi` | nvarchar(255) | Không |
| `SoDienThoai` | varchar(32) | Không |
| `NguoiLienHe` | nvarchar(150) | Có |

- PK · `PK_NHA_CUNG_CAP` `(MaNhaCungCap)`
- UNIQUE · —
- FK · —

- [ ] Sinh viên đã đối chiếu bảng `NHA_CUNG_CAP`. Nhận xét hoặc sai khác …

### PHIEU_CHUYEN_KHO · 10 cột

`PHIEU_CHUYEN_KHO(MaPhieuChuyen, MaKhoNguon, MaKhoDich, MaNVLap, MaNVXuat, MaNVNhan, ThoiGianLap, ThoiGianXuat, ThoiGianNhan, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaPhieuChuyen` | varchar(32) | Không |
| `MaKhoNguon` | varchar(32) | Không |
| `MaKhoDich` | varchar(32) | Không |
| `MaNVLap` | varchar(32) | Không |
| `MaNVXuat` | varchar(32) | Có |
| `MaNVNhan` | varchar(32) | Có |
| `ThoiGianLap` | datetimeoffset(7) | Không |
| `ThoiGianXuat` | datetimeoffset(7) | Có |
| `ThoiGianNhan` | datetimeoffset(7) | Có |
| `TrangThai` | varchar(20) | Không |

- PK · `PK_PHIEU_CHUYEN_KHO` `(MaPhieuChuyen)`
- UNIQUE · —
- FK · `FK_PCK_KHODICH` `(MaKhoDich)` → `KHO_HANG(MaKho)`
- FK · `FK_PCK_KHONGUON` `(MaKhoNguon)` → `KHO_HANG(MaKho)`
- FK · `FK_PCK_NVLAP` `(MaNVLap)` → `TAI_KHOAN(MaNhanVien)`
- FK · `FK_PCK_NVNHAN` `(MaNVNhan)` → `TAI_KHOAN(MaNhanVien)`
- FK · `FK_PCK_NVXUAT` `(MaNVXuat)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `PHIEU_CHUYEN_KHO`. Nhận xét hoặc sai khác …

### PHIEU_NHAP · 7 cột

`PHIEU_NHAP(MaPhieuNhap, MaKho, MaNhaCungCap, MaNhanVien, ThoiGianLap, ThoiGianXacNhan, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaPhieuNhap` | varchar(32) | Không |
| `MaKho` | varchar(32) | Không |
| `MaNhaCungCap` | varchar(32) | Không |
| `MaNhanVien` | varchar(32) | Không |
| `ThoiGianLap` | datetimeoffset(7) | Không |
| `ThoiGianXacNhan` | datetimeoffset(7) | Có |
| `TrangThai` | varchar(20) | Không |

- PK · `PK_PHIEU_NHAP` `(MaPhieuNhap)`
- UNIQUE · —
- FK · `FK_PN_KHO` `(MaKho)` → `KHO_HANG(MaKho)`
- FK · `FK_PN_NCC` `(MaNhaCungCap)` → `NHA_CUNG_CAP(MaNhaCungCap)`
- FK · `FK_PN_NV` `(MaNhanVien)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `PHIEU_NHAP`. Nhận xét hoặc sai khác …

### PHIEU_XUAT · 7 cột

`PHIEU_XUAT(MaPhieuXuat, MaKho, MaNhanVien, ThoiGianLap, ThoiGianXacNhan, LyDoXuat, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaPhieuXuat` | varchar(32) | Không |
| `MaKho` | varchar(32) | Không |
| `MaNhanVien` | varchar(32) | Không |
| `ThoiGianLap` | datetimeoffset(7) | Không |
| `ThoiGianXacNhan` | datetimeoffset(7) | Có |
| `LyDoXuat` | nvarchar(255) | Không |
| `TrangThai` | varchar(20) | Không |

- PK · `PK_PHIEU_XUAT` `(MaPhieuXuat)`
- UNIQUE · —
- FK · `FK_PX_KHO` `(MaKho)` → `KHO_HANG(MaKho)`
- FK · `FK_PX_NV` `(MaNhanVien)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `PHIEU_XUAT`. Nhận xét hoặc sai khác …

### TAI_KHOAN · 7 cột

`TAI_KHOAN(MaNhanVien, HoTen, TenDangNhap, MatKhauHash, MaVaiTro, MaChiNhanh, TrangThai)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaNhanVien` | varchar(32) | Không |
| `HoTen` | nvarchar(150) | Không |
| `TenDangNhap` | nvarchar(100) | Không |
| `MatKhauHash` | nvarchar(255) | Không |
| `MaVaiTro` | varchar(32) | Không |
| `MaChiNhanh` | varchar(32) | Có |
| `TrangThai` | bit | Không |

- PK · `PK_TAI_KHOAN` `(MaNhanVien)`
- UNIQUE · `UQ_TAI_KHOAN_TenDangNhap` `(TenDangNhap)`
- FK · `FK_TK_CHINHANH` `(MaChiNhanh)` → `CHI_NHANH(MaChiNhanh)`
- FK · `FK_TK_VAITRO` `(MaVaiTro)` → `VAI_TRO(MaVaiTro)`

- [ ] Sinh viên đã đối chiếu bảng `TAI_KHOAN`. Nhận xét hoặc sai khác …

### THANH_TOAN · 5 cột

`THANH_TOAN(MaThanhToan, MaHoaDon, PhuongThucThanhToan, SoTienThanhToan, ThoiGianThanhToan)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaThanhToan` | bigint | Không |
| `MaHoaDon` | varchar(32) | Không |
| `PhuongThucThanhToan` | varchar(20) | Có |
| `SoTienThanhToan` | decimal(18,0) | Không |
| `ThoiGianThanhToan` | datetimeoffset(7) | Không |

- PK · `PK_THANH_TOAN` `(MaThanhToan)`
- UNIQUE · `UQ_THANH_TOAN_MaHoaDon` `(MaHoaDon)`
- FK · `FK_TT_HOADON` `(MaHoaDon)` → `HOA_DON(MaHoaDon)`

- [ ] Sinh viên đã đối chiếu bảng `THANH_TOAN`. Nhận xét hoặc sai khác …

### TON_KHO · 3 cột

`TON_KHO(MaKho, MaHangHoa, SoLuongTon)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaKho` | varchar(32) | Không |
| `MaHangHoa` | varchar(32) | Không |
| `SoLuongTon` | int | Không |

- PK · `PK_TONKHO` `(MaKho, MaHangHoa)`
- UNIQUE · —
- FK · `FK_TKHO_HANGHOA` `(MaHangHoa)` → `HANG_HOA(MaHangHoa)`
- FK · `FK_TKHO_KHO` `(MaKho)` → `KHO_HANG(MaKho)`

- [ ] Sinh viên đã đối chiếu bảng `TON_KHO`. Nhận xét hoặc sai khác …

### VAI_TRO · 3 cột

`VAI_TRO(MaVaiTro, TenVaiTro, MoTa)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaVaiTro` | varchar(32) | Không |
| `TenVaiTro` | nvarchar(100) | Không |
| `MoTa` | nvarchar(500) | Có |

- PK · `PK_VAI_TRO` `(MaVaiTro)`
- UNIQUE · `UQ_VAI_TRO_TenVaiTro` `(TenVaiTro)`
- FK · —

- [ ] Sinh viên đã đối chiếu bảng `VAI_TRO`. Nhận xét hoặc sai khác …

## Kỹ thuật kiểm toán trong ERD

### NHAT_KY_HE_THONG · 9 cột

`NHAT_KY_HE_THONG(MaNhatKy, MaNhanVien, NguonThaoTac, ThoiGianThaoTac, LoaiHanhDong, LoaiDoiTuong, MaDoiTuong, DuLieuTruoc, DuLieuSau)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaNhatKy` | bigint | Không |
| `MaNhanVien` | varchar(32) | Có |
| `NguonThaoTac` | nvarchar(30) | Không |
| `ThoiGianThaoTac` | datetimeoffset(7) | Không |
| `LoaiHanhDong` | nvarchar(100) | Không |
| `LoaiDoiTuong` | nvarchar(100) | Có |
| `MaDoiTuong` | varchar(256) | Có |
| `DuLieuTruoc` | nvarchar(max) | Có |
| `DuLieuSau` | nvarchar(max) | Có |

- PK · `PK_NHAT_KY_HE_THONG` `(MaNhatKy)`
- UNIQUE · —
- FK · `FK_NK_NHANVIEN` `(MaNhanVien)` → `TAI_KHOAN(MaNhanVien)`

- [ ] Sinh viên đã đối chiếu bảng `NHAT_KY_HE_THONG`. Nhận xét hoặc sai khác …

## Lịch sử Temporal trong ERD

### HANG_HOA_HISTORY · 10 cột

`HANG_HOA_HISTORY(MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach, SysStartTime, SysEndTime)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `MaHangHoa` | varchar(32) | Không |
| `TenHangHoa` | nvarchar(200) | Không |
| `MaDanhMuc` | varchar(32) | Không |
| `DonViTinh` | nvarchar(50) | Không |
| `GiaBan` | decimal(18,0) | Không |
| `LoaiQuanLyHSD` | varchar(20) | Không |
| `TrangThai` | bit | Không |
| `MaVach` | varchar(64) | Có |
| `SysStartTime` | datetime2(7) | Không |
| `SysEndTime` | datetime2(7) | Không |

- PK · —
- UNIQUE · —
- FK · —
- SQL Server quản lý phiên bản cũ của HANG_HOA. MaHangHoa có thể lặp qua nhiều thời kỳ. Liên kết Temporal không phải FK.

- [ ] Sinh viên đã đối chiếu bảng `HANG_HOA_HISTORY`. Nhận xét hoặc sai khác …

## Kỹ thuật triển khai ngoài ERD

### WebComposeMigration · 2 cột

`WebComposeMigration(Name, AppliedAt)`

| Thuộc tính | Kiểu SQL | NULL |
|---|---|---|
| `Name` | nvarchar(128) | Không |
| `AppliedAt` | datetime2(7) | Không |

- PK · `PK__WebCompo__737584F7A89DC7A7` `(Name)`
- UNIQUE · —
- FK · —
- Bảng Compose ghi mốc triển khai, không tham gia ERD nghiệp vụ.

- [ ] Sinh viên đã đối chiếu bảng `WebComposeMigration`. Nhận xét hoặc sai khác …

## Xác nhận cá nhân

Tệp thiết kế tự thực hiện …　Ngày đối chiếu …　Người xác nhận …

Nội dung cần hỏi giảng viên …
