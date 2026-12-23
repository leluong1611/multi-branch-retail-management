# Rà soát Q01–Q20, View & Function — Retail Core 021

Nguồn đối chiếu: [008_business_queries.sql](../../../database/sqlserver/migrations/008_business_queries.sql), [008_views_functions.sql](../../../database/sqlserver/migrations/008_views_functions.sql), [010_security.sql](../../../database/sqlserver/migrations/010_security.sql), [17-core-business-rules-proposal.md](../../requirements/17-core-business-rules-proposal.md) (trạng thái: **đề xuất**), và log thực thi [edge-cases-run.txt](evidence/edge-cases-run.txt).

## 1. Rà soát 20 truy vấn Q01–Q20

| Mã | Mục tiêu nghiệp vụ (đối chiếu CBR/CORE) | Kỹ thuật chính & điều kiện lọc | Dòng mẫu Perf ([Q01–Q20](../../report/k75/evidence/)) | Dòng seed 021 | Trường hợp biên / lưu ý cần nắm |
| --- | --- | --- | --- | --- | --- |
| Q01 | Tồn kho theo chi nhánh–kho–mặt hàng (CBR-07, CORE-08) | Đọc `vw_TonKho` (`JOIN` 3 bảng `TON_KHO`, `KHO_HANG`, `HANG_HOA`) | 500 | 500 | Dùng `SELECT *`; gồm cả hàng/kho/chi nhánh `TrangThai=0`; ẩn mặt hàng chưa có dòng `TON_KHO`. |
| Q02 | Doanh thu theo ngày địa phương (CBR-18/19, CORE-17) | Đọc `vw_DoanhThuNgay` (`SWITCHOFFSET` `+07:00`, `TrangThai='HOAN_TAT'`) | >0 (theo ngày) | 0 | `COUNT_BIG(*)` an toàn nhờ `UQ_THANH_TOAN_MaHoaDon` (1–1); gồm hóa đơn 0đ; `CONVERT(date, SWITCHOFFSET(...))` cản trở seek theo ngày. |
| Q03 | Hàng chưa có bán hoàn tất (báo cáo phân tích) | `LEFT JOIN` 3 bảng, `a.TrangThai='HOAN_TAT'` đặt trong `ON`, `HAVING COUNT(a.MaHoaDon)=0` | 0 (Perf bán hết 100 HH) | 100 | **Bẫy chính**: chuyển điều kiện sang `WHERE` sẽ làm mất hàng chỉ có hóa đơn `NHAP`/`HUY` (**TC01 PASS**). Phát cảnh báo ANSI 8153. |
| Q04 | Doanh thu hoàn tất theo chi nhánh (CORE-17) | `JOIN` 3 bảng (`CHI_NHANH`, `HOA_DON`, `THANH_TOAN`), `GROUP BY MaChiNhanh, TenChiNhanh` | 5 dòng (mỗi CN 396.500.000đ) | 0 | Đã sửa gộp trùng tên ở `22cd623`; dùng `INNER JOIN` nên ẩn chi nhánh 0 hóa đơn (**TC02 PASS**). |
| Q05 | Khách thành viên có điểm dương (CBR-21/22, CORE-16) | `WHERE SoDiemHienCo > 0` trên `KHACH_HANG` | 500 (mẫu đầu 180 điểm) | 0 | `CK_KH_DIEM` đảm bảo `>=0`; loại khách 0 điểm; chưa có `ORDER BY`. |
| Q06 | Hàng có giá cao hơn TB danh mục | Truy vấn con tương quan `AVG(x.GiaBan)` theo `MaDanhMuc` | >0 (`HH005`, `HH006`...) | 41 | Dùng `>` nên danh mục đồng giá trả 0; gồm cả hàng ngừng bán làm lệch TB danh mục (**TC03 PASS**). `AVG(decimal(18,0))` giữ độ chính xác `decimal(38,6)`. |
| Q07 | Cây danh mục đa cấp (CBR-23, CORE-05) | CTE đệ quy từ `MaDanhMucCha IS NULL`, `CHARINDEX` chặn lặp, `MAXRECURSION 100` | 10 | 10 | **2 hạn chế thật (TC04 PASS)**: (1) mã chứa `'/'` (vd `TCA/TCB`) bị lọc nhầm; (2) chu trình mồ côi `CYC1↔CYC2` không có gốc `NULL` bị bỏ sót. |
| Q08 | Xếp hạng hàng bán chạy (CORE-17) | `SUM(CONVERT(bigint,...))` + `DENSE_RANK() OVER` | 100 (tất cả `Hang=1`, SL=1000) | 0 | `bigint` chống tràn `int`; đồng hạng không nhảy bậc (`DENSE_RANK` khác `RANK`, **TC05 PASS**); ẩn hàng bán 0 cái. |
| Q09 | Khách chưa mua hoàn tất | `NOT EXISTS` tương quan trên `HOA_DON` (`TrangThai='HOAN_TAT'`) | 0 | 500 | An toàn với khách lẻ `MaKhachHang IS NULL` — khác `NOT IN` sẽ trả rỗng toàn bộ (**TC06 PASS**). |
| Q10 | Hàng còn tồn ở mọi kho đang hoạt động | Phép chia quan hệ (2 lớp `NOT EXISTS`) + chốt `EXISTS` | 100 | 0 | Có chốt chống **chân lý rỗng** khi 0 kho hoạt động (**TC07 PASS**); chưa lọc `HANG_HOA.TrangThai=1` và `CHI_NHANH.TrangThai=1`. |
| Q11 | Tổng nhập đã xác nhận theo kho (CBR-09, CORE-09) | `JOIN` `PHIEU_NHAP` + chi tiết, `TrangThai='XAC_NHAN'`, `GROUP BY MaKho` | 5 (100.000/kho) | 0 | Loại `NHAP`/`HUY`; `bigint` chống tràn; ẩn kho chưa có phiếu nhập xác nhận. |
| Q12 | Tổng xuất đã xác nhận theo kho (CBR-10, CORE-10) | `JOIN` `PHIEU_XUAT` + chi tiết, `TrangThai='XAC_NHAN'`, `GROUP BY MaKho` | 0 (Perf không tạo phiếu xuất) | 0 | Tương tự Q11. |
| Q13 | Phiếu chuyển đang xử lý (CBR-13/14, CORE-12/13) | `WHERE TrangThai IN ('DANG_CHUYEN','CHO_XU_LY')` | 0 (Perf không tạo chuyển) | 0 | Nếu lọc toàn chuỗi không kèm `MaKhoDich`, không tận dụng được seek trên `IX_PCK_DICH_STATUS`. |
| Q14 | Chi tiết chênh lệch chuyển kho (CBR-15, CORE-13) | `JOIN` 3 bảng `CHENH_LECH_CHUYEN_KHO`, `CHI_TIET_CHUYEN_KHO`, `PHIEU_CHUYEN_KHO` | 0 | 0 | Trả cả `CHO_XU_LY` lẫn `DA_XU_LY`; thiếu cột `SoLuongThucGui`/`SoLuongThucNhan` để đối chiếu trực tiếp. |
| Q15 | Tổng tiền từng hóa đơn | Gọi hàm vô hướng `dbo.fn_TongTienHoaDon(MaHoaDon)` | 10.000 | 0 | Không lọc `TrangThai='HOAN_TAT'` (gồm cả `NHAP`/`HUY`); hóa đơn rỗng/mã sai trả `0` (**TC08 PASS**). `is_inlineable = True` trên SQL Server 2022. |
| Q16 | Lịch sử giá `HH001` (CBR-04, CORE-06) | Temporal table `FOR SYSTEM_TIME ALL` | 1 | 1 | Mốc thời gian là **UTC (`datetime2`)**, không phải `+07:00`; dòng hiện hành có `SysEndTime='9999-12-31 23:59:59.9999999'` (**TC09 PASS**). |
| Q17 | Doanh thu lũy kế theo chi nhánh | Window `SUM(DoanhThu) OVER (PARTITION BY MaChiNhanh ORDER BY Ngay ROWS UNBOUNDED PRECEDING)` | theo ngày | 0 | Dùng `ROWS` (chính xác và nhẹ hơn `RANGE` mặc định); reset lũy kế theo từng `MaChiNhanh`; bỏ qua ngày không phát sinh giao dịch. |
| Q18 | Đối soát tồn kho với sổ biến động (CBR-06/07) | `LEFT JOIN` `TON_KHO` → `BIEN_DONG_KHO`, `HAVING` so sánh `SoLuongTon` vs `SUM` | 0 (khớp) | 0 | Rỗng = khớp; giả định tồn đầu = 0; tồn 0 không biến động không báo giả (**TC11 PASS**); cảnh báo 8153 khi `SUM` gặp `NULL`. |
| Q19 | Đối soát điểm thành viên (CBR-21/22) | `LEFT JOIN` `KHACH_HANG` → `LICH_SU_DIEM`, `HAVING` so sánh `SoDiemHienCo` vs `SUM` | 0 (khớp) | 0 | Tương thích Core 021 (không dùng `LoaiBienDong`); **điểm mù thật**: bỏ sót hóa đơn ≥10.000đ `INSERT` thẳng `HOAN_TAT` (**TC12 PASS**). |
| Q20 | Thống kê phương thức thanh toán (CBR-18) | `JOIN` `THANH_TOAN` + `HOA_DON` (`HOAN_TAT`), `GROUP BY PhuongThucThanhToan` | 1 (`TIEN_MAT`, 10.000, 1.982.500.000đ) | 0 | Hóa đơn hoàn tất 0đ bị ràng buộc `CK_TT_PHUONGTHUC` ép `PhuongThucThanhToan IS NULL` → sinh dòng nhóm `NULL` (**TC13 PASS**). |

