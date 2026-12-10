# Đề xuất quy tắc nghiệp vụ tinh gọn
Trạng thái: dự thảo, phụ thuộc kiểm tra yêu cầu riêng DT02; không thay thế SRS hiện hành. Mã CBR là mã tạm.

| Mã | Quy tắc | BR nguồn | CORE |
|---|---|---|---|
| CBR-01 | Mã chi nhánh duy nhất | BR-01 | 04 |
| CBR-02 | Mỗi chi nhánh một kho | BR-02 | 04 |
| CBR-03 | Mã hàng duy nhất toàn chuỗi | BR-03 | 06 |
| CBR-04 | Giá chung toàn chuỗi, tra được lịch sử giá bằng temporal table | BR-04, yêu cầu DT02 | 06 |
| CBR-05 | Không xóa vật lý dữ liệu đã phát sinh giao dịch | BR-05 | 04,06,07 |
| CBR-06 | Tồn không âm kể cả truy cập đồng thời | BR-06 | 09,10,12,14 |
| CBR-07 | Tồn theo kho và hàng hóa; lịch sử biến động truy vết chứng từ | BR-07 (sửa) | 08 |
| CBR-08 | Số lượng nhập xuất chuyển bán là số nguyên dương | BR-13,24 | 09,10,11,14 |
| CBR-09 | Chỉ tăng tồn khi xác nhận nhập thành công | BR-14 | 09 |
| CBR-10 | Chỉ giảm tồn khi xác nhận xuất thành công và đủ tồn | BR-15 | 10 |
| CBR-11 | Phiếu xuất có lý do; không trừ tồn lần nữa cho bán hoặc chuyển | BR-16,17 | 10,12,14 |
| CBR-12 | Kho gửi và nhận khác nhau | BR-18 | 11 |
| CBR-13 | Chỉ xuất chuyển phiếu đã lập, đủ tồn; đóng băng số thực gửi khi xác nhận | BR-19,20 (sửa) | 12 |
| CBR-14 | Chỉ tăng tồn nhận khi xác nhận nhận thành công; hàng đang chuyển không tính tồn bán tại nơi nhận | BR-21,22 | 13 |
| CBR-15 | Sai lệch phải được ghi nhận và đối chiếu; không tự cộng vượt số gửi; chưa chốt xử lý thiếu | BR-23 (sửa) | 13 |
| CBR-16 | Bán không vượt tồn khả dụng | BR-24 | 14 |
| CBR-17 | Hóa đơn lưu đơn giá tại lúc mua | BR-25 | 14,15 |
| CBR-18 | Một phương thức thanh toán giả lập tiền mặt hoặc chuyển khoản; tổng tiền dương | BR-26 (sửa) | 14 |
| CBR-19 | Hoàn tất hóa đơn, giảm tồn và tích điểm nguyên tử; không hoàn tất trùng; lỗi rollback toàn bộ | BR-27,28 (sửa) | 14 |
| CBR-20 | Điện thoại thành viên duy nhất | BR-29 | 16 |
| CBR-21 | Chỉ thành viên tích điểm, mỗi 10.000 đồng thực trả được 1 điểm làm tròn xuống | BR-30,31 (sửa) | 14,16 |
| CBR-22 | Điểm không hết hạn; trigger tích đúng một lần khi bán thành công | BR-33,35 | 14,16 |
| CBR-23 | Danh mục cha con không tạo chu trình | FR-03, DEC-43 | 05 |
| CBR-24 | Người dùng chỉ thao tác trong vai trò và phạm vi chi nhánh được cấp | FR-34,35 | 03,08,14,17,18 |

## FR nguồn và hướng chuyển đổi
- Giữ FR-01–05,10,13,16,21,23,25–27,29,32–36; bổ sung lịch sử giá vào FR-05; FR-27 bỏ điều kiện giảm điểm.
- Sửa FR-06,07,11,12,14,15,17–20 để bỏ lô và FEFO/FIFO nếu được phép; vẫn truy vết chứng từ và kiểm soát tồn.
- Sửa FR-22: thanh toán giả lập nguyên tử, không thu tiền thật; FR-30,31 bỏ báo cáo nghiệp vụ đã loại.
- Đề xuất bỏ FR-08,09,24,28; tương ứng BR-08–12,32,34,36–40. BR-28 chỉ bỏ đối soát tiền ngoài giao dịch khi không có thu tiền thật.
- FR-35,36 giữ dưới dạng yêu cầu kỹ thuật; không bắt buộc màn hình audit/backup.
- Không tự coi việc gộp UC là loại bỏ nghiệp vụ; kiểm tra lại ma trận quyền, dữ liệu, quy trình, test và báo cáo trước khi thay thế SRS.

## Điểm chưa chốt
Tài liệu hướng dẫn riêng mục 5 chưa được đối chiếu; cách xử lý chuyển thiếu và yêu cầu quản lý hạn dùng cần xác minh. ERD và chuẩn hóa do sinh viên tự thiết kế. Chưa triển khai SQL Server, chưa chạy test, chưa sửa SRS cũ.
