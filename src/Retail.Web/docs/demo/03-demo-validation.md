# Bằng chứng kiểm tra

[validate.sql](../../scripts/demo/validate.sql) chạy DBCC CHECKDB, CHECKCONSTRAINTS và đếm vi phạm. PK/UNIQUE và FK được kiểm tra bằng ràng buộc đang hoạt động, trạng thái tin cậy và DBCC. Kiểm tra riêng thanh toán, điểm, sổ theo từng dòng, tổng thu theo chi nhánh và tồn chạy theo thời gian.

| Phép kiểm | Số lỗi |
| --- | --- |
| FK/check disabled or untrusted | 0 |
| Disabled triggers | 0 |
| Duplicate phones | 0 |
| Disabled unique indexes | 0 |
| Stock vs ledger | 0 |
| Negative stock over time | 0 |
| Invoice/payment/lines | 0 |
| Sale movements | 0 |
| Points per invoice | 0 |
| Points balance | 0 |
| Empty receipts | 0 |
| Empty dispatches | 0 |
| Empty transfers | 0 |
| Inbound proof | 0 |
| Outbound proof | 0 |
| Transfer proof | 0 |
| Revenue vs detail | 0 |
| Runtime privilege | 0 |

- [Bản chính](logs/validation.txt) và [bản phục hồi](logs/restore-check.txt) đều đạt. [So sánh](logs/restore-comparison.txt) khớp đầu ra inventory, không phải so từng byte database.
- [Testcontainers](logs/testcontainers.txt) chạy dotnet test tests/Retail.SqlTests --no-restore trong SQL Server dùng riêng, 28/28 đạt. Chỉ trích tên và kết quả từ TRX.
- [HTTP](logs/http.txt) chạy tests/http-smoke.ps1 với bản sao đổi project, cổng 5117, đường dẫn và tệp tài khoản trong môi trường thử. Bao gồm giao dịch ghi, phân quyền, kiểm tra CSRF, tài khoản và Swagger. [Ảnh chụp số liệu QA](logs/qa-state.txt) theo tests/ux-preservation.sql thuộc bản thử này.
- [Edge](logs/edge.txt) chạy tests/browser-layout.mjs trên bản phục hồi ở 5118, đổi đường dẫn tệp tài khoản và tăng thời gian chờ. Có kiểm thử POS và ba kích thước màn hình.
- [Bản phục hồi](logs/ui-5118.txt) và [web demo](logs/ui-5116.txt) chạy kiểm tra đọc theo tests/ux-readonly.ps1. scripts/demo/check-ui.ps1 đổi thông tin fixture theo số liệu 14/12 và scripts/demo/pages.ps1 kiểm tra thêm bảng có dữ liệu. Cần cả hai cổng khi chạy lại nguyên bộ này. Hai cổng QA đã dừng sau thử nghiệm. Không mặc định số tồn, doanh thu và giờ temporal này cho lần rebuild khác.
- [Phục hồi fixture](logs/recovery-fixture.txt) chạy tests/recovery-audit.sql trong SQL demo trên cặp database tạm độc lập. [Lịch sử giá UTC](logs/seed.txt) có giá trước, sau và min/max giá dòng bán.
