# Phân tích 5 Index, Benchmark & Execution Plan — Retail Core 021

Toàn bộ số liệu dưới đây trích **nguyên bản** từ bằng chứng đã lưu: [009_indexes.sql](../../../database/sqlserver/migrations/009_indexes.sql), [009_benchmark.sql](../../../database/sqlserver/migrations/009_benchmark.sql), [benchmark.md](../../report/k75/evidence/benchmark.md), [metrics.csv](../../report/k75/evidence/metrics.csv), và 24 tệp `.sqlplan` XML (dữ liệu Perf: **10.000** hóa đơn, **100.000** dòng chi tiết, **100.500** biến động kho; SQL Server 2022 Developer `16.0.1000.6`, compatibility `160`). **Không bịa số liệu** cho 2 chỉ mục chưa đo riêng.

## 1. Phân tích chi tiết 5 Nonclustered Index (migration 009)

Cả 5 chỉ mục đã được kiểm chứng tồn tại đúng định nghĩa trên Core 021 (**TC15 PASS** trong [edge-cases-run.txt](evidence/edge-cases-run.txt)).

| # | Tên Index & Bảng | Khóa (KEY) | INCLUDE (mức lá) | Mục tiêu & truy vấn hưởng lợi | Trade-off (chi phí ghi / dung lượng) | Trạng thái đo |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `IX_HD_CN_TIME` trên `HOA_DON` | `(MaChiNhanh, ThoiGianHoanTat)` | `(MaHoaDon, TrangThai, MaKhachHang)` | Lọc hóa đơn theo chi nhánh + khoảng thời gian (`01-invoices`, `fn_WebHangBanChay`, `fn_WebBaoCaoDiem`). Đặt cột so sánh `=` (`MaChiNhanh`) trước cột khoảng (`ThoiGianHoanTat`). | Cập nhật khi tạo/hoàn tất hóa đơn (vì `ThoiGianHoanTat` đổi từ `NULL` → timestamp); không nên đặt thêm quá nhiều cột. | **Đã đo** (`before/after-*-01-invoices`) |
| 2 | `IX_CTHD_HH` trên `CHI_TIET_HOA_DON` | `(MaHangHoa)` | `(MaHoaDon, SoLuongBan, DonGiaBan)` | Tra lịch sử bán theo mã hàng (`02-lines`, `Q03`, `Q08`). Covering index giúp loại bỏ `Key Lookup` về clustered index `PK_CHI_TIET_HOA_DON`. | Bảng 100k dòng ghi nhiều khi chốt đơn; tuy nhiên mỗi dòng bán chỉ `INSERT` một lần khi lập đơn, ít `UPDATE`. | **Đã đo** (`before/after-*-02-lines`) |
| 3 | `IX_BDK_KHO_HH_TIME` trên `BIEN_DONG_KHO` | `(MaKho, MaHangHoa, ThoiGianBienDong)` | `(LoaiBienDong, SoLuongBienDong)` | Thẻ kho theo cặp `(MaKho, MaHangHoa)` sắp xếp sẵn theo thời gian (`03-movements`, `Q18`, `fn_WebNhapXuatTon`). Loại cả `Clustered Scan` lẫn `Sort`. | Bảng sổ cái **append-only** lớn nhất (100.500 dòng); tăng chi phí `INSERT` mỗi dòng nhập/xuất/chuyển/bán để đổi lấy tốc độ đọc báo cáo. | **Đã đo** (`before/after-*-03-movements`) |
| 4 | `IX_PCK_DICH_STATUS` trên `PHIEU_CHUYEN_KHO` | `(MaKhoDich, TrangThai)` | `(MaKhoNguon, ThoiGianXuat)` | Danh sách phiếu chuyển đang đến/chờ xử lý tại một kho đích cụ thể. | Bảng giao dịch tần suất thấp hơn `BIEN_DONG_KHO`; lưu ý khi lọc `TrangThai` **không kèm `MaKhoDich`** (như Q13 toàn chuỗi) sẽ không seek được. | **Chưa đo riêng** (Perf không có phiếu chuyển) |
| 5 | `IX_PN_KHO_TIME` trên `PHIEU_NHAP` | `(MaKho, ThoiGianXacNhan)` | `(MaNhaCungCap, TrangThai)` | Lọc lịch sử nhập kho theo kho và khoảng ngày xác nhận (tương tự `IX_HD_CN_TIME`). | Tần suất ghi thấp (theo lô nhập hàng); `ThoiGianXacNhan` chuyển từ `NULL` → timestamp khi xác nhận phiếu. | **Chưa đo riêng** (Perf chỉ có 5 phiếu nhập) |

