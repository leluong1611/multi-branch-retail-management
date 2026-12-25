# Rà soát chuẩn hóa độc lập & Hướng dẫn tự chứng minh 3NF · Retail Core 021

**Trạng thái học thuật:** **PARTIAL** — Theo quy định môn học và `AGENTS.md`, tài liệu này **không chứng minh thay sinh viên** và **không kết luận sai rằng toàn bộ 24 bảng đều đạt 3NF**. Tài liệu kiểm tra độc lập các rủi ro dư thừa, khóa ứng viên, phụ thuộc bộ phận/bắc cầu, và cung cấp phiếu chấm kiểm tra để **Khánh Vân tự lập tập $F$, tính bao đóng và tự bảo vệ trước giảng viên**.

---

## 1. Tại sao KHÔNG được kết luận "toàn bộ schema đạt 3NF"?

Dựa trên bằng chứng schema 021 và kiểm thử thực tế trên `RetailCore021_VanTest`:

1. **`HANG_HOA` (bảng Temporal hiện hành):** Nếu xét **toàn bộ 10 cột vật lý** (gồm `PERIOD FOR SYSTEM_TIME`), với mọi dòng đang mở, `SysEndTime = '9999-12-31 23:59:59.9999999'` là **hằng số** → tồn tại FD vế trái rỗng $\emptyset \to \text{SysEndTime}$, trong khi $\emptyset$ không phải siêu khóa và `SysEndTime` không thuộc khóa ứng viên. Cần **tách rõ hai phạm vi**: phép chiếu 8 thuộc tính nghiệp vụ tại một snapshot $t$, và 2 cột hệ thống `PERIOD`.
2. **`HANG_HOA_HISTORY` (bảng lịch sử Temporal):** Không có PK, không có UQ. **Bằng chứng thực nghiệm mới (`EC-09`)**: cập nhật `GiaBan` của `HH_TEMP_EC09` **2 lần trong cùng một giao dịch** sinh ra `hist = 2` dòng lịch sử và **`zeroLen = 1` dòng có `SysStartTime = SysEndTime`**! Do đó **không được giả định** `(MaHangHoa, SysStartTime)` là khóa ứng viên duy nhất cho mọi phiên bản lịch sử.
3. **`LICH_SU_DIEM` (đã cải thiện ở 021):** Ở 020 có FD hằng $\emptyset \to \text{LoaiBienDong}$ (`TICH_DIEM`). Bản 021 đã bỏ cột này (`column_id` còn `1,2,3,5,6`). Vẫn cần tự xét các FD còn lại (ví dụ `MaHoaDon` là khóa thay thế duy nhất).
4. **Quy tắc nghiệp vụ chưa khóa hết bằng DDL:** Không thể suy 3NF chỉ từ PK/UQ — phải kiểm tra cả FD ngữ nghĩa (ví dụ `MaDanhMuc → DonViTinh`? `MaNhanVien → MaChiNhanh`?). Mẫu dữ liệu không trùng **không chứng minh** FD luôn đúng.

---

## 2. Rà soát độc lập 3 bảng trọng tâm

### 2.1. `HANG_HOA`

