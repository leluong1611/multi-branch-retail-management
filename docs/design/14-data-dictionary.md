# Từ điển dữ liệu PostgreSQL 17 — bản dự thảo

> Tài liệu Core hiện hành · [ERD Retail Core](Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

Kiểm kê **35 bảng và 218 cột hiện có** từ [ERD](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio). Dấu **†** đánh dấu dữ liệu giữ có chủ đích hoặc còn cần kiểm chứng phụ thuộc và điều kiện triển khai. Tên và cấu trúc phản ánh sơ đồ hiện tại. Kiểu, miền giá trị, giá trị mặc định và tính bắt buộc chưa được SRS ấn định là đề xuất. Ví dụ đều giả lập, minh họa từng cột.

Căn cứ [SRS v1.0](../requirements/SRS-v1.0.md), [DR](../requirements/11-data-requirements.md), [BR](../requirements/10-business-rules.md), [DEC](../requirements/00-decisions.md), [PER](../requirements/12-permission-matrix.md) và các báo cáo [đối soát](09-reconciliation-resolution-proposal.md), [giao dịch](10-transaction-concurrency-design-review.md), [truy vết tồn](11-inventory-traceability-design-review.md), [chuyển kho](12-transfer-discrepancy-design-review.md), [bán và trả](13-sales-return-security-design-review.md).

- **FK** · Mọi FK liệt kê áp dụng **ON DELETE RESTRICT, ON UPDATE RESTRICT**. Giữ khóa đã tham chiếu và lịch sử đã phát sinh. Nghiệp vụ nháp nếu được phép xóa phải kiểm điều kiện và thao tác trong giao dịch.
- **DEFAULT** · Dấu “—” nghĩa là chưa đề xuất giá trị mặc định. Mốc xác nhận ghi khi nghiệp vụ thành công. Đề xuất cấp định danh cho mã kỹ thuật, UUID yêu cầu do ứng dụng cấp trước thao tác tiền. Các ví dụ trạng thái là ý nghĩa nghiệp vụ, mã lưu cuối cần thống nhất.
- **Đơn vị** · Tiền theo đồng, số lượng và điểm dùng số nguyên. Mốc nghiệp vụ có múi giờ. Hạn sử dụng là ngày theo múi giờ nghiệp vụ.

## Trang 1 · Dữ liệu nền

Kiểm đúng một kho mỗi chi nhánh, chống chu trình danh mục và kiểm hạn theo loại hàng. Không xóa vật lý dữ liệu đã phát sinh nghiệp vụ (BR-05).

### CHI_NHANH

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiNhanh` | `varchar(32)` | Mã chi nhánh | PK | NOT NULL | — | — | `CN01` |
| `TenChiNhanh` | `text` | Tên chi nhánh | — | NOT NULL | — | — | `Tên mẫu` |
| `DiaChi` | `text` | Địa chỉ liên hệ | — | NOT NULL | — | — | `Địa chỉ giả lập A` |
| `SoDienThoai` | `varchar(32)` | Chuỗi điện thoại, giữ số 0 đầu | — | NOT NULL | — | — | `0900000001` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

### KHO_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaKho` | `varchar(32)` | Mã kho | PK | NOT NULL | — | — | `K01` |
| `MaChiNhanh` | `varchar(32)` | Mã chi nhánh | FK, UNIQUE | NOT NULL | — | — | `CN01` |
| `TenKho` | `text` | Tên kho | — | NOT NULL | — | — | `Tên mẫu` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaChiNhanh)` → `CHI_NHANH.(MaChiNhanh)`. Chính sách xóa/cập nhật RESTRICT.

### DANH_MUC

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaDanhMuc` | `varchar(32)` | Mã danh mục | PK | NOT NULL | — | — | `DM01` |
| `TenDanhMuc` | `text` | Tên danh mục | — | NOT NULL | — | — | `Tên mẫu` |
| `MoTa` | `text` | Mô tả bổ sung | — | NULL | — | — | `Mô tả mẫu` |
| `MaDanhMucCha` | `varchar(32)` | Mã danh mục cha | FK | NULL | — | Cấm tự trỏ và chu trình | `DM01` |

**Đích FK** · `(MaDanhMucCha)` → `DANH_MUC.(MaDanhMuc)`. Chính sách xóa/cập nhật RESTRICT.

### HANG_HOA

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | PK | NOT NULL | — | — | `HH01` |
| `TenHangHoa` | `text` | Tên hàng hóa | — | NOT NULL | — | — | `Tên mẫu` |
| `MaDanhMuc` | `varchar(32)` | Mã danh mục | FK | NOT NULL | — | — | `DM01` |
| `DonViTinh` | `text` | Đơn vị cố định của mặt hàng | — | NOT NULL | — | — | `chai` |
| `GiaBan` | `numeric(18,0)` | Giá bán hiện hành toàn chuỗi | — | NOT NULL | — | Không âm | `25000` |
| `LoaiQuanLyHSD` | `text` | Chế độ quản lý hạn sử dụng | — | NOT NULL | — | Có HSD hoặc không HSD | `CO_HSD` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |
| `MaVach` | `varchar(64)` | Mã vạch tùy chọn, giữ số 0 đầu | — | NULL | — | Chưa áp UNIQUE | `0000000000123` |

**Đích FK** · `(MaDanhMuc)` → `DANH_MUC.(MaDanhMuc)`. Chính sách xóa/cập nhật RESTRICT.

### LO_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaLo` | `varchar(32)` | Mã lô | PK | NOT NULL | — | — | `L01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | PK, FK | NOT NULL | — | — | `HH01` |
| `HanSuDung` | `date` | Ngày hết hạn của lô | — | NULL | — | NULL chỉ khi không quản lý HSD | `2027-01-31` |

**Đích FK** · `(MaHangHoa)` → `HANG_HOA.(MaHangHoa)`. Chính sách xóa/cập nhật RESTRICT.