## 2. Phân tích 8 kỹ thuật SQL bắt buộc

| Kỹ thuật | Đại diện | Cơ chế & lý do kỹ thuật | Điểm dễ sai khi bảo vệ |
| --- | --- | --- | --- |
| `JOIN` (≥ 3 bảng) | Q01, Q04, Q14 | Kết hợp bảng giao dịch với bảng danh mục để lấy tên, chi nhánh, kho, giá hiện tại. | Không kiểm tra bản số (`1–1` vs `1–n`) dễ bị nhân đôi doanh thu (fan-out). Ở Q04 an toàn vì `UQ_THANH_TOAN_MaHoaDon` đảm bảo mỗi hóa đơn tối đa 1 dòng thanh toán. |
| `OUTER JOIN` | Q03, Q18, Q19 | Giữ dòng bên trái ngay cả khi không có giao dịch khớp bên phải (`NULL`). | Đặt bộ lọc trạng thái của bảng bên phải vào `WHERE` biến `LEFT JOIN` thành `INNER JOIN`. |
| `GROUP BY` | Q04, Q08, Q11, Q12, Q18, Q19, Q20 | Gom nhóm theo khóa định danh duy nhất (vd `MaChiNhanh`, `MaKho`, `MaKhachHang`) trước khi tổng hợp. | Nhóm theo thuộc tính không duy nhất như `TenChiNhanh` làm gộp nhầm dữ liệu. |
| `HAVING` | Q03, Q18, Q19 | Lọc **sau** khi đã tổng hợp (`COUNT`, `SUM`). `WHERE` lọc **trước** khi gom nhóm nên không gọi được hàm tổng hợp. | Nhầm `COUNT(*)` (đếm cả dòng `NULL` từ `LEFT JOIN` → luôn `>=1`) với `COUNT(a.MaHoaDon)` (đếm dòng khớp → `=0`). |
| Truy vấn con tương quan | Q06 | Với mỗi dòng `h`, truy vấn con tính `AVG(GiaBan)` theo đúng `h.MaDanhMuc`. | Dễ đọc nhưng có thể quét lặp nếu dữ liệu lớn; có thể viết lại bằng `AVG(GiaBan) OVER (PARTITION BY MaDanhMuc)` (**đề xuất**). |
| CTE đệ quy | Q07 | Phần neo (`MaDanhMucCha IS NULL`) `UNION ALL` phần đệ quy; lưu `DuongDan` chống lặp, `MAXRECURSION 100` chặn tràn độ sâu. | Phải hiểu 2 hạn chế trong **TC04**: va chạm ký tự phân tách `'/'` và chu trình mồ côi không có gốc `NULL`. |
| Hàm cửa sổ | Q08, Q17 | `DENSE_RANK()` xếp hạng sau `GROUP BY`; `SUM(...) OVER (PARTITION BY ... ORDER BY ... ROWS UNBOUNDED PRECEDING)` tính lũy kế mà **không làm mất dòng chi tiết**. | Nhầm `GROUP BY` (thu gọn dòng) với `OVER()` (giữ nguyên dòng); quên phân biệt `DENSE_RANK` vs `RANK` vs `ROW_NUMBER` và `ROWS` vs `RANGE`. |
| `NOT EXISTS` (và chia quan hệ) | Q09, Q10 | Kiểm tra tồn tại theo logic 2 giá trị (TRUE/FALSE), dừng sớm (short-circuit) ngay khi gặp dòng khớp đầu tiên. | `NOT IN` bị lỗi logic 3 giá trị khi tập con chứa `NULL` (`x NOT IN (1, NULL)` → `UNKNOWN`). Ở Q10 phải có chốt `EXISTS` chống chân lý rỗng. |

