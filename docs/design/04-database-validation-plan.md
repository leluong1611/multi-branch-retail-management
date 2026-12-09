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
| DBT-18 | Tiếp nhận đúng 72 giờ từ thanh toán thành công, đủ điều kiện | Cho phép | BR-36,37 |
| DBT-19 | Tiếp nhận yêu cầu trả mới sau 72 giờ từ thanh toán thành công | Từ chối | BR-36 |
| DBT-20 | Số dư 10, hoàn 50, thu hồi 19 | Còn 41 điểm | BR-39 |
| DBT-21 | Số dư 0, hoàn 0, thu hồi 19 | Chờ xử lý, chưa hoàn tất | BR-39 |
| DBT-22 | Trả lại hóa đơn đã hoàn trả | Từ chối | BR-40 |
| DBT-23 | Hai phiên bán 4 và 3 khi tồn 5 | Không âm tồn, chỉ một giao dịch thành công | NFR-03 |
| DBT-24 | Lỗi giữa giao dịch thanh toán | Hoàn tác các cập nhật CSDL | NFR-02 |
| DBT-25 | Xóa hàng đã phát sinh giao dịch | Không xóa vật lý | BR-05 |
| DBT-26 | Nhập hàng A và B cùng mã lô L1, sau đó nhập thêm hàng A thuộc L1 | Hai hàng được dùng cùng mã lô. Lần nhập thêm của A gắn với lô L1 hiện có của A và vẫn phân biệt được từng lần nhập | DEC-49, BR-07, DR-06, DR-07 |
| DBT-27 | Nhập cùng lô 6 và 4 đơn vị ở hai thời điểm xác nhận khác nhau, sau đó bán 7 | Lấy 6 từ lần trước và 1 từ lần sau. Truy vết lần trước còn 0, lần sau còn 3 | DEC-49, BR-07, BR-09, BR-10 |
| DBT-28 | Tại kho nhận có hàng cùng hạn xác nhận nhập lúc 09:00. Xác nhận nhập hàng chuyển đến lúc 10:00, xác nhận nhập lại hàng trả lúc 11:00 | Trong các lượng đủ điều kiện so sánh FIFO, ưu tiên lần 09:00, 10:00 rồi 11:00, kể cả khi hàng chuyển đến hoặc hàng trả từng được nhập ở thời điểm sớm hơn | DEC-49, BR-09, BR-10, DR-07, DR-22 |
| DBT-29 | Điều chỉnh lô trên phiếu chưa xuất. Trước lúc xác nhận, tồn lô dự kiến thay đổi. Sau xuất, thử sửa thông tin thực gửi | Có dấu vết điều chỉnh. Kiểm tra lại tồn và FEFO/FIFO, không tự đổi lô mà không ghi nhận. Sau xác nhận, thông tin thực gửi giữ nguyên | DEC-50, BR-19, DR-15 |
| DBT-30 | Chuyển cùng mặt hàng qua hai dòng, lô L1 và L2. L1 nhận đủ, L2 nhận thiếu | Chênh lệch và hao hụt truy được đến đúng dòng L2. Giữ nguyên số đã gửi của hai dòng, chỉ tăng tồn theo số thực nhận khi hoàn tất | DEC-50, BR-21, BR-23, DR-16 |
| DBT-31 | Tiếp nhận yêu cầu trả hợp lệ ở giờ 71, thiếu điểm thu hồi đến giờ 73 | Ghi thời điểm tiếp nhận và trạng thái chờ. Khi đủ điểm, tiếp tục yêu cầu cũ và ghi thời điểm hoàn tất. Yêu cầu mới ở giờ 73 bị từ chối | DEC-51, BR-36, BR-39, DR-22 |
| DBT-32 | Sau nhận tiền, giao dịch thanh toán CSDL lỗi và hoàn tác. Xử lý lại cùng mã giao dịch | Dữ liệu đối chiếu vẫn truy được với mã, số tiền, thời gian, nhân viên, phương thức, trạng thái và nội dung xử lý. Đối chiếu trước khi xử lý lại, không thu tiền, trừ tồn hoặc cộng điểm trùng | DEC-52, BR-27, BR-28, BR-35, DR-19 |
| DBT-33 | Hoàn tiền thực tế xong nhưng giao dịch trả hàng CSDL lỗi và hoàn tác. Thử hoàn tất lại | Vẫn đối chiếu được lần hoàn tiền. Không hoàn tiền lần hai, chỉ hoàn tất trả hàng và điều chỉnh tồn, điểm đúng một lần | DEC-52, BR-28, BR-40, DR-19, DR-22 |
| DBT-34 | CSDL mất kết nối hoàn toàn sau khi phát sinh nhận tiền hoặc hoàn tiền | Cả hai trường hợp đều cần bằng chứng đối chiếu bên ngoài trước khi xử lý lại. Không dùng kết nối ngân hàng thật | DEC-52, BR-28, DR-19 |
| DBT-35 | Kho có 8 đơn vị thực tế gồm 3 đủ điều kiện bán và 5 hết hạn, thêm 4 đơn vị đang chuyển đến. Ngưỡng 5 | Cảnh báo vì 3 < 5. Báo cáo ghi riêng tồn thực tế 8, tồn có thể bán 3 và hàng đang chuyển 4 ở thông tin chuyển kho | DEC-53, BR-12, BR-22, DR-07, DR-08 |

## Dữ liệu mẫu và migration
Dùng dữ liệu tiếng Việt giả lập, không dùng thông tin cá nhân thật. Tạo dữ liệu theo thứ tự phụ thuộc khóa ngoại sau khi chốt mô hình. Tách bộ nhỏ kiểm tra nghiệp vụ và bộ lớn kiểm tra hiệu năng. Mục tiêu ít nhất 10000 bản ghi giao dịch chính và 100000 bản ghi ở một bảng phục vụ đo hiệu năng. Kiểm tra lại yêu cầu giảng viên trước nghiệm thu.

## Biên bản chạy
Mỗi ca ghi phiên bản migration, dữ liệu đầu vào, lệnh thực hiện, kết quả thực tế, đạt/không đạt và bằng chứng. Chạy trên DB thử nghiệm, không phá dữ liệu thật. Kiểm tra backup/restore trên DB riêng và đối chiếu số dòng, ràng buộc, số dư, tồn.

## Điều kiện chuyển bước
Cần ERD, mô hình quan hệ và chứng minh chuẩn hóa do sinh viên thực hiện; sau đó mới lập từ điển cột chính thức, migration, seed và chạy kiểm tra. Môi trường phát triển hiện tại dùng PostgreSQL 17 (DEC-05).