### NHA_CUNG_CAP

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaNhaCungCap` | `varchar(32)` | Mã nhà cung cấp | PK | NOT NULL | — | — | `NCC01` |
| `TenNhaCungCap` | `text` | Tên nhà cung cấp | — | NOT NULL | — | — | `Tên mẫu` |
| `DiaChi` | `text` | Địa chỉ liên hệ | — | NOT NULL | — | — | `Địa chỉ giả lập A` |
| `SoDienThoai` | `varchar(32)` | Chuỗi điện thoại, giữ số 0 đầu | — | NOT NULL | — | — | `0900000001` |
| `NguoiLienHe` | `text` | Người liên hệ nhà cung cấp | — | NULL | — | — | `Liên hệ mẫu` |

## Trang 2 · Nhập, xuất và tồn kho

Kiểm đủ dòng/phân bổ khi xác nhận, mốc sau lúc lập, lượng dương và tồn không âm. TON_KHO có đúng một nguồn đủ thành phần, cùng kho/hàng/lô và đã xác nhận. BIEN_DONG_KHO ghi tăng theo nguồn lần nhận, ghi giảm theo đúng một cặp phân bổ tùy loại; ba FK giảm dùng MATCH SIMPLE vì dùng chung MaLanNhan NOT NULL. Ghi biến động và tồn trong cùng transaction.

### PHIEU_NHAP

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaPhieuNhap` | `varchar(32)` | Mã phiếu nhập | PK | NOT NULL | — | — | `PN01` |
| `MaKho` | `varchar(32)` | Mã kho | FK | NOT NULL | — | — | `K01` |
| `MaNhaCungCap` | `varchar(32)` | Mã nhà cung cấp | FK | NOT NULL | — | — | `NCC01` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `ThoiGianLap` | `timestamptz` | Thời điểm lập | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianXacNhan` | `timestamptz` | Thời điểm xác nhận | — | NULL | — | Từ mốc lập trở đi khi xác nhận | `2026-12-01 09:00+07` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaKho)` → `KHO_HANG.(MaKho)`, `(MaNhaCungCap)` → `NHA_CUNG_CAP.(MaNhaCungCap)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

### PHIEU_XUAT

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaPhieuXuat` | `varchar(32)` | Mã phiếu xuất | PK | NOT NULL | — | — | `PX01` |
| `MaKho` | `varchar(32)` | Mã kho | FK | NOT NULL | — | — | `K01` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `ThoiGianLap` | `timestamptz` | Thời điểm lập | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianXacNhan` | `timestamptz` | Thời điểm xác nhận | — | NULL | — | Từ mốc lập trở đi khi xác nhận | `2026-12-01 09:00+07` |
| `LyDoXuat` | `text` | Lý do xuất kho | — | NOT NULL | — | Không rỗng | `hủy hàng hết hạn` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaKho)` → `KHO_HANG.(MaKho)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

### TON_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaLanNhan` | `bigint` | Mã lần nhận | PK | NOT NULL | — | — | `401` |
| `MaKho` | `varchar(32)` | Mã kho | FK | NOT NULL | — | — | `K01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | FK ghép | NOT NULL | — | — | `HH01` |
| `MaLo` | `varchar(32)` | Mã lô | FK ghép | NOT NULL | — | — | `L01` |
| `ThoiGianNhan` | `timestamptz` | Thời điểm nhận | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `SoLuongNhan` | `integer` | Số lượng nhận | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `SoLuongTon` † | `integer` | Số lượng tồn hiện hành | — | NOT NULL | — | Không âm | `5` |
| `MaChiTietNhap` | `bigint` | Mã dòng nhập | FK, UNIQUE | NULL | — | — | `101` |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | FK, UNIQUE | NULL | — | — | `301` |
| `MaChiTietTra` | `bigint` | Mã dòng trả | FK ghép | NULL | — | — | `1301` |
| `MaLanNhanGoc` | `bigint` | Mã lần nhận gốc | FK ghép | NULL | — | — | `401` |

**Đích FK** · `(MaKho)` → `KHO_HANG.(MaKho)`, `(MaChiTietNhap)` → `CHI_TIET_PHIEU_NHAP.(MaChiTietNhap)`, `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO.(MaChiTietChuyen)`, `(MaHangHoa,MaLo)` → `LO_HANG.(MaHangHoa,MaLo)`, `(MaChiTietTra,MaLanNhanGoc)` → `PHAN_BO_TRA_HANG.(MaChiTietTra,MaLanNhanGoc)`. Chính sách xóa/cập nhật RESTRICT.

UNIQUE riêng theo MaChiTietNhap, MaChiTietChuyen và cặp (MaChiTietTra, MaLanNhanGoc) khi cặp có giá trị.

### CHI_TIET_PHIEU_NHAP

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietNhap` | `bigint` | Mã dòng nhập | PK | NOT NULL | — | — | `101` |
| `MaPhieuNhap` | `varchar(32)` | Mã phiếu nhập | FK | NOT NULL | — | — | `PN01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | FK ghép | NOT NULL | — | — | `HH01` |
| `MaLo` | `varchar(32)` | Mã lô | FK ghép | NOT NULL | — | — | `L01` |
| `SoLuongNhap` | `integer` | Số lượng nhập | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `GiaNhap` | `numeric(18,0)` | Giá mua lịch sử tại lần nhập | — | NOT NULL | — | Không âm | `18000` |

**Đích FK** · `(MaPhieuNhap)` → `PHIEU_NHAP.(MaPhieuNhap)`, `(MaHangHoa,MaLo)` → `LO_HANG.(MaHangHoa,MaLo)`. Chính sách xóa/cập nhật RESTRICT.

### CHI_TIET_PHIEU_XUAT

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietXuat` | `bigint` | Mã dòng xuất | PK | NOT NULL | — | — | `201` |
| `MaPhieuXuat` | `varchar(32)` | Mã phiếu xuất | FK | NOT NULL | — | — | `PX01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | FK ghép | NOT NULL | — | — | `HH01` |
| `MaLo` | `varchar(32)` | Mã lô | FK ghép | NOT NULL | — | — | `L01` |
| `SoLuongXuat` | `integer` | Số lượng xuất | — | NOT NULL | — | Lớn hơn 0 | `5` |

**Đích FK** · `(MaPhieuXuat)` → `PHIEU_XUAT.(MaPhieuXuat)`, `(MaHangHoa,MaLo)` → `LO_HANG.(MaHangHoa,MaLo)`. Chính sách xóa/cập nhật RESTRICT.

### DINH_MUC_TON_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiNhanh` | `varchar(32)` | Mã chi nhánh | PK, FK | NOT NULL | — | — | `CN01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | PK, FK | NOT NULL | — | — | `HH01` |
| `SoLuongTonToiThieu` | `integer` | Số lượng tồn tối thiểu | — | NOT NULL | — | Không âm | `5` |

**Đích FK** · `(MaChiNhanh)` → `CHI_NHANH.(MaChiNhanh)`, `(MaHangHoa)` → `HANG_HOA.(MaHangHoa)`. Chính sách xóa/cập nhật RESTRICT.

### BIEN_DONG_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaBienDong` | `bigint` | Mã biến động | PK | NOT NULL | — | — | `501` |
| `MaLanNhan` | `bigint` | Mã lần nhận | FK ghép và FK riêng | NOT NULL | — | — | `401` |
| `LoaiBienDong` | `text` | Loại hiệu ứng kho hoặc điểm theo bảng | — | NOT NULL | — | — | `XUAT_BAN` |
| `SoLuongBienDong` | `integer` | Số lượng biến động | — | NOT NULL | — | Khác 0, dấu theo chiều tăng/giảm | `-2` |
| `ThoiGianBienDong` | `timestamptz` | Thời điểm biến động | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `MaChiTietXuat` | `bigint` | Mã dòng xuất | FK ghép | NULL | — | — | `201` |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | FK ghép | NULL | — | — | `301` |
| `MaChiTietHoaDon` | `bigint` | Mã dòng hóa đơn | FK ghép | NULL | — | — | `901` |