## 3. Kiểm tra 3 View và các Function hiện có

### 3.1 Ba View trong [008_views_functions.sql](../../../database/sqlserver/migrations/008_views_functions.sql)

| View | Bảng nguồn & logic | Quyền ([010_security.sql](../../../database/sqlserver/migrations/010_security.sql)) | Nhận xét & kết quả kiểm tra |
| --- | --- | --- | --- |
| `dbo.vw_TonKho` | `TON_KHO` ⋈ `KHO_HANG` ⋈ `HANG_HOA` | `db_app`: `SELECT` (chặn `db_readonly`) | Chưa lọc `TrangThai=1`; hiển thị cả hàng ngừng kinh doanh (**TC14 PASS**: `inTonKho=1`). |
| `dbo.vw_DoanhThuNgay` | `HOA_DON` ⋈ `THANH_TOAN`, `TrangThai='HOAN_TAT'`, `SWITCHOFFSET(...,'+07:00')` | `db_app`: `SELECT` (chặn `db_readonly`) | Quy đúng mốc `2026-06-15 18:30 UTC` sang ngày VN `2026-06-16` (**TC10 PASS**). Dùng `GROUP BY` theo biểu thức hàm ngày nên khó seek khoảng ngày. |
| `dbo.vw_DanhMucCongKhai` | `HANG_HOA` ⋈ `DANH_MUC`, lọc `h.TrangThai=1` | `db_app` & `db_readonly`: `SELECT` | **View giới hạn dữ liệu theo quyền**: ẩn hàng ngừng KD (`inPublic=0`), ẩn tồn kho, doanh thu, giá nhập. `db_readonly` bị chặn đọc `vw_TonKho`, `vw_DoanhThuNgay`, `HANG_HOA` (**TC14 PASS**). |