- **Phạm vi nghiệp vụ (8 cột):** `{MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach}` tại **một thời điểm $t$**.
- **Phạm vi vật lý (10 cột):** thêm `{SysStartTime, SysEndTime}` (`generated_always_type = 1, 2`).
- **Khóa khai báo:** `PK (MaHangHoa)`.
- **Kiểm tra ứng viên khác:** `MaVach` **KHÔNG** có `UNIQUE`, cho phép `NULL` (và thực tế trong `002_seed_master_data.sql`, **100/100 dòng có `MaVach IS NULL`** — bằng chứng `INFO_HH_MAVACH_NULL`). Do đó không có căn cứ SQL để coi `MaVach` là khóa ứng viên.
- **Rủi ro dư thừa / câu hỏi cần tự phản biện:**
  - `MaDanhMuc → GiaBan`? Có phản ví dụ: 2 mặt hàng cùng danh mục bán 2 mức giá khác nhau (`4500` và `5500`).
  - `MaDanhMuc → DonViTinh`? Một danh mục "Đồ uống" có cả `chai`, `lon`, `thùng` → không phải FD.
  - `DonViTinh`, `GiaBan` chỉ phụ thuộc `MaHangHoa` (theo `BR-04` / `CBR-04`, giá thống nhất toàn chuỗi).
  - *Bẫy Temporal:* Không được trộn 2 phiên bản giá khác thời điểm (ví dụ `HH001` ngày 1 giá `4500`, ngày 2 giá `5500`) vào cùng quan hệ hiện hành rồi kết luận `MaHangHoa ↛ GiaBan`!
  - *Phần Temporal tách riêng:* Đánh giá rõ vì sao $\emptyset \to \text{SysEndTime}$ xuất hiện trên tập dòng hiện hành (`SysEndTime = MAX`), và tại sao `PERIOD` là cơ chế kỹ thuật của SQL Server (không tự ý xóa vì sẽ mất khả năng tra lịch sử `AS OF`).

### 2.2. `TON_KHO`

- **Tập thuộc tính (3 cột):** `{MaKho, MaHangHoa, SoLuongTon}`.
- **Khóa khai báo:** `PK ghép (MaKho, MaHangHoa)`.
- **Phân tích phụ thuộc bộ phận (2NF):** Thuộc tính không khóa duy nhất là `SoLuongTon`. Hai tập con thực sự không rỗng của khóa ghép là `{MaKho}` và `{MaHangHoa}`:
  - Phản ví dụ bác bỏ `MaKho → SoLuongTon`: cùng kho `KH01`, `HH001` tồn `10`, `HH002` tồn `25`.
  - Phản ví dụ bác bỏ `MaHangHoa → SoLuongTon`: cùng hàng `HH001`, `KH01` tồn `10`, `KH02` tồn `3`.
  - Phản ví dụ bác bỏ $\emptyset \to \text{SoLuongTon}$: các dòng có tồn khác nhau.
- **Rủi ro dư thừa / nhầm lẫn hay gặp:**
  - `SoLuongTon` được **lưu sẵn** để tránh `SUM` toàn sổ `BIEN_DONG_KHO` mỗi lần bán hàng (tối ưu đọc & hỗ trợ khóa dòng khi tranh chấp tồn cuối).
  - Đây là **dư thừa có kiểm soát giữa các bảng** (*inter-table redundancy*), **không** tự động tạo FD vi phạm 3NF *trong nội bộ* bảng `TON_KHO`. Cơ chế giữ nhất quán: cập nhật đồng thời trong transaction (`003`–`006`) + đối soát `Q18`.

### 2.3. `CHI_TIET_HOA_DON`

- **Tập thuộc tính (5 cột):** `{MaChiTietHoaDon, MaHoaDon, MaHangHoa, SoLuongBan, DonGiaBan}`.
- **Khóa khai báo:** `PK (MaChiTietHoaDon)` **và** `UQ (MaHoaDon, MaHangHoa)` (`NOT NULL` cả hai cột).
- **Lưu ý quan trọng khi tìm khóa ứng viên & thuộc tính nguyên tố:**
  - Phải xét **cả hai** khóa ứng viên: $K_1 = \{\text{MaChiTietHoaDon}\}$ và $K_2 = \{\text{MaHoaDon}, \text{MaHangHoa}\}$.
  - Vì vậy **thuộc tính nguyên tố** (thuộc ít nhất một khóa ứng viên) gồm **3 cột**: `MaChiTietHoaDon`, `MaHoaDon`, `MaHangHoa`. Thuộc tính không khóa gồm **2 cột**: `SoLuongBan`, `DonGiaBan`.