**Đích FK** · `(MaLanNhan)` → `TON_KHO.(MaLanNhan)`, `(MaChiTietXuat,MaLanNhan)` → `PHAN_BO_XUAT_KHO.(MaChiTietXuat,MaLanNhan)`, `(MaChiTietChuyen,MaLanNhan)` → `PHAN_BO_CHUYEN_KHO.(MaChiTietChuyen,MaLanNhan)`, `(MaChiTietHoaDon,MaLanNhan)` → `PHAN_BO_BAN_HANG.(MaChiTietHoaDon,MaLanNhan)`. Chính sách xóa/cập nhật RESTRICT.

Duy nhất một hiệu ứng tăng theo lần nhận và một hiệu ứng giảm theo phân bổ tương ứng.

### PHAN_BO_XUAT_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietXuat` | `bigint` | Mã dòng xuất | PK, FK | NOT NULL | — | — | `201` |
| `MaLanNhan` | `bigint` | Mã lần nhận | PK, FK | NOT NULL | — | — | `401` |
| `SoLuongPhanBo` | `integer` | Số lượng phân bổ | — | NOT NULL | — | Lớn hơn 0 | `5` |

**Đích FK** · `(MaChiTietXuat)` → `CHI_TIET_PHIEU_XUAT.(MaChiTietXuat)`, `(MaLanNhan)` → `TON_KHO.(MaLanNhan)`. Chính sách xóa/cập nhật RESTRICT.

## Trang 3 · Chuyển kho

Kho nguồn và đích khác nhau. Chỉ trừ khi xuất, chỉ tăng khi hoàn tất nhận. Kiểm FEFO/FIFO trước xác nhận; giữ nguyên lô/thực gửi và lịch sử sau xuất. Lần đếm chốt thuộc đúng dòng. Khi xử lý thiếu, thực nhận + thất thoát = thực gửi. Thừa thì chờ đối soát; không quy thất thoát vào từng nguồn nếu thiếu bằng chứng.

### PHIEU_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaPhieuChuyen` | `varchar(32)` | Mã phiếu chuyển | PK | NOT NULL | — | — | `PC01` |
| `MaKhoNguon` | `varchar(32)` | Mã kho nguồn | FK | NOT NULL | — | — | `K01` |
| `MaKhoDich` | `varchar(32)` | Mã kho đích | FK | NOT NULL | — | — | `K01` |
| `MaNVLap` | `varchar(32)` | Nhân viên lập phiếu | FK | NOT NULL | — | — | `NV01` |
| `MaNVXuat` | `varchar(32)` | Nhân viên xác nhận xuất chuyển | FK | NULL | — | — | `NV02` |
| `MaNVNhan` | `varchar(32)` | Nhân viên xác nhận nhận ở đích | FK | NULL | — | — | `NV03` |
| `ThoiGianLap` | `timestamptz` | Thời điểm lập | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianXuat` | `timestamptz` | Thời điểm xuất | — | NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianNhan` | `timestamptz` | Thời điểm nhận | — | NULL | — | — | `2026-12-01 09:00+07` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaKhoNguon)` → `KHO_HANG.(MaKho)`, `(MaKhoDich)` → `KHO_HANG.(MaKho)`, `(MaNVLap)` → `TAI_KHOAN.(MaNhanVien)`, `(MaNVXuat)` → `TAI_KHOAN.(MaNhanVien)`, `(MaNVNhan)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