### 3.2 Function nền (migration 008) & iTVF tầng Web (014–020)

| Nhóm | Function | Loại | Chức năng & nhận xét kiểm tra |
| --- | --- | --- | --- |
| Tính tổng tiền | `dbo.fn_TongTienHoaDon(@MaHoaDon)` | Scalar UDF | Cộng `SUM(CONVERT(decimal(38,0), SoLuongBan)*DonGiaBan)`, `COALESCE(...,0)`. Hóa đơn rỗng/mã sai trả `0` (**TC08 PASS**). `is_inlineable = True` trên SQL Server 2022 (`compat 160`). |
| Tra giá lịch sử | `dbo.fn_GiaTaiThoiDiem(@MaHangHoa, @ThoiDiemUTC)` | Inline TVF | Đọc `HANG_HOA FOR SYSTEM_TIME AS OF @ThoiDiemUTC`. Bắt buộc truyền **UTC** (`datetime2`). **TC09 PASS** (mốc trước trả `12.000`, giá mới `13.000`). |
| Báo cáo & phân quyền Web ([014–020](../../../src/Retail.Web/Data/Sql/)) | `fn_WebTonKho`, `fn_WebBienDong`, `fn_WebNhapXuatTon`, `fn_WebHangBanChay`, `fn_WebBaoCaoDiem`, `fn_WebHangDangChuyen`, `fn_WebChuyenKho`, `fn_WebChiTietChuyen`, `fn_WebHoaDon`, `fn_WebChiTietHoaDon`, `fn_WebPhieuKho`, `fn_WebDongPhieuKho`, `fn_WebDanhSach`, `fn_WebDiem`, `fn_WebPhien`, `fn_WebChiNhanhTaiKhoan`, `fn_WebUiOptions`, `fn_WebGiaGanNhat` | Inline TVF | Toàn bộ dùng `Inline TVF` nên SQL Optimizer có thể gộp trực tiếp vào kế hoạch thực thi (không bị overhead scalar UDF) và áp phạm vi vai trò (`VT02` toàn chuỗi, `VT03/VT04` theo chi nhánh, `VT05` chỉ thấy hàng đang bán tồn >0 ở `fn_WebTonKho`). Lưu ý: `fn_WebNhapXuatTon` dùng `OUTER APPLY` lọc `MaKho`, `MaHangHoa`, `ThoiGianBienDong >= @start` — khớp trực tiếp khóa `IX_BDK_KHO_HH_TIME`! |

## 4. Phân tích Q04 khi hai chi nhánh trùng tên

Trong dữ liệu thực tế, hai chi nhánh hoàn toàn có thể đặt trùng tên (ví dụ cùng là `Retail Trùng Tên`, nhưng `MaChiNhanh` khác nhau — `PK_CHI_NHANH` chỉ đảm bảo duy nhất theo `MaChiNhanh`, **không** có `UNIQUE` trên `TenChiNhanh`).

