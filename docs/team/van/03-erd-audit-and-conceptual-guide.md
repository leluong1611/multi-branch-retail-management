# Kiểm tra độc lập ERD & Hướng dẫn tự vẽ ERD khái niệm · Retail Core 021

**Trạng thái học thuật:** **PARTIAL** — Tài liệu này **không ghi đè ERD gốc** (`docs/report/k75/00-Tong-the-021.svg`, `DBeaver-021/*.erd`, `ERD-021.md`) và **không nhận bản dựng từ metadata là bài tự làm của sinh viên**.

---

## 1. Kết quả kiểm tra độc lập ERD kỹ thuật 021

Đối chiếu `00-Tong-the-021.svg` (4080×3650 px) và `DBeaver-021/00-Tong-the-021.erd` với catalog thực tế `RetailCore021_VanTest`:

### Điểm đã thể hiện đúng trên ERD hiện tại
- Hiển thị **23 bảng** (`21` nghiệp vụ + `NHAT_KY_HE_THONG` + `HANG_HOA_HISTORY`), **144 cột**, và tách riêng `WebComposeMigration` (2 cột, 1 PK).
- Vẽ đủ **39 liên kết FK** bằng ký hiệu Crow's Foot với chú giải 3 loại: `1 bắt buộc`, `0 hoặc 1`, `0 đến nhiều`, gắn số thứ tự `01..39` trên đường nối.
- Đánh dấu được `PK`, `FK`, `UQ`, `UX*` (chỉ mục duy nhất có lọc), `NN` (`NOT NULL`), thứ tự cột trong khóa ghép (`1, 2`), và ghi chú đặc biệt `"02 có tối đa 2 biến động chuyển"` (`FK_BDK_CHUYEN`).
- Không vẽ đường FK giả giữa `HANG_HOA` và `HANG_HOA_HISTORY` (đúng bản chất Temporal do SQL Server quản lý).

### Điểm CHƯA thể hiện rõ trên ERD hiện tại (cần giải thích khi bảo vệ)

| # | Điểm còn thiếu / dễ hiểu nhầm | Thực tế trong SQL 021 | Cách trình bày khi vấn đáp |
|---|---|---|---|
| 1 | Không có ký hiệu lực lượng tối thiểu **`1..N`** | FK chỉ đảm bảo con → cha, không ép cha có ≥ 1 con. Quy tắc hóa đơn hoàn tất / phiếu xác nhận phải có `1..N` dòng nằm ở **thủ tục** (`sp_ThanhToanHoaDon` lỗi `51204`, v.v.). | Chỉ rõ sự khác nhau giữa ERD **khái niệm** (nghiệp vụ `1..N` khi hoàn tất) và ERD **vật lý** (FK `0..N` cho cả phiếu nháp). |
| 2 | `CHI_NHANH – KHO_HANG` vẽ **`0..1`** thay vì `1..1` | `UQ_KHO_HANG_MaChiNhanh` chỉ chặn tối đa 1 kho. Kiểm chứng `EC-04` cho thấy DDL vẫn cho phép tạo `CHI_NHANH` chưa có kho. | Nêu rõ `CBR-02` kỳ vọng `1..1`, được giữ ở ứng dụng/SP `sp_WebLuuDanhSach`, không phải chỉ nhờ `UNIQUE`. |
| 3 | Không có ký hiệu đồ họa cho **Temporal link** | `HANG_HOA` và `HANG_HOA_HISTORY` liên kết bằng `PERIOD FOR SYSTEM_TIME (SysStartTime, SysEndTime)` (`temporal_type = 2`), không phải FK. | Tự thêm đường nét đứt kèm nhãn `<<temporal history>>` khi vẽ bản minh họa riêng hoặc chú thích rõ khi trình bày. |
| 4 | Không thể hiện **ràng buộc `CHECK` / XOR / `NO ACTION`** | Thiếu ghi chú trực quan cho: `CK_BDK_NGUON` (đúng 1 trong 4 FK nguồn NOT NULL), `CK_DANHMUC_CHA` (chỉ chặn tự trỏ cấp 1, không chặn chu trình 2+ cấp), `CK_PCK_KHO` (`MaKhoNguon <> MaKhoDich`), và toàn bộ 39 FK là `NO ACTION`. | Giải thích kèm `001_foundation.sql` và `01_schema_metadata_audit.sql`. |
| 5 | Ghi chú `"02 có tối đa 2 biến động chuyển"` chưa nêu cơ chế | Bản thân `FK_BDK_CHUYEN` là `0..N`. Giới hạn tối đa 2 dòng (`XUAT_CHUYEN`, `NHAP_CHUYEN`) đến từ **`UX_BDK_CHUYEN(MaChiTietChuyen, LoaiBienDong)` + `CK_BDK_CHIEU`**. | Khi giảng viên chỉ vào badge `02`, giải thích đủ cả 3 ràng buộc phối hợp. |
| 6 | Số badge `01..39` trên SVG không kèm bảng tra tên FK ngay trong hình | Muốn đọc tên constraint thật (`FK_BDK_TONKHO`, v.v.) phải mở thêm `ERD-021.md` hoặc `Kiem-tra-ERD-021.md`. | Giữ bản tra cứu cạnh sơ đồ khi thuyết trình. |
| 7 | File `.erd` ghi catalog cũ `MultiBranchRetailCore` và mốc `20261216100000` | Compose tạo DB tên `MultiBranchRetailCore_Test`. | Nhắc lại đã ánh xạ khi mở trên DBeaver (phát hiện `F-06`). |
| 8 | Chưa có **ERD khái niệm độc lập** của sinh viên | Bản hiện tại là sơ đồ **vật lý** dựng từ metadata (đã tách sẵn `TON_KHO`, `CHI_TIET_*` và gồm cả `NHAT_KY_HE_THONG`, `HANG_HOA_HISTORY`). | Bắt buộc tự vẽ ERD khái niệm riêng ≥ 10 thực thể trước khi bảo vệ. |