### CHI_TIET_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | PK, FK ghép | NOT NULL | — | — | `301` |
| `MaPhieuChuyen` | `varchar(32)` | Mã phiếu chuyển | FK | NOT NULL | — | — | `PC01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | FK ghép | NOT NULL | — | — | `HH01` |
| `MaLo` | `varchar(32)` | Mã lô | FK ghép | NOT NULL | — | — | `L01` |
| `SoLuongYeuCau` | `integer` | Số lượng yêu cầu | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `SoLuongThucGui` | `integer` | Số lượng thực gửi | — | NULL | — | Lớn hơn 0 | `5` |
| `SoLuongThucNhan` | `integer` | Số lượng thực nhận | — | NULL | — | Không âm | `5` |
| `MaLanKiemDemChot` | `bigint` | Mã lần kiểm đếm được chọn | FK ghép | NULL | — | Đúng dòng chuyển; MATCH SIMPLE | `801` |

**Đích FK** · `(MaPhieuChuyen)` → `PHIEU_CHUYEN_KHO.(MaPhieuChuyen)`, `(MaChiTietChuyen,MaLanKiemDemChot)` → `KIEM_DEM_CHUYEN_KHO.(MaChiTietChuyen,MaLanKiemDem)`, `(MaHangHoa,MaLo)` → `LO_HANG.(MaHangHoa,MaLo)`. Chính sách xóa/cập nhật RESTRICT.

### CHENH_LECH_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChenhLech` | `bigint` | Mã chênh lệch | PK | NOT NULL | — | — | `601` |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | FK, UNIQUE | NOT NULL | — | — | `301` |
| `SoLuongThatThoat` | `integer` | Số lượng thất thoát | — | NOT NULL | — | Không âm | `5` |
| `LyDoChenhLech` | `text` | Căn cứ xử lý chênh lệch | — | NULL | — | — | `thiếu đã xác minh` |
| `MaNVXuLy` | `varchar(32)` | Người xử lý chênh lệch | FK | NULL | — | — | `NV04` |
| `ThoiGianXuLy` | `timestamptz` | Thời điểm xử lý | — | NULL | — | — | `2026-12-01 09:00+07` |
| `TrangThaiXuLy` | `text` | Trạng thái xử lý sai lệch | — | NOT NULL | — | — | `đã xử lý` |

**Đích FK** · `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO.(MaChiTietChuyen)`, `(MaNVXuLy)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

### PHAN_BO_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | PK, FK | NOT NULL | — | — | `301` |
| `MaLanNhan` | `bigint` | Mã lần nhận | PK, FK | NOT NULL | — | — | `401` |
| `SoLuongPhanBo` | `integer` | Số lượng phân bổ | — | NOT NULL | — | Lớn hơn 0 | `5` |

**Đích FK** · `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO.(MaChiTietChuyen)`, `(MaLanNhan)` → `TON_KHO.(MaLanNhan)`. Chính sách xóa/cập nhật RESTRICT.

### LICH_SU_DOI_LO_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaLanDoi` | `bigint` | Mã lần đổi lô | PK | NOT NULL | — | — | `701` |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | FK | NOT NULL | — | — | `301` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `MaHangHoa` † | `varchar(32)` | Mã hàng hóa | FK ghép | NOT NULL | — | — | `HH01` |
| `MaLoTruoc` | `varchar(32)` | Mã lô trước | FK ghép | NOT NULL | — | — | `L01` |
| `MaLoSau` | `varchar(32)` | Mã lô sau | FK ghép | NOT NULL | — | — | `L01` |
| `ThoiGianDoi` | `timestamptz` | Thời điểm đổi lô | — | NOT NULL | — | — | `2026-12-01 09:00+07` |

**Đích FK** · `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO.(MaChiTietChuyen)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`, `(MaHangHoa,MaLoTruoc)` → `LO_HANG.(MaHangHoa,MaLo)`, `(MaHangHoa,MaLoSau)` → `LO_HANG.(MaHangHoa,MaLo)`. Chính sách xóa/cập nhật RESTRICT.

### KIEM_DEM_CHUYEN_KHO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaLanKiemDem` | `bigint` | Mã lần kiểm đếm | PK | NOT NULL | — | — | `801` |
| `MaChiTietChuyen` | `bigint` | Mã dòng chuyển | FK | NOT NULL | — | — | `301` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `SoLuongKiemDem` | `integer` | Số lượng kiểm đếm | — | NOT NULL | — | Không âm | `5` |
| `ThoiGianKiemDem` | `timestamptz` | Thời điểm kiểm đếm | — | NOT NULL | — | — | `2026-12-01 09:00+07` |

**Đích FK** · `(MaChiTietChuyen)` → `CHI_TIET_CHUYEN_KHO.(MaChiTietChuyen)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

**UNIQUE** (MaChiTietChuyen, MaLanKiemDem) là UNIQUE ghép, làm đích FK của lần đếm chốt.

## Trang 4 · Bán hàng và đối soát

Hoàn tất hóa đơn, thanh toán, tồn và điểm cùng giao dịch. Giá lịch sử lấy từ chi tiết; tổng hàng và tiền giảm/phải trả là giá trị tính. Thực trả 0 có bản ghi thành công số 0, phương thức và MaDoiSoat NULL. Bằng chứng giao tiền ghi riêng, xác minh tiền thực và trạng thái commit trước khi thử lại.

### HOA_DON

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaHoaDon` | `varchar(32)` | Mã hóa đơn | PK | NOT NULL | — | — | `HD01` |
| `MaChiNhanh` | `varchar(32)` | Mã chi nhánh | FK | NOT NULL | — | — | `CN01` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `MaKhachHang` | `varchar(32)` | Mã khách hàng | FK | NULL | — | — | `KH01` |
| `ThoiGianLap` | `timestamptz` | Thời điểm lập | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianHoanTat` | `timestamptz` | Thời điểm hoàn tất | — | NULL | — | Bắt buộc ở trạng thái hoàn tất | `2026-12-01 09:00+07` |
| `SoDiemSuDung` | `integer` | Số điểm đã sử dụng | — | NOT NULL | 0 | Không âm | `5` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaChiNhanh)` → `CHI_NHANH.(MaChiNhanh)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`, `(MaKhachHang)` → `KHACH_HANG.(MaKhachHang)`. Chính sách xóa/cập nhật RESTRICT.

