# Hồ sơ SQL, View/Function & Hiệu năng — Mạnh (Nhóm 9 · CSDL K75)

Liên quan: **Issue #5** · Nhánh gốc: `simplify/core-system` · Nhánh làm việc: `feature/manh-sql-performance` · Nền schema: **Retail Core 021** (SQL Server 2022).

## Cấu trúc hồ sơ

| Tệp | Nội dung |
| --- | --- |
| [01-query-view-function-review.md](01-query-view-function-review.md) | Rà soát Q01–Q20 theo yêu cầu nghiệp vụ, phân tích 8 kỹ thuật SQL, kiểm tra 3 View & Function (gồm cả iTVF web), phân tích sâu Q04/Q18/Q19 và kết quả biên TC01–TC15 |
| [02-index-benchmark-plan-analysis.md](02-index-benchmark-plan-analysis.md) | Phân tích 5 Index migration 009, đối chiếu Execution Plan XML & benchmark trước/sau của 3 truy vấn, giải thích logical reads/CPU/cost, đề xuất cải tiến có căn cứ |
| [03-defense-qa.md](03-defense-qa.md) | 15 câu hỏi vấn đáp trọng tâm + đáp án ngắn gọn dựa trên số liệu thật để Mạnh tự bảo vệ |
| [evidence/edge-cases-run.txt](evidence/edge-cases-run.txt) | Log thực thi thật ngày 23/12/2026 trên `RetailCore_ManhTest_021` (SQL Server 2022 Express) |
| [manh_query_edge_cases.sql](../../../database/sqlserver/tests/manh_query_edge_cases.sql) | Script T-SQL kiểm tra trường hợp biên (chỉ chạy trên DB thử `RetailCore_ManhTest_*`, tự rollback) |

## Nguồn bằng chứng tái sử dụng (không chạy lại / không bịa số liệu)

- **Schema & SQL Server Core 020/021**: [001_foundation.sql](../../../database/sqlserver/migrations/001_foundation.sql), [008_business_queries.sql](../../../database/sqlserver/migrations/008_business_queries.sql), [008_views_functions.sql](../../../database/sqlserver/migrations/008_views_functions.sql), [009_indexes.sql](../../../database/sqlserver/migrations/009_indexes.sql), [009_benchmark.sql](../../../database/sqlserver/migrations/009_benchmark.sql), [010_security.sql](../../../database/sqlserver/migrations/010_security.sql), [021_loyalty_normalization.sql](../../../src/Retail.Web/Data/Sql/021_loyalty_normalization.sql).
- **Bằng chứng benchmark & 24 plan XML**: [benchmark.md](../../report/k75/evidence/benchmark.md) và [metrics.csv](../../report/k75/evidence/metrics.csv) (10.000 hóa đơn, 100.000 dòng chi tiết, 100.500 biến động kho).
- **Kết quả Q01–Q20 & Q04 trước đó**: [Q04-regression.sql](../../report/k75/Q04-regression.sql), [Q04-results.txt](../../report/k75/Q04-results.txt), [Q04-perf.txt](../../report/k75/Q04-perf.txt), [021.txt](../../report/k75/evidence/021.txt).
- **Ghi chú phạm vi**: Tài liệu `16–19` (mã `CBR-*`) là **đề xuất** tinh gọn từ SRS v1.0 chưa được giảng viên chốt chính thức; mọi cải tiến SQL trong hồ sơ này đều gắn nhãn **đề xuất** và **không sửa migration hoặc DB demo**.

## Cách chạy lại script kiểm tra biên

Tạo một database trống tên bắt đầu bằng `RetailCore_ManhTest_` (ví dụ `RetailCore_ManhTest_021`), áp dụng tuần tự:
1. `database/sqlserver/migrations/`: `001_foundation`, `002_seed_master_data`, `003_inbound`, `004_outbound`, `005_transfer`, `006_sales`, `007_triggers`, `008_views_functions`, `009_indexes`, `010_security`, `013_web_authentication`.
2. `src/Retail.Web/Data/Sql/`: `014` → `021` theo thứ tự tên tệp.
3. Chạy [manh_query_edge_cases.sql](../../../database/sqlserver/tests/manh_query_edge_cases.sql).

Script từ chối chạy nếu `DB_NAME()` không khớp `RetailCore_ManhTest_*` hoặc thiếu nâng cấp Core 021, và hoàn tác toàn bộ dữ liệu giả lập sau từng ca kiểm tra.

## Tóm tắt kết quả đã xác minh

- **Kiểm tra biên mới (23/12/2026)**: **15/15 PASS, 0 FAIL** trên SQL Server 2022 Express (`RetailCore_ManhTest_021`, 23 bảng, 144 cột — chưa gồm bảng kỹ thuật `WebComposeMigration` của Compose); **20/20** result set của `008_business_queries.sql` chạy không lỗi.
- **Benchmark Perf (tái sử dụng)**: Giảm logical reads **−90,96%** (`01-invoices`), **−98,46%** (`02-lines`), **−99,56%** (`03-movements`); loại hoàn toàn toán tử `Sort` và cấp phát bộ nhớ `1.024 KB` ở `03-movements`.
- **Phát hiện thật đáng chú ý** (giữ nguyên schema, ghi nhận làm điểm cộng khi vấn đáp):
  1. `Q07` dùng `CHARINDEX('/' + MaDanhMuc + '/', DuongDan)` sẽ lọc nhầm mã danh mục chứa `'/'` và bỏ sót chu trình mồ côi không có nút gốc `NULL`.
  2. `trg_HoaDon_TichDiem` chỉ khai báo `AFTER UPDATE`, nên một `INSERT` trực tiếp trạng thái `HOAN_TAT` bỏ qua tích điểm và `Q19` không phát hiện được (vì `0 = 0`).
  3. `fn_TongTienHoaDon` có `is_inlineable = True` trên SQL Server 2022 (`compat 160`), không còn mặc định bị RBAR như SQL Server cũ.
  4. `Q01` (`vw_TonKho`) và `Q06` chưa lọc `TrangThai = 1`; `Q04` dùng `INNER JOIN` nên ẩn chi nhánh 0 hóa đơn; `Q20` gom hóa đơn 0 đồng vào nhóm `PhuongThucThanhToan IS NULL`.