> **Lưu ý về thứ tự khóa**: Nguyên tắc **Equality → Inequality (Range) → INCLUDE**. Ví dụ trong `IX_BDK_KHO_HH_TIME`, `MaKho` và `MaHangHoa` là điều kiện bằng (`=`), còn `ThoiGianBienDong` phục vụ `ORDER BY` hoặc lọc khoảng (`>=`, `<`).

## 2. Đối chiếu Benchmark & Execution Plan XML (trước / sau)

Phương pháp đo đã lưu: bỏ lượt 1 làm nóng, lấy **trung vị lượt 2–4**, `OPTION(RECOMPILE)`, `STATISTICS IO/TIME/XML ON`, cùng kết nối, không xóa cache. Số liệu chi phí trích trực tiếp từ tệp `.sqlplan` vòng 2 và 3 (hai vòng giống hệt nhau về cost & reads).

| Truy vấn | Dòng | Toán tử (Trước → Sau) | Logical reads (Trước → Sau) | SubTree Cost (Trước → Sau) | EstCPU / EstIO (Trước → Sau) | CPU ms (Trước → Sau) | Elapsed ms (Trước → Sau) | Granted Mem (Trước → Sau) |
| --- | ---: | --- | ---: | ---: | --- | ---: | ---: | ---: |
| `01-invoices` | 1.919 → 1.919 | Clustered Scan → Index Seek (`IX_HD_CN_TIME`) | **177 → 16** (**−90,96%**, 11,06× ít hơn) | **0,143171 → 0,0149154** (**−89,58%**) | CPU: 0,011157 → 0,00230896<br>IO: 0,132014 → 0,0126065 | 0 → 0 | 2 → 2 | 0 → 0 KB |
| `02-lines` | 1.000 → 1.000 | Clustered Scan → Index Seek (`IX_CTHD_HH`) | **648 → 10** (**−98,46%**, 64,80× ít hơn) | **0,589578 → 0,00817459** (**−98,61%**) | CPU: 0,110157 → 0,001257<br>IO: 0,479421 → 0,00691759 | 16 → 0 | 7 → 1 (**−85,71%**) | 0 → 0 KB |
| `03-movements` | 201 → 201 | Sort + Clustered Scan → Index Seek (`IX_BDK_KHO_HH_TIME`) | **1.124 → 5** (**−99,56%**, 224,80× ít hơn) | **1,04648 → 0,00374754** (**−99,64%**) | Scan CPU/IO: 0,110707 / 0,829792<br>Sort CPU/IO: 0,006279 / 0,011261<br>Sau: 0,000378 / 0,003369 | 0 → 0 | 9 → 0 | **1.024 → 0 KB** |

### Chi tiết kỹ thuật phát hiện từ Execution Plan XML

1. **`01-invoices`**:
   - Plan trước (`OptmLevel=TRIVIAL`, không sinh gợi ý `MissingIndex` trong XML).
   - Plan sau seek trên `(MaChiNhanh='CN01', ThoiGianHoanTat >= '2026-01-01+07:00')`, **còn `ResidualPredicate: TrangThai='HOAN_TAT'`** vì `TrangThai` nằm ở `INCLUDE` thay vì trong khóa.
   - `EstRows=1.956,32` sát `ActRows=1.919` (chênh ~1,9%).
2. **`02-lines`**:
   - Plan trước có gợi ý `MissingIndex Impact=98,6966%`: `EQUALITY:[MaHangHoa] INCLUDE:[MaHoaDon, SoLuongBan, DonGiaBan]` — **trùng khớp 100%** với `IX_CTHD_HH`.
   - Plan sau không còn `ResidualPredicate`, không có `Key Lookup` (covering hoàn chỉnh).