### CHI_TIET_HOA_DON

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietHoaDon` | `bigint` | Mã dòng hóa đơn | PK | NOT NULL | — | — | `901` |
| `MaHoaDon` | `varchar(32)` | Mã hóa đơn | FK | NOT NULL | — | — | `HD01` |
| `MaHangHoa` | `varchar(32)` | Mã hàng hóa | FK | NOT NULL | — | — | `HH01` |
| `SoLuongBan` | `integer` | Số lượng bán | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `DonGiaBan` | `numeric(18,0)` | Đơn giá tại thời điểm bán | — | NOT NULL | — | Không âm | `25000` |

**Đích FK** · `(MaHoaDon)` → `HOA_DON.(MaHoaDon)`, `(MaHangHoa)` → `HANG_HOA.(MaHangHoa)`. Chính sách xóa/cập nhật RESTRICT.

### THANH_TOAN

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaThanhToan` | `bigint` | Mã thanh toán | PK | NOT NULL | — | — | `1001` |
| `MaHoaDon` | `varchar(32)` | Mã hóa đơn | FK | NOT NULL | — | — | `HD01` |
| `PhuongThucThanhToan` | `text` | Phương thức giao nhận tiền | — | NULL | — | Tiền mặt hoặc chuyển khoản mô phỏng; tại THANH_TOAN cho NULL theo kết quả và hóa đơn 0 đồng | `tiền mặt` |
| `SoTienThanhToan` | `numeric(18,0)` | Số tiền thanh toán | — | NULL | — | Không âm | `25000` |
| `ThoiGianThanhToan` | `timestamptz` | Thời điểm thanh toán | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `KetQuaThanhToan` | `text` | Kết quả lần thử hoặc xác nhận 0 đồng | — | NOT NULL | — | — | `thành công` |
| `MaDoiSoat` | `bigint` | Mã đối soát | FK, UNIQUE | NULL | — | — | `1101` |

**Đích FK** · `(MaHoaDon)` → `HOA_DON.(MaHoaDon)`, `(MaDoiSoat)` → `DOI_SOAT_GIAO_DICH.(MaDoiSoat)`. Chính sách xóa/cập nhật RESTRICT.

Duy nhất có điều kiện theo MaHoaDon khi thành công.

### PHAN_BO_BAN_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietHoaDon` | `bigint` | Mã dòng hóa đơn | PK, FK | NOT NULL | — | — | `901` |
| `MaLanNhan` | `bigint` | Mã lần nhận | PK, FK | NOT NULL | — | — | `401` |
| `SoLuongPhanBo` | `integer` | Số lượng phân bổ | — | NOT NULL | — | Lớn hơn 0 | `5` |

**Đích FK** · `(MaChiTietHoaDon)` → `CHI_TIET_HOA_DON.(MaChiTietHoaDon)`, `(MaLanNhan)` → `TON_KHO.(MaLanNhan)`. Chính sách xóa/cập nhật RESTRICT.

### DOI_SOAT_GIAO_DICH

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaDoiSoat` | `bigint` | Mã đối soát | PK | NOT NULL | — | — | `1101` |
| `MaYeuCau` | `uuid` | UUID giữ nguyên cho cùng lần yêu cầu | UNIQUE | NOT NULL | — | — | `123e4567-e89b-42d3-a456-426614174000` |
| `KhoaNghiaVu` | `varchar(160)` | Mã ổn định nhận diện nghĩa vụ theo chứng từ và pha | Duy nhất có điều kiện | NOT NULL | — | Duy nhất theo nghĩa vụ đối với lần đang xử lý, chưa xác định hoặc đã giao tiền | `HD01:NHAN` |
| `MaHoaDon` † | `varchar(32)` | Mã hóa đơn | FK | NULL | — | — | `HD01` |
| `MaPhieuTra` † | `varchar(32)` | Mã phiếu trả | FK | NULL | — | — | `PT01` |
| `MaChiNhanh` † | `varchar(32)` | Mã chi nhánh | FK | NOT NULL | — | — | `CN01` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NOT NULL | — | — | `NV01` |
| `MaQuanLyXacMinh` | `varchar(32)` | Quản lý xác minh bằng chứng | FK | NULL | — | — | `NV04` |
| `LoaiGiaoDich` | `text` | Nhận bán, hoàn trả hàng hoặc hoàn khắc phục | — | NOT NULL | — | Nhận bán, hoàn trả hàng, hoàn khắc phục | `nhận tiền bán` |
| `SoTienGiaoDich` | `numeric(18,0)` | Số tiền giao dịch | — | NOT NULL | — | Lớn hơn 0 | `25000` |
| `PhuongThucThanhToan` | `text` | Phương thức giao nhận tiền | — | NOT NULL | — | Tiền mặt hoặc chuyển khoản mô phỏng; tại THANH_TOAN cho NULL theo kết quả và hóa đơn 0 đồng | `tiền mặt` |
| `ThoiGianThucHien` | `timestamptz` | Thời điểm thực hiện giao nhận tiền | — | NULL | — | — | `2026-12-01 09:00+07` |
| `TrangThaiTien` | `text` | Kết quả đã biết về giao nhận tiền | — | NOT NULL | — | — | `DA_THUC_HIEN` |
| `TrangThaiNghiepVu` | `text` | Tiến độ xử lý hồ sơ đối soát | — | NOT NULL | — | — | `CHO_DOI_SOAT` |
| `BangChungDoiSoat` | `jsonb` | Tài liệu hoặc tham chiếu bằng chứng | — | NULL | — | — | `{"tham_chieu":"CT-MAU-01"}` |
| `ThoiGianXacMinh` | `timestamptz` | Thời điểm xác minh | — | NULL | — | — | `2026-12-01 09:00+07` |
| `KetQuaXuLy` | `text` | Kết luận đã xác minh | — | NULL | — | — | `hoàn tất nghiệp vụ` |
| `ThoiGianKhoiTao` | `timestamptz` | Thời điểm khởi tạo | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianCapNhat` | `timestamptz` | Thời điểm cập nhật | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `MaDoiSoatGoc` | `bigint` | Mã đối soát gốc | FK | NULL | — | — | `1101` |