- **Kiểm tra phụ thuộc bộ phận trên $K_2$ (2NF):**
  - `MaHoaDon → SoLuongBan`? Bác bỏ: 1 hóa đơn có 2 dòng hàng với số lượng khác nhau.
  - `MaHangHoa → SoLuongBan`? Bác bỏ: 2 hóa đơn mua cùng hàng với số lượng khác nhau.
  - `MaHoaDon → DonGiaBan`? Bác bỏ: 1 hóa đơn có 2 mặt hàng khác giá.
  - `MaHangHoa → DonGiaBan`? Bác bỏ (**rất quan trọng!**): theo `BR-25` / `CBR-17`, `DonGiaBan` là **giá chụp tại thời điểm thêm dòng vào hóa đơn**, nên trước và sau khi `HANG_HOA.GiaBan` đổi giá, hai hóa đơn khác nhau chứa cùng `MaHangHoa` vẫn có `DonGiaBan` khác nhau.
- **Rủi ro dư thừa / nhầm lẫn:** Sinh viên thường nhầm `DonGiaBan` phụ thuộc bắc cầu vào `HANG_HOA.GiaBan`. Thực tế chúng là hai khái niệm nghiệp vụ khác nhau (giá giao dịch quá khứ vs giá niêm yết hiện hành). Xóa `DonGiaBan` để JOIN sang `HANG_HOA` sẽ **làm sai doanh thu lịch sử**!

---

## 3. Rà soát nhanh các điểm dễ bị hỏi phản biện ở 21 bảng còn lại

| Nhóm bảng | Điểm cần chú ý về FD / dư thừa |
|---|---|
| `CHI_TIET_PHIEU_XUAT`, `CHI_TIET_CHUYEN_KHO` | Đều có **cặp `UQ` ghép** tương tự `CHI_TIET_HOA_DON` → phải xét từng thành phần `{MaPhieu*, MaHangHoa}` để loại phụ thuộc bộ phận. |
| `CHI_TIET_PHIEU_NHAP` | Không có `UQ(MaPhieuNhap, MaHangHoa)` (`EC-08`) → chỉ có `PK (MaChiTietNhap)` là khóa ứng viên duy nhất; không được giả định `(MaPhieuNhap, MaHangHoa) → GiaNhap`. |
| `BIEN_DONG_KHO` | 4 `UX` lọc (`WHERE ... IS NOT NULL`) **không phải khóa toàn bảng**; không thể đưa vào tập khóa ứng viên toàn cục của bảng. |
| `HOA_DON` | Giả thuyết `MaHoaDon → MaNhanVien → MaChiNhanh` bị bác bỏ khi nhân viên được điều chuyển chi nhánh (`015_web_master_data.sql` L82 cho phép sửa `MaChiNhanh` của tài khoản). |
| `KHO_HANG`, `TAI_KHOAN`, `THANH_TOAN`, `LICH_SU_DIEM`, `VAI_TRO`, `KHACH_HANG`, `CHENH_LECH_CHUYEN_KHO` | Đều có **2 khóa ứng viên đơn** (`PK` và 1 `UQ` `NOT NULL`). Mọi thuộc tính thuộc 1 trong 2 khóa đều là thuộc tính nguyên tố — không nhầm chuỗi `PK → UQ → A` là bắc cầu vi phạm 3NF! |
| `KHACH_HANG.SoDiemHienCo` | Số dư lưu sẵn (tương tự `TON_KHO.SoLuongTon`), duy trì bởi trigger `trg_HoaDon_TichDiem` + đối soát `Q19`. |
| `NHAT_KY_HE_THONG` | Kiểm tra 1NF đối với `DuLieuTruoc`/`DuLieuSau` (`nvarchar(max)` JSON): đạt 1NF nếu coi tài liệu JSON là một giá trị nguyên tử ở tầng audit; không đạt nếu yêu cầu truy vấn từng cặp khóa–giá trị như cột quan hệ. |

---

## 4. Quy trình 5 bước để Khánh Vân tự chứng minh 3NF (và tự chấm)

Làm trên giấy hoặc bản sao riêng của [`docs/report/k75/Tu-chung-minh-3NF.md`](../../report/k75/Tu-chung-minh-3NF.md):