---

## 2. Phân tích 4 loại quan hệ bắt buộc trên ERD (có min/max hai chiều)

| Loại | Cặp thực thể | Chiều 1 (min..max) | Chiều 2 (min..max) | Cơ chế SQL thực tế |
|---|---|---|---|---|
| **1–1 (tùy chọn 1 phía)** | `CHI_NHANH` – `KHO_HANG` | 1 `CHI_NHANH` → `0..1` `KHO_HANG` (nghiệp vụ `1..1`) | 1 `KHO_HANG` → `1..1` `CHI_NHANH` | `MaChiNhanh NOT NULL` + `UQ_KHO_HANG_MaChiNhanh` + `FK_KHO_CHINHANH` |
| **1–1 (tùy chọn 1 phía)** | `HOA_DON` – `THANH_TOAN` | 1 `HOA_DON` → `0..1` `THANH_TOAN` | 1 `THANH_TOAN` → `1..1` `HOA_DON` | `UQ_THANH_TOAN_MaHoaDon` + `FK_TT_HOADON` |
| **1–1 (tùy chọn 1 phía)** | `HOA_DON` – `LICH_SU_DIEM` | 1 `HOA_DON` → `0..1` `LICH_SU_DIEM` | 1 `LICH_SU_DIEM` → `1..1` `HOA_DON` | `UQ_LICH_SU_DIEM_MaHoaDon` + `FK_LSD_HOADON` |
| **1–N** | `HOA_DON` – `CHI_TIET_HOA_DON` | 1 `HOA_DON` → `0..N` dòng (khi `HOAN_TAT`: `1..N`) | 1 dòng → `1..1` `HOA_DON` | `FK_CTHD_HOADON` (`NOT NULL`) + `UQ_CTHD_HANGHOA` + SP lỗi `51204` |
| **1–N** | `KHACH_HANG` – `HOA_DON` | 1 `KHACH_HANG` → `0..N` `HOA_DON` | 1 `HOA_DON` → `0..1` `KHACH_HANG` (khách lẻ = `NULL`) | `FK_HD_KHACHHANG` (`NULL` cho phép) |
| **N–N** (khái niệm) | `KHO_HANG` – `HANG_HOA` (qua `TON_KHO`) | 1 `KHO_HANG` → `0..N` `HANG_HOA` | 1 `HANG_HOA` → `0..N` `KHO_HANG` | Tách thành `TON_KHO` với `PK (MaKho, MaHangHoa)` + 2 FK |
| **N–N** (khái niệm) | `HOA_DON` – `HANG_HOA` (qua `CHI_TIET_HOA_DON`) | 1 `HOA_DON` → `0..N` (`1..N` hoàn tất) `HANG_HOA` | 1 `HANG_HOA` → `0..N` `HOA_DON` | `CHI_TIET_HOA_DON` (`PK` đơn + `UQ (MaHoaDon, MaHangHoa)`) |
| **Tự tham chiếu (1–N)** | `DANH_MUC` – `DANH_MUC` | 1 danh mục cha → `0..N` danh mục con | 1 danh mục con → `0..1` danh mục cha (gốc = `NULL`) | `FK_DANHMUC_CHA` + `CK_DANHMUC_CHA` + `sp_WebLuuDanhSach` |
| **Đa vai trò (Multi-role 1–N)** | `TAI_KHOAN` – `PHIEU_CHUYEN_KHO` | 1 nhân viên → `0..N` phiếu ở 3 vai trò (`Lap`, `Xuat`, `Nhan`) | 1 phiếu → `1..1` `NVLap`, `0..1` `NVXuat`, `0..1` `NVNhan` | 3 FK riêng (`FK_PCK_NVLAP/XUAT/NHAN`) |
| **Đa vai trò (Multi-role 1–N)** | `KHO_HANG` – `PHIEU_CHUYEN_KHO` | 1 kho → `0..N` phiếu nguồn / đích | 1 phiếu → `1..1` `KhoNguon`, `1..1` `KhoDich` (`≠`) | `FK_PCK_KHONGUON`, `FK_PCK_KHODICH`, `CK_PCK_KHO` |