**Đích FK** · `(MaHoaDon)` → `HOA_DON.(MaHoaDon)`, `(MaPhieuTra)` → `PHIEU_TRA_HANG.(MaPhieuTra)`, `(MaChiNhanh)` → `CHI_NHANH.(MaChiNhanh)`, `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`, `(MaQuanLyXacMinh)` → `TAI_KHOAN.(MaNhanVien)`, `(MaDoiSoatGoc)` → `DOI_SOAT_GIAO_DICH.(MaDoiSoat)`. Chính sách xóa/cập nhật RESTRICT.

## Trang 5 · Khách hàng, điểm và trả hàng

Trả toàn bộ đúng chi nhánh, kiểm 72 giờ tại tiếp nhận hợp lệ kể cả 0 đồng; yêu cầu chờ đủ điểm được tiếp tục. Kiểm tổng lượng trả qua các tình trạng, đúng phân bổ bán. Chỉ nhập lại lượng đủ điều kiện bán. Số dư và lịch sử cùng transaction; đúng một nguồn theo loại biến động và cùng khách.

### KHACH_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaKhachHang` | `varchar(32)` | Mã khách hàng | PK | NOT NULL | — | — | `KH01` |
| `HoTen` | `text` | Tên hiển thị | — | NOT NULL | — | — | `Tên giả lập` |
| `SoDienThoai` | `varchar(32)` | Chuỗi điện thoại, giữ số 0 đầu | UNIQUE | NOT NULL | — | — | `0900000001` |
| `NgayDangKy` | `date` | Ngày đăng ký thành viên | — | NOT NULL | — | — | `2026-12-01` |
| `SoDiemHienCo` † | `integer` | Số điểm hiện có | — | NOT NULL | 0 | Không âm | `5` |

### LICH_SU_DIEM

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaLichSuDiem` | `bigint` | Mã lịch sử điểm | PK | NOT NULL | — | — | `1201` |
| `MaKhachHang` † | `varchar(32)` | Mã khách hàng | FK | NOT NULL | — | — | `KH01` |
| `MaHoaDon` | `varchar(32)` | Mã hóa đơn | FK | NULL | — | — | `HD01` |
| `MaPhieuTra` | `varchar(32)` | Mã phiếu trả | FK | NULL | — | — | `PT01` |
| `LoaiBienDong` | `text` | Loại hiệu ứng kho hoặc điểm theo bảng | — | NOT NULL | — | — | `SU_DUNG_DIEM` |
| `SoDiemThayDoi` | `integer` | Số điểm thay đổi có dấu | — | NOT NULL | — | Khác 0, dấu theo loại | `-2` |
| `ThoiGianBienDong` | `timestamptz` | Thời điểm biến động | — | NOT NULL | — | — | `2026-12-01 09:00+07` |

**Đích FK** · `(MaKhachHang)` → `KHACH_HANG.(MaKhachHang)`, `(MaHoaDon)` → `HOA_DON.(MaHoaDon)`, `(MaPhieuTra)` → `PHIEU_TRA_HANG.(MaPhieuTra)`. Chính sách xóa/cập nhật RESTRICT.

Duy nhất theo cặp nguồn có giá trị và LoaiBienDong.

### PHIEU_TRA_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaPhieuTra` | `varchar(32)` | Mã phiếu trả | PK | NOT NULL | — | — | `PT01` |
| `MaHoaDonGoc` | `varchar(32)` | Mã hóa đơn gốc | FK | NOT NULL | — | — | `HD01` |
| `MaNVTiepNhan` | `varchar(32)` | Nhân viên tiếp nhận yêu cầu hợp lệ | FK | NOT NULL | — | — | `NV01` |
| `MaQuanLyDuyet` | `varchar(32)` | Quản lý chi nhánh duyệt ngoại lệ | FK | NULL | — | — | `NV04` |
| `ThoiGianTiepNhan` | `timestamptz` | Thời điểm tiếp nhận | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `ThoiGianHoanTat` | `timestamptz` | Thời điểm hoàn tất | — | NULL | — | Bắt buộc ở trạng thái hoàn tất | `2026-12-01 09:00+07` |
| `LyDoTraHang` | `text` | Lý do trả hàng | — | NOT NULL | — | — | `lỗi đã xác nhận` |
| `SoTienHoanLai` | `numeric(18,0)` | Số tiền hoàn lại | — | NOT NULL | — | Không âm | `25000` |
| `SoDiemHoanLai` | `integer` | Số điểm hoàn lại | — | NOT NULL | 0 | Không âm | `5` |
| `SoDiemThuHoi` | `integer` | Số điểm thu hồi | — | NOT NULL | 0 | Không âm | `5` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaHoaDonGoc)` → `HOA_DON.(MaHoaDon)`, `(MaNVTiepNhan)` → `TAI_KHOAN.(MaNhanVien)`, `(MaQuanLyDuyet)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

Duy nhất có điều kiện theo MaHoaDonGoc khi hoàn tất.

### CHI_TIET_TRA_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietTra` | `bigint` | Mã dòng trả | PK | NOT NULL | — | — | `1301` |
| `MaPhieuTra` | `varchar(32)` | Mã phiếu trả | FK | NOT NULL | — | — | `PT01` |
| `MaChiTietHoaDonGoc` | `bigint` | Mã dòng hóa đơn gốc | FK | NOT NULL | — | — | `901` |
| `SoLuongTra` | `integer` | Số lượng trả | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `TinhTrangHangHoa` | `text` | Tình trạng của phần hàng trả | — | NOT NULL | — | — | `nguyên vẹn` |

**Đích FK** · `(MaPhieuTra)` → `PHIEU_TRA_HANG.(MaPhieuTra)`, `(MaChiTietHoaDonGoc)` → `CHI_TIET_HOA_DON.(MaChiTietHoaDon)`. Chính sách xóa/cập nhật RESTRICT.

### PHAN_BO_TRA_HANG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaChiTietTra` | `bigint` | Mã dòng trả | PK, FK | NOT NULL | — | — | `1301` |
| `MaLanNhanGoc` | `bigint` | Mã lần nhận gốc | PK | NOT NULL | — | — | `401` |
| `SoLuongTra` | `integer` | Số lượng trả | — | NOT NULL | — | Lớn hơn 0 | `5` |
| `SoLuongNhapLai` | `integer` | Số lượng nhập lại | — | NOT NULL | 0 | Không âm | `5` |

