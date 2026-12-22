# Nghiệm thu bộ dữ liệu demo

| Phạm vi | Kết quả | Căn cứ |
|---|---|---|
| Tách môi trường và migration 020 | PASS | retailcore-demo, [18 migration](logs/migrations.txt), cổng 5116 |
| Quy mô và sáu tháng giao dịch | PASS | 01 và inventory.txt |
| Tồn, chứng từ, thanh toán, doanh thu, điểm | PASS | 03, 18 phép kiểm không có sai lệch |
| Chuyển kho | PASS | 04, có nháp, đang đi, chờ xử lý, đủ và thiếu |
| Tài khoản và quyền | PASS | 5 vai trò trên web, giới hạn chi nhánh và thử truy cập bị từ chối |
| Temporal | PASS | 5 mặt hàng đổi giá thật, không dựng lùi 6 tháng |
| Website, Testcontainers và Edge | PASS | 03, phiên bản fixture riêng |
| Backup, phục hồi sang catalog mới và kiểm tra web bản phục hồi | PASS | 05 |
| Chuyển hẳn cổng 5116 sang bản phục hồi, rebuild lần hai | NOT RUN | Giữ nguyên bản demo mới tạo, kiểm tra phục hồi trên 5118 |
| Hủy phiếu chuyển | NOT RUN | Không có thao tác hủy tương ứng trong Core hiện tại |

Không có FAIL còn mở trong các ca đã chạy. Không thay đổi mã backend, UI, SRS, schema Core hoặc bộ benchmark. Không chạy lại benchmark. Các số liệu là giao dịch mô phỏng, không phải dữ liệu kinh doanh thật. Các khoảng thời gian mặc định trên dashboard thay đổi theo ngày sử dụng, nên dùng bộ lọc ngày ở 04 nếu trình diễn sau này.

Tệp mới nằm ở scripts/demo và docs/demo. Log tại docs/demo/logs được .gitignore hiện có bỏ qua, lưu cục bộ. Thư mục .retail-local/demo chứa bí mật, cấu hình chạy, bản thử điều chỉnh và phụ thuộc cục bộ. Không chia sẻ thư mục này.