---

## 3. Hướng dẫn tự vẽ ERD khái niệm độc lập (≥ 10 thực thể)

Để đáp ứng đầy đủ yêu cầu học thuật của **Issue #4** (không dùng bản dựng từ metadata thay thế):

1. **Chọn 12 thực thể khái niệm tối thiểu** (bỏ bảng kỹ thuật `WebComposeMigration`, `NHAT_KY_HE_THONG` và bảng lịch sử vật lý `HANG_HOA_HISTORY` khỏi sơ đồ khái niệm):
   1. `CHI_NHANH` (`MaChiNhanh` — gạch chân định danh)
   2. `KHO_HANG` (`MaKho`)
   3. `VAI_TRO` (`MaVaiTro`)
   4. `TAI_KHOAN` (`MaNhanVien`)
   5. `DANH_MUC` (`MaDanhMuc` — vẽ quan hệ tự tham chiếu `cha–con`)
   6. `HANG_HOA` (`MaHangHoa` — ghi chú có lưu lịch sử giá)
   7. `NHA_CUNG_CAP` (`MaNhaCungCap`)
   8. `KHACH_HANG` (`MaKhachHang`; `SoDienThoai` là định danh thay thế)
   9. `PHIEU_NHAP` (`MaPhieuNhap`)
   10. `PHIEU_XUAT` (`MaPhieuXuat`)
   11. `PHIEU_CHUYEN_KHO` (`MaPhieuChuyen`)
   12. `HOA_DON` (`MaHoaDon`) — (tùy chọn thêm `THANH_TOAN`, `LICH_SU_DIEM`, `CHENH_LECH_CHUYEN_KHO` để đủ 15 thực thể).
2. **Giữ quan hệ N–N ở mức khái niệm** (vẽ hình thoi Chen hoặc đường N–N Crow's Foot *có thuộc tính trên mối kết hợp*):
   - `KHO_HANG` **—[lưu trữ: `SoLuongTon`]—** `HANG_HOA` (sau đó ở bước 3.2 mới tách thành `TON_KHO`).
   - `HOA_DON` **—[gồm: `SoLuongBan`, `DonGiaBan`]—** `HANG_HOA` (sau đó tách thành `CHI_TIET_HOA_DON`).
   - `PHIEU_NHAP` **—[nhập: `SoLuongNhap`, `GiaNhap`]—** `HANG_HOA`.
   - `PHIEU_XUAT` **—[xuất: `SoLuongXuat`]—** `HANG_HOA`.
   - `PHIEU_CHUYEN_KHO` **—[chuyển: `SoLuongYeuCau`, `SoLuongThucGui`, `SoLuongThucNhan`]—** `HANG_HOA`.
3. **Ghi rõ min..max bằng lời nghiệp vụ** ở cả 2 đầu mỗi cạnh (đặc biệt: `CHI_NHANH`–`KHO_HANG` là `1..1` ở khái niệm vs `0..1` ở vật lý; `HOA_DON`–`HANG_HOA` là `1..N` khi chốt hóa đơn vs `0..N` ở nháp).
4. **Công cụ vẽ & lưu trữ minh chứng:**
   - Vẽ tay trên **draw.io / diagrams.net** (hoặc giấy rồi chụp rõ nét).
   - Lưu file gốc (`.drawio`) và ảnh xuất (`.svg`/`.png`) vào `docs/team/van/erd-concept/` (do **Khánh Vân tự vẽ và ký tên/ngày** — AI không sinh file vẽ giả để nhận làm bài tự làm).
   - Ghi 1 đoạn nhật ký thay đổi (tối thiểu 2 quyết định: *vì sao tách `HOA_DON`–`HANG_HOA` giữ `DonGiaBan`*, *vì sao `DANH_MUC` tự tham chiếu*).

---

## 4. Checklist tự kiểm tra trước khi nộp ERD cá nhân

- [ ] Có tệp gốc chỉnh sửa được (`.drawio`) do sinh viên tự tạo?
- [ ] Có tối thiểu **10 thực thể** (không tính bảng kỹ thuật `WebComposeMigration`)?
- [ ] Có đủ 4 loại quan hệ: **1–1**, **1–N**, **N–N**, **tự tham chiếu** (`DANH_MUC`)?
- [ ] Có ghi rõ lực lượng **(min, max)** ở cả **hai đầu** từng quan hệ?
- [ ] Có giải thích được vì sao `CHI_NHANH–KHO_HANG` là `0..1` trên ERD vật lý nhưng `1..1` theo `CBR-02`?
- [ ] Có giải thích được sự khác nhau giữa ERD **23 bảng** và catalog **24 bảng**?