**Đích FK** · `(MaChiTietTra)` → `CHI_TIET_TRA_HANG.(MaChiTietTra)`. Chính sách xóa/cập nhật RESTRICT.

Đã bỏ cột mã dòng bán gốc ở cấp phân bổ. Suy mã dòng bán từ CHI_TIET_TRA_HANG; kiểm cặp (mã dòng bán, MaLanNhanGoc) tồn tại trong PHAN_BO_BAN_HANG bằng giao dịch hoặc trigger. Bảo vệ phân bổ bán gốc đã xác nhận khỏi sửa/xóa. Kiểm khớp hóa đơn và tổng không vượt lượng đã bán. Giữ PK phân bổ trả và FK nguồn nhận của TON_KHO.

## Trang 6 · Tài khoản và nhật ký

ACT-03–05 bắt buộc có chi nhánh; ACT-01/02 còn cần thống nhất. Tách quyền ứng dụng và vai trò PostgreSQL. Audit chỉ ghi dữ liệu cần thiết đã lọc bí mật, hạn chế quyền sửa/xóa. Mã đối tượng lấy theo loại, không là FK đa đích.

### TAI_KHOAN

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | PK | NOT NULL | — | — | `NV01` |
| `HoTen` | `text` | Tên hiển thị | — | NOT NULL | — | — | `Tên giả lập` |
| `TenDangNhap` | `text` | Tên đăng nhập duy nhất | UNIQUE | NOT NULL | — | — | `nv_mau` |
| `MatKhauHash` | `text` | Giá trị băm bcrypt hoặc Argon2 | — | NOT NULL | — | Kiểm định dạng hash ở Backend | `[hash giả lập]` |
| `MaVaiTro` | `varchar(32)` | Mã vai trò | FK | NOT NULL | — | — | `VT01` |
| `MaChiNhanh` † | `varchar(32)` | Mã chi nhánh | FK | NULL | — | — | `CN01` |
| `TrangThai` | `text` | Trạng thái vòng đời theo bảng | — | NOT NULL | — | — | `đang hiệu lực` |

**Đích FK** · `(MaVaiTro)` → `VAI_TRO.(MaVaiTro)`, `(MaChiNhanh)` → `CHI_NHANH.(MaChiNhanh)`. Chính sách xóa/cập nhật RESTRICT.

### VAI_TRO

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaVaiTro` | `varchar(32)` | Mã vai trò | PK | NOT NULL | — | — | `VT01` |
| `TenVaiTro` | `text` | Tên vai trò | UNIQUE | NOT NULL | — | — | `Tên mẫu` |
| `MoTa` | `text` | Mô tả bổ sung | — | NULL | — | — | `Mô tả mẫu` |

### QUYEN_HAN

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaQuyen` | `varchar(32)` | Mã quyền | PK | NOT NULL | — | — | `Q01` |
| `TenQuyen` | `text` | Tên quyền | UNIQUE | NOT NULL | — | — | `Tên mẫu` |
| `MoTa` | `text` | Mô tả bổ sung | — | NULL | — | — | `Mô tả mẫu` |