3. **`03-movements`**:
   - Plan trước ước lượng sai **2,24×** (`EstRows=449,45` vs `ActRows=201`), phải cấp `1.024 KB` bộ nhớ (thực dùng `16 KB`) cho toán tử `Sort`. Gợi ý `MissingIndex Impact=97,459%` của SQL Server chỉ đề xuất `EQUALITY:[MaKho, MaHangHoa] INCLUDE:[LoaiBienDong, SoLuongBienDong, ThoiGianBienDong]`.
   - `IX_BDK_KHO_HH_TIME` **tốt hơn gợi ý tự động** vì đưa `ThoiGianBienDong` lên **KEY** (cột thứ 3) → loại hoàn toàn `Sort` và `Memory Grant`, đồng thời `EstRows=201` khớp **chính xác 100%** `ActRows=201`.

> **Tệp plan XML đối chiếu**: [before-2-01-invoices.sqlplan](../../report/k75/evidence/before-2-01-invoices.sqlplan) / [after-2-01-invoices.sqlplan](../../report/k75/evidence/after-2-01-invoices.sqlplan), [before-2-02-lines.sqlplan](../../report/k75/evidence/before-2-02-lines.sqlplan) / [after-2-02-lines.sqlplan](../../report/k75/evidence/after-2-02-lines.sqlplan), [before-2-03-movements.sqlplan](../../report/k75/evidence/before-2-03-movements.sqlplan) / [after-2-03-movements.sqlplan](../../report/k75/evidence/after-2-03-movements.sqlplan).

## 3. Giải thích `logical reads`, `CPU time`, `elapsed time`, `cost` và lý do chọn Index

- **`logical reads`** (số trang dữ liệu 8 KB đọc từ buffer pool trong RAM): Chỉ số **ổn định và khách quan nhất** để đánh giá hiệu quả chỉ mục khi dữ liệu cố định và không bị nhiễu tải nền CPU/ổ đĩa. Ví dụ `1.124 → 5` nghĩa là từ đọc `~8,8 MB` xuống `~40 KB`!
- **`CPU time` (ms)**: Tổng thời gian CPU xử lý toán tử (quét, lọc, sắp xếp, gom nhóm). Giá trị `0 ms` trong bảng trên **không** có nghĩa CPU tiêu thụ bằng 0 — mà nằm dưới độ phân giải bộ đếm (`~15–16 ms` tick trên Windows / SQL Server), vì vậy không nên suy ra "giảm vô hạn lần" khi `16 → 0`.
- **`elapsed time` (ms)**: Thời gian thực (wall-clock) từ lúc bắt đầu đến khi trả xong dòng cuối cùng, chịu ảnh hưởng bởi tải nền, chờ cấp bộ nhớ, I/O và chi phí mạng/trả dòng. Ở `01-invoices`, dù reads giảm **11,06×** (177 → 16), `elapsed` trung vị vẫn `2 ms` vì cả 1.919 dòng đều phải duyệt/trả về client trong buffer pool RAM đã ấm (không tốn physical I/O).
- **`Estimated Subtree Cost`**: Đơn vị chi phí ước lượng **nội bộ của Query Optimizer** (không phải giây/ms!), kết hợp `EstIO` và `EstCPU` để so sánh các kế hoạch khác nhau của cùng truy vấn. Giảm **89,58% / 98,61% / 99,64%** phản ánh đúng việc giảm số trang I/O logic và bỏ toán tử `Sort`.
- **Lý do chọn từng thiết kế Index**:
  - **Không tạo clustered index mới** vì 3 bảng đã có khóa chính tự nhiên/identity phù hợp làm clustered key (`PK_HOA_DON`, `PK_CHI_TIET_HOA_DON`, `PK_BIEN_DONG_KHO`).
  - Dùng **`INCLUDE` (covering)** để SQL Server lấy đủ cột ngay tại trang lá, tránh `Key Lookup` ngẫu nhiên (với 1.000 dòng như `02-lines`, nếu không covering có thể phải tốn ~3.000+ logical reads chỉ để lookup!).
  - Đưa **`ThoiGianBienDong` vào KEY** ở `IX_BDK_KHO_HH_TIME` để tận dụng thứ tự vật lý B-Tree, triệt tiêu toán tử `Sort`.