- **Truy vấn cũ** (`GROUP BY c.TenChiNhanh`): gộp chung `TC_CN_A` (10.000 + 5.000 = 15.000; bỏ qua nháp 800.000) và `TC_CN_B` (30.000) thành **1 dòng duy nhất = 45.000** (bằng chứng gốc: [Q04-results.txt](../../report/k75/Q04-results.txt), tái kiểm **TC02 PASS**).
- **Truy vấn sau sửa `22cd623`** (`GROUP BY c.MaChiNhanh, c.TenChiNhanh`): tách đúng **2 dòng** (`TC_CN_A = 15.000`, `TC_CN_B = 30.000`). Trên Perf trả đủ 5 chi nhánh, mỗi chi nhánh `396.500.000` đồng ([Q04-perf.txt](../../report/k75/Q04-perf.txt)).
- **Trường hợp biên còn lại**: `INNER JOIN` ẩn chi nhánh chưa có hóa đơn hoàn tất (`TC_CN_C = 0`). Nếu báo cáo yêu cầu hiển thị cả chi nhánh 0 doanh thu, đổi sang `LEFT JOIN` với `h.TrangThai = 'HOAN_TAT'` đặt trong `ON` và `COALESCE(SUM(t.SoTienThanhToan), 0)` (**đề xuất**).

## 5. Phân tích Q18 và Q19 đối soát tồn kho và điểm

### 5.1 Q18 — Đối soát tồn kho (`TON_KHO` vs `BIEN_DONG_KHO`)

- Nguyên lý: `SoLuongTon` (ảnh chụp số dư hiện tại) phải bằng tổng đại số `SUM(SoLuongBienDong)` (nhập/nhận chuyển dương, xuất/xuất chuyển/bán âm), giả định tồn đầu kỳ = `0`.
- An toàn tràn số & NULL: `CONVERT(bigint, ...)` tránh tràn `int`; `COALESCE(..., 0)` xử lý dòng `TON_KHO` chưa có biến động (**TC11 PASS**: tồn 0 không báo giả, tồn 5 thiếu biến động bị bắt đúng 1 dòng).
- Giới hạn cần nói rõ khi bảo vệ:
  1. `LEFT JOIN` chỉ đủ khi `FK_BDK_TONKHO` còn `WITH CHECK` (trusted). Nếu phục hồi lỗi mất dòng `TON_KHO` nhưng còn `BIEN_DONG_KHO`, cần `FULL OUTER JOIN`.
  2. Q18 mới đối chiếu **số dư ↔ sổ biến động**, chưa đối chiếu **sổ biến động ↔ chứng từ gốc** (`CHI_TIET_PHIEU_NHAP/XUAT/CHUYEN_KHO/HOA_DON`).

### 5.2 Q19 — Đối soát điểm tích lũy (`KHACH_HANG` vs `LICH_SU_DIEM`)

- Nguyên lý: `SoDiemHienCo` phải bằng `SUM(SoDiemThayDoi)` trong `LICH_SU_DIEM` (Core 021 đã bỏ cột hằng `LoaiBienDong`; Q19 **không** dẫn chiếu cột này nên tương thích hoàn toàn với cả 020 và 021 — xác minh trong **TC12** và [021.txt](../../report/k75/evidence/021.txt)).
- **Điểm mù thật phát hiện bởi TC12**:
  - `Q19` bắt được khi sửa lệch trực tiếp `SoDiemHienCo` (`DRFT=1`).
  - Nhưng `trg_HoaDon_TichDiem` ([007_triggers.sql](../../../database/sqlserver/migrations/007_triggers.sql)) chỉ khai báo **`AFTER UPDATE`**. Nếu dữ liệu bị `INSERT` thẳng trạng thái `HOAN_TAT` (hoặc trigger từng bị tắt), cả `SoDiemHienCo` lẫn `LICH_SU_DIEM` đều không được ghi → `0 = 0` → **`Q19` trả rỗng và bỏ sót!**
  - Q19 cũng không kiểm tra công thức điểm `FLOOR(SoTienThanhToan / 10000.0)` hay hóa đơn khách lẻ bị tích nhầm điểm.
  - Truy vấn đối soát bổ sung đã kiểm chứng trong **TC12** bắt đúng dòng hóa đơn `25.000đ` thiếu `LICH_SU_DIEM`.

## 6. Ghi chú môi trường & kết quả kiểm tra biên mới

Xem log đầy đủ tại [edge-cases-run.txt](evidence/edge-cases-run.txt): SQL Server 2022 Express `16.0.1000.6`, DB cô lập `RetailCore_ManhTest_021` (23 bảng, 144 cột, đã xóa sau khi chạy), **TC01–TC15: 15/15 PASS, 0 FAIL**, **Q01–Q20: 20/20 result set không lỗi**.
