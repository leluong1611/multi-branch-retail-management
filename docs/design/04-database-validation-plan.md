# Kế hoạch kiểm tra thiết kế CSDL

Trạng thái: dự kiến, chưa chạy. Không thay thế ERD và chứng minh chuẩn hóa do sinh viên thực hiện.

| Mã | Dữ liệu hoặc thao tác | Kết quả mong đợi | Quy tắc |
|---|---|---|---|
| DBT-01 | Hai chi nhánh cùng mã | Từ chối | BR-01 |
| DBT-02 | Tạo kho thứ hai cho một chi nhánh | Từ chối | BR-02 |
| DBT-03 | Hai hàng cùng mã | Từ chối | BR-03 |
| DBT-04 | Danh mục A cha B, B cha A | Từ chối | DR-03 |
| DBT-05 | Nhập số lượng 0 hoặc âm | Từ chối | BR-13 |
| DBT-06 | Tồn 5, xuất 6 | Không thay đổi tồn | BR-06,15 |
| DBT-07 | Nhập 10, xác nhận hai lần | Chỉ tăng 10 | BR-14 |
| DBT-08 | Hai lô còn hạn, hạn khác nhau | Chọn hạn gần trước | BR-09 |
| DBT-09 | Cùng hạn, hai lần nhập khác thời điểm | Chọn lần nhập trước | BR-09,10 |
| DBT-10 | Bán đúng ngày hết hạn | Từ chối | BR-08 |
| DBT-11 | Gửi 30, nhận 28, xác nhận hao hụt 2 | Kho gửi giảm 30, kho nhận tăng 28 | BR-20,21,23 |
| DBT-12 | Gửi 30, nhận 31 | Chờ đối chiếu, chưa tăng tồn nhận | BR-23 |
| DBT-13 | Gửi và nhận cùng kho | Từ chối | BR-18 |
| DBT-14 | Hóa đơn 200000, dùng 50 điểm | Thực trả 195000, tích 19 điểm | BR-31,32 |
| DBT-15 | Hóa đơn 5000, dùng 50 điểm đủ số dư | Hóa đơn hoàn tất, thực trả 0, không yêu cầu phương thức, không thu tiền, giảm tồn và trừ 50 điểm trong cùng giao dịch, không tích điểm mới | BR-26, BR-34, BR-35 |
| DBT-16 | Xác nhận thanh toán lại | Không trừ tồn hoặc tích điểm lần hai | BR-27,35 |
| DBT-17 | Hai thành viên cùng điện thoại | Từ chối | BR-29 |
| DBT-18 | Trả đúng 72 giờ, đủ điều kiện | Cho phép | BR-36,37 |
| DBT-19 | Trả sau 72 giờ | Từ chối | BR-36 |
| DBT-20 | Số dư 10, hoàn 50, thu hồi 19 | Còn 41 điểm | BR-39 |
| DBT-21 | Số dư 0, hoàn 0, thu hồi 19 | Chờ xử lý, chưa hoàn tất | BR-39 |
| DBT-22 | Trả lại hóa đơn đã hoàn trả | Từ chối | BR-40 |
| DBT-23 | Hai phiên bán 4 và 3 khi tồn 5 | Không âm tồn, chỉ một giao dịch thành công | NFR-03 |
| DBT-24 | Lỗi giữa giao dịch thanh toán | Hoàn tác các cập nhật CSDL | NFR-02 |
| DBT-25 | Xóa hàng đã phát sinh giao dịch | Không xóa vật lý | BR-05 |

## Dữ liệu mẫu và migration
Dùng dữ liệu tiếng Việt giả lập, không dùng thông tin cá nhân thật. Tạo dữ liệu theo thứ tự phụ thuộc khóa ngoại sau khi chốt mô hình. Tách bộ nhỏ kiểm tra nghiệp vụ và bộ lớn kiểm tra hiệu năng. Mục tiêu ít nhất 10000 bản ghi giao dịch chính và 100000 bản ghi ở một bảng phục vụ đo hiệu năng. Kiểm tra lại yêu cầu giảng viên trước nghiệm thu.

## Biên bản chạy
Mỗi ca ghi phiên bản migration, dữ liệu đầu vào, lệnh thực hiện, kết quả thực tế, đạt/không đạt và bằng chứng. Chạy trên DB thử nghiệm, không phá dữ liệu thật. Kiểm tra backup/restore trên DB riêng và đối chiếu số dòng, ràng buộc, số dư, tồn.

## Điều kiện chuyển bước
Cần ERD, mô hình quan hệ và chứng minh chuẩn hóa do sinh viên thực hiện; sau đó mới lập từ điển cột chính thức, migration, seed và chạy kiểm tra. Môi trường phát triển hiện tại dùng PostgreSQL 17 (DEC-05).