## 4. Đề xuất cải tiến có căn cứ (trạng thái: **đề xuất**, chưa áp dụng migration)

| Ưu tiên | Hạng mục | Căn cứ bằng chứng | Đề xuất cụ thể | Rủi ro / chi phí |
| --- | --- | --- | --- | --- |
| Cao | `Q19` & `trg_HoaDon_TichDiem` | **TC12 PASS**: `INSERT` thẳng `HOAN_TAT` bỏ qua trigger `AFTER UPDATE`, `Q19` trả rỗng (`0=0`). | Bổ sung truy vấn đối soát **hóa đơn hoàn tất ↔ `LICH_SU_DIEM`** kiểm tra cả số dòng thiếu và công thức `FLOOR(SoTienThanhToan/10000.0)`; cân nhắc mở rộng trigger sang `AFTER INSERT, UPDATE` hoặc chặn `INSERT` thẳng `HOAN_TAT` qua `CHECK`/thủ tục. | Rất thấp (truy vấn kiểm toán chỉ đọc); mở rộng trigger cần kiểm thử lại hồi quy bán hàng. |
| Cao | `Q07` CTE đệ quy | **TC04 PASS**: mã `'TCA/TCB'` bị loại nhầm và chu trình mồ côi `CYC1↔CYC2` bị ẩn. | Dùng delimiter an toàn/JSON array hoặc `hierarchyid` / chặn ký tự phân tách `'/'` khi tạo `MaDanhMuc`; bổ sung truy vấn kiểm toán phát hiện nút có `MaDanhMucCha` không đi tới gốc `NULL`. | Thấp; không đổi dữ liệu hiện hành nếu chỉ thêm kiểm toán. |
| Trung bình | `IX_HD_CN_TIME` | Plan `after-2-01-invoices.sqlplan` còn `ResidualPredicate` trên `TrangThai`. | Đánh giá đặt `(MaChiNhanh, TrangThai, ThoiGianHoanTat)` hoặc **filtered index** `WHERE TrangThai = 'HOAN_TAT'` khi tỷ lệ hóa đơn `NHAP`/`HUY` tăng cao. | Cần benchmark lại trước/sau trên dữ liệu có nhiều `NHAP`/`HUY`; tăng chi phí duy trì khi cập nhật `TrangThai`. |
| Trung bình | `Q04`, `Q06`, `Q01`, `Q20` | **TC02, TC03, TC13, TC14**: lệch yêu cầu báo cáo biên. | `Q04`: dùng `LEFT JOIN` nếu cần hiện chi nhánh 0đ; `Q06`: lọc `TrangThai=1` và viết lại bằng `AVG() OVER()` cho 1 lượt quét; `Q20`: dùng `COALESCE(PhuongThucThanhToan, 'KHONG_CO_0_DONG')`. | Không đổi schema; nên chốt với nhóm trước khi sửa câu báo cáo. |
| Trung bình | `IX_PCK_DICH_STATUS` & `IX_PN_KHO_TIME` | Chưa có benchmark Perf cho chuyển kho & nhập kho. | Tạo fixture Perf riêng (ví dụ 5.000 phiếu chuyển và 5.000 phiếu nhập) trên DB thử mới để đo trước/sau thực tế. | Chỉ tốn công chạy test cô lập; không động DB demo. |
| Thấp | `Q15` / `fn_TongTienHoaDon` | `is_inlineable = True` ở SQL Server 2022 (`compat 160`). | Giữ nguyên hoặc cung cấp thêm biến thể `GROUP BY` / iTVF để đảm bảo hiệu năng ổn định cả trên phiên bản SQL Server cũ hoặc khi gọi trong truy vấn phức tạp. | Thấp. |