1. **Bước 1 – Chốt tập $R$ và phạm vi:** Ghi rõ toàn bộ cột (với `HANG_HOA`, viết rõ xét 8 cột nghiệp vụ hay 10 cột vật lý).
2. **Bước 2 – Đề xuất & lọc tập $F$:** Với mỗi FD giả định $X \to A$, ghi rõ căn cứ (`PK`/`UQ`/`BR`) hoặc đưa **1 phản ví dụ hợp lệ** (2 dòng giống $X$, khác $A$, không vi phạm CHECK/FK) để bác bỏ.
3. **Bước 3 – Tính bao đóng $X^+$ và tìm mọi khóa ứng viên:**
   - Công thức: $X_0 = X$; lặp $X_{i+1} = X_i \cup \{Y \mid (Z \to Y) \in F,\, Z \subseteq X_i\}$ cho tới khi $X_{i+1} = X_i$.
   - Kiểm tra tối thiểu: với mỗi thuộc tính $a \in K$, chứng minh $(K - \{a\})^+ \neq R$.
   - **Không dừng ở PK!** Với `CHI_TIET_HOA_DON`, phải thử cả `{MaHoaDon, MaHangHoa}`.
4. **Bước 4 – Kiểm tra tuần tự 1NF → 2NF → 3NF:**
   - **1NF:** Giá trị đơn, không nhóm lặp, phân biệt rõ dòng; nêu rõ giả định với JSON/chuỗi liên hệ.
   - **2NF:** Chỉ tồn tại nguy cơ phụ thuộc bộ phận nếu có khóa ứng viên ghép (`≥ 2` cột). Kiểm tra từng tập con thực sự $X \subsetneq K$ với mọi thuộc tính không nguyên tố $A$.
   - **3NF:** Với mọi FD không tầm thường $X \to A$ ($A \notin X$) trong $F$, kiểm tra ít nhất 1 trong 2 điều kiện đúng: **(i) $X^+ = R$** (siêu khóa) hoặc **(ii) $A$ là thuộc tính nguyên tố**.
5. **Bước 5 – Tự kết luận trung thực:** Chỉ ghi "Đạt 3NF" theo đúng **phạm vi và tập $F$ đã giả định**; ghi rõ ngoại lệ `HANG_HOA` Temporal (`SysEndTime` hằng) và `HANG_HOA_HISTORY` (thiếu khóa ứng viên xác định).

### Phiếu tự chấm nhanh (gửi lại câu trả lời để AI kiểm tra chéo)

| Tiêu chí tự kiểm | Đạt? | Câu tự kiểm tra |
|---|---|---|
| Đã ghi đủ số cột $R$ theo catalog 021 (`10/8`, `3`, `5`)? | [ ] | Có lỡ đưa `LoaiBienDong` vào `LICH_SU_DIEM` không? |
| Đã tìm **đủ mọi khóa ứng viên** (không chỉ PK)? | [ ] | Ở `CHI_TIET_HOA_DON`, có liệt kê `{MaHoaDon, MaHangHoa}`? |
| Đã tách `SysStartTime`/`SysEndTime` khỏi phép chiếu nghiệp vụ `HANG_HOA`? | [ ] | Có giải thích $\emptyset \to \text{SysEndTime}$ và `EC-09`? |
| Phản ví dụ có hợp lệ với CHECK/FK không? | [ ] | Ví dụ `CHI_TIET_HOA_DON` có phân biệt 2 thời điểm giá? |
| Có phân biệt FD nội bộ vs nhất quán liên bảng (`Q18`, `Q19`)? | [ ] | Có khẳng định nhầm "mọi 24 bảng đạt 3NF" không? |

> **Hướng dẫn dùng AI đúng quy định:** Khi Vân tự điền xong 3 bảng `HANG_HOA`, `TON_KHO`, `CHI_TIET_HOA_DON`, gửi phần chứng minh của Vân để AI **phản biện, phát hiện bước thiếu/phản ví dụ sai**, tuyệt đối không dùng bản gợi ý thay bài tự làm.
