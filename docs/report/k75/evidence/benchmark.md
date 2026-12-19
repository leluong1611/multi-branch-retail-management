# So sánh trước và sau migration 009

SQL Server 2022 Developer 16.0.1000.6 Windows 10 Pro, compatibility 160, 12 CPU logic và 16.400.664 KB RAM máy chủ. Xem validation.log. benchmark.ps1 tạo RetailCore_AuditPerf_fb6cd86c riêng, dựng 001–008, nạp 011 rồi chạy ba SELECT theo thứ tự cố định. Chỉ thêm bộ index 009 sau pha đầu. Cùng kết nối đo, OPTION(RECOMPILE), STATISTICS IO, TIME, XML đều bật. Không xóa cache. Bỏ lượt 1 mỗi pha để làm nóng, lấy trung vị lượt 2–4. Lúc nạp dữ liệu có chờ cấp bộ nhớ. Không kiểm soát được tải nền.

| Truy vấn | Dòng | Logical reads | CPU ms | Elapsed ms | Trước | Sau |
| --- | --- | --- | --- | --- | --- | --- |
| 01-invoices | 1919 → 1919 | 177 → 16 | 0 → 0 | 2 → 2 | Clustered Index Scan | Index Seek |
| 02-lines | 1000 → 1000 | 648 → 10 | 16 → 0 | 7 → 1 | Clustered Index Scan | Index Seek |
| 03-movements | 201 → 201 | 1124 → 5 | 0 → 0 | 9 → 0 | Sort, Clustered Index Scan | Index Seek |

B1 lọc hóa đơn đã hoàn tất CN01 từ đầu 2026 theo IX_HD_CN_TIME. B2 lấy các dòng HH001 theo IX_CTHD_HH. B3 lấy biến động KH01 và HH001 theo thứ tự thời gian với IX_BDK_KHO_HH_TIME. Cột INCLUDE cho phép lấy thêm dữ liệu tại lá. Số trang đọc giảm ở cả ba. Không suy ra tăng tốc khi elapsed bằng nhau. Thời gian 0 ms nằm dưới độ phân giải hoặc do cách tính thời gian CPU.

Dùng metrics.csv cho báo cáo. Cột CPU của summary.csv và bench.log ban đầu đọc khối SET đầu tiên, nên đã tính lại CPU và elapsed từ khối Execution Times ngay sau Table trong từng log. Không cộng thời gian compile. Tất cả 24 XML có bộ đếm thực thi.

| Plan | Dòng | Reads | CPU ms | Elapsed ms | Toán tử |
| --- | --- | --- | --- | --- | --- |
| [before-1-01-invoices](before-1-01-invoices.sqlplan) | 1919 | 177 | 0 | 22 | Clustered Index Scan |
| [before-1-02-lines](before-1-02-lines.sqlplan) | 1000 | 648 | 0 | 7 | Clustered Index Scan |
| [before-1-03-movements](before-1-03-movements.sqlplan) | 201 | 1124 | 16 | 10 | Sort, Clustered Index Scan |
| [before-2-01-invoices](before-2-01-invoices.sqlplan) | 1919 | 177 | 0 | 2 | Clustered Index Scan |
| [before-2-02-lines](before-2-02-lines.sqlplan) | 1000 | 648 | 0 | 7 | Clustered Index Scan |
| [before-2-03-movements](before-2-03-movements.sqlplan) | 201 | 1124 | 0 | 9 | Sort, Clustered Index Scan |
| [before-3-01-invoices](before-3-01-invoices.sqlplan) | 1919 | 177 | 0 | 2 | Clustered Index Scan |
| [before-3-02-lines](before-3-02-lines.sqlplan) | 1000 | 648 | 16 | 7 | Clustered Index Scan |
| [before-3-03-movements](before-3-03-movements.sqlplan) | 201 | 1124 | 0 | 9 | Sort, Clustered Index Scan |
| [before-4-01-invoices](before-4-01-invoices.sqlplan) | 1919 | 177 | 0 | 2 | Clustered Index Scan |
| [before-4-02-lines](before-4-02-lines.sqlplan) | 1000 | 648 | 16 | 6 | Clustered Index Scan |
| [before-4-03-movements](before-4-03-movements.sqlplan) | 201 | 1124 | 16 | 8 | Sort, Clustered Index Scan |
| [after-1-01-invoices](after-1-01-invoices.sqlplan) | 1919 | 16 | 0 | 2 | Index Seek |
| [after-1-02-lines](after-1-02-lines.sqlplan) | 1000 | 10 | 0 | 1 | Index Seek |
| [after-1-03-movements](after-1-03-movements.sqlplan) | 201 | 5 | 0 | 9 | Index Seek |
| [after-2-01-invoices](after-2-01-invoices.sqlplan) | 1919 | 16 | 0 | 2 | Index Seek |
| [after-2-02-lines](after-2-02-lines.sqlplan) | 1000 | 10 | 0 | 1 | Index Seek |
| [after-2-03-movements](after-2-03-movements.sqlplan) | 201 | 5 | 0 | 1 | Index Seek |
| [after-3-01-invoices](after-3-01-invoices.sqlplan) | 1919 | 16 | 0 | 2 | Index Seek |
| [after-3-02-lines](after-3-02-lines.sqlplan) | 1000 | 10 | 0 | 1 | Index Seek |
| [after-3-03-movements](after-3-03-movements.sqlplan) | 201 | 5 | 0 | 0 | Index Seek |
| [after-4-01-invoices](after-4-01-invoices.sqlplan) | 1919 | 16 | 0 | 2 | Index Seek |
| [after-4-02-lines](after-4-02-lines.sqlplan) | 1000 | 10 | 0 | 1 | Index Seek |
| [after-4-03-movements](after-4-03-movements.sqlplan) | 201 | 5 | 0 | 0 | Index Seek |