### VAI_TRO_QUYEN

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaVaiTro` | `varchar(32)` | Mã vai trò | PK, FK | NOT NULL | — | — | `VT01` |
| `MaQuyen` | `varchar(32)` | Mã quyền | PK, FK | NOT NULL | — | — | `Q01` |

**Đích FK** · `(MaVaiTro)` → `VAI_TRO.(MaVaiTro)`, `(MaQuyen)` → `QUYEN_HAN.(MaQuyen)`. Chính sách xóa/cập nhật RESTRICT.

### NHAT_KY_HE_THONG

| Cột | Kiểu đề xuất | Ý nghĩa | Khóa | NULL | DEFAULT | CHECK / điều kiện | Ví dụ giả lập |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `MaNhatKy` | `bigint` | Mã nhật ký | PK | NOT NULL | — | — | `1401` |
| `MaNhanVien` | `varchar(32)` | Mã nhân viên | FK | NULL | — | — | `NV01` |
| `NguonThaoTac` | `text` | Nguồn sự kiện audit | — | NOT NULL | — | Người dùng, hệ thống hoặc trigger | `trigger` |
| `ThoiGianThaoTac` | `timestamptz` | Thời điểm thao tác | — | NOT NULL | — | — | `2026-12-01 09:00+07` |
| `LoaiHanhDong` | `text` | Hành động được ghi nhận | — | NOT NULL | — | — | `xác nhận nhập` |
| `LoaiDoiTuong` | `text` | Loại đối tượng bị tác động | — | NULL | — | — | `PHIEU_NHAP` |
| `MaDoiTuong` | `varchar(256)` | Mã của đối tượng theo loại | — | NULL | — | — | `PN01` |
| `DuLieuTruoc` | `jsonb` | Ảnh chụp trường cho phép trước thao tác | — | NULL | — | — | `{"trang_thai":"nhap"}` |
| `DuLieuSau` | `jsonb` | Ảnh chụp trường cho phép sau thao tác | — | NULL | — | — | `{"trang_thai":"xac_nhan"}` |

**Đích FK** · `(MaNhanVien)` → `TAI_KHOAN.(MaNhanVien)`. Chính sách xóa/cập nhật RESTRICT.

## Các quyết định đã áp dụng và phụ thuộc cần kiểm chứng

| Nhóm | Quyết định hoặc việc cần kiểm chứng |
| --- | --- |
| FK kiểm đếm | FK ghép (MaChiTietChuyen, MaLanKiemDemChot) → KIEM_DEM_CHUYEN_KHO.(MaChiTietChuyen, MaLanKiemDem). Cặp đích UNIQUE. MATCH SIMPLE cho phép mã lần đếm chốt NULL trước hoàn tất. |
| PHAN_BO_TRA_HANG | Đã bỏ cột mã dòng bán gốc ở cấp phân bổ. Suy mã dòng bán từ CHI_TIET_TRA_HANG; kiểm cặp (mã dòng bán, MaLanNhanGoc) tồn tại trong PHAN_BO_BAN_HANG bằng giao dịch hoặc trigger. Bảo vệ phân bổ bán gốc đã xác nhận khỏi sửa/xóa. Kiểm khớp hóa đơn và tổng không vượt lượng đã bán. Giữ PK phân bổ trả và FK nguồn nhận của TON_KHO. |
| Lịch sử đổi lô † | Kiểm MaChiTietChuyen → MaHangHoa. MaHangHoa hiện phục vụ hai FK lô trước/sau. Nếu giữ thì bắt buộc khớp hàng trên dòng chuyển và bảo vệ chuỗi lịch sử trước/sau. |
| Đối soát † | Khi có chứng từ, kiểm MaPhieuTra → MaHoaDonGoc và MaHoaDon → MaChiNhanh. Hồ sơ chưa gắn chứng từ vẫn cần chi nhánh để đối soát và kiểm quyền. Chốt cách ràng buộc cùng nghĩa vụ giữa hoàn trả và hoàn khắc phục khi liên quan cùng tiền thực, cũng như tiêu chí xác minh chứng cứ. |
| Lịch sử điểm † | Kiểm MaKhachHang có suy được từ hóa đơn hoặc phiếu trả theo từng loại không. Nếu giữ để tra cứu, bắt buộc cùng khách với chứng từ. Trạng thái thành công, loại và nguồn phải nhất quán. |
| Tổng hiện hành † | Giữ SoLuongTon và SoDiemHienCo để khóa và đọc nhanh; cập nhật cùng sổ biến động và đối chiếu tổng biến động đã commit. Ghi lượng nhận ban đầu đúng một lần. Giá lịch sử, số kiểm đếm và tiền thực tế là dữ kiện cần giữ. Tổng tiền hóa đơn và tổng nhập lại cấp chi tiết được tính khi đọc. |

**Ba ca tự kiểm chứng** · Với DINH_MUC_TON_KHO, thử mỗi phần khóa riêng có quyết định ngưỡng hay không. Với PHAN_BO_TRA_HANG, đối chiếu phụ thuộc trước và sau khi bỏ mã dòng bán và kiểm truy vết qua chi tiết trả. Với LICH_SU_DOI_LO_CHUYEN_KHO, kiểm chuỗi từ mã lần đổi qua dòng chuyển tới mã hàng. Sinh viên tự xác định khóa ứng viên, FD và nối không mất mát nếu phân rã. [Workbook](03-database-design-workbook.md).

## Phân công ràng buộc khi triển khai

| Cơ chế | Ràng buộc |
| --- | --- |
| Khai báo trực tiếp | PK/FK, tính bắt buộc, UNIQUE và các khóa duy nhất có điều kiện theo nguồn/pha/kết quả. Kiểm miền số, ngày và tổ hợp cột cùng dòng, gồm kiểm đủ cặp FK tùy chọn và chọn đúng một nguồn. |
| Trigger | Tích điểm theo BR-35, chỉ một lần trên giao dịch đủ điều kiện. Kiểm chu trình và các bất biến xuyên bảng nếu có nhiều đường ghi. Với phân bổ trả, kiểm cả lúc ghi bản ghi trả lẫn lúc sửa hoặc xóa dữ liệu bán gốc. Audit lọc trường cần thiết. |
| Transaction và khóa | Tạo chi nhánh cùng kho, xác nhận nhập/xuất/chuyển/bán/trả nguyên tử, kiểm lực lượng khi đổi trạng thái. Khóa kho/hàng và số dư theo hướng nhất quán. Kiểm FEFO/FIFO và tồn sau khóa, phá hòa bằng MaLanNhan. Chống xử lý lại theo chứng từ/pha/hiệu ứng, tra kết quả đã commit khi mất phản hồi. Có thể gom thao tác dùng chung vào điểm vào nghiệp vụ hoặc procedure khi triển khai. |
| Backend và vận hành | Phân quyền và chi nhánh theo PER, băm mật khẩu, bảo vệ nhật ký, cấp mã yêu cầu và so nội dung gửi lại. DEC-52: lưu bằng chứng qua giao dịch độc lập, tạm dừng tiền mới khi mất CSDL, dùng JSON cục bộ và chứng từ thực tế nếu có. Xác minh tiền và commit trước khi xử lý lại. Quyền xác minh đối soát cần thống nhất PER. |
| Kiểm thử thực tế | Thử sai cặp FK và lần đếm khác dòng, nguồn trùng, xuất bán đồng thời, xác nhận lặp khác UUID, 0 đồng và trả đúng 72 giờ, hoàn tiền rồi rollback, commit nhưng mất phản hồi, phát hiện nhật ký chứa bí mật và truy cập ngoài phạm vi. [Kế hoạch DBT](04-database-validation-plan.md). Chưa chạy các ca này. |

**Dấu †** · Giữ có chủ đích SoLuongTon và SoDiemHienCo để đối chiếu và điều phối cập nhật. MaHangHoa của lịch sử đổi lô giữ để tham chiếu lô trước/sau và phải khớp hàng của dòng chuyển. MaChiNhanh ở đối soát cần tồn tại khi FK chứng từ chưa gắn, rồi phải khớp khi gắn. MaKhachHang trong lịch sử điểm phải khớp khách của nguồn. Sinh viên cần giải trình các phụ thuộc này; chưa kết luận 3NF.

**PER còn cần thống nhất** · Điều kiện MaChiNhanh của ACT-01/02 chưa chốt. ACT-03–05 vẫn bắt buộc thuộc một chi nhánh. Cần quy định riêng quyền quản lý chi nhánh xác minh và quản lý toàn chuỗi giám sát đối soát. Quyền xử lý ngoại lệ trả hàng không mặc nhiên cấp quyền đối soát.
