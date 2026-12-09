# 2. MỤC TIÊU HỆ THỐNG

Trạng thái: Đã chốt 12 mục tiêu và các tiêu chí đánh giá dự kiến (DEC-07).

## 2.1. Mục tiêu tổng quát

Xây dựng hệ thống quản lý chuỗi bán lẻ đa chi nhánh áp dụng cho mô hình chuỗi cửa hàng tiện lợi, trong đó mỗi chi nhánh có kho hàng riêng và sử dụng chung một cơ sở dữ liệu tập trung.

Hệ thống hướng đến việc quản lý thống nhất thông tin, tự động hóa các nghiệp vụ, đảm bảo tính toàn vẹn và nhất quán của dữ liệu, nâng cao hiệu quả quản lý hàng hóa, tồn kho, bán hàng và khách hàng thân thiết.

Đồng thời, hệ thống cung cấp các báo cáo tổng hợp phục vụ công tác quản lý, theo dõi hoạt động kinh doanh và hỗ trợ ra quyết định.

## 2.2. Mục tiêu cụ thể

- **OBJ-01:** Quản lý tập trung thông tin của toàn bộ chi nhánh trong chuỗi cửa hàng.
- **OBJ-02:** Quản lý thống nhất thông tin và danh mục hàng hóa trên toàn hệ thống.
- **OBJ-03:** Quản lý chính xác các hoạt động nhập kho, xuất kho và lịch sử biến động hàng hóa.
- **OBJ-04:** Kiểm soát hoạt động chuyển kho giữa các chi nhánh, đảm bảo dữ liệu tại nơi gửi và nơi nhận được cập nhật chính xác.
- **OBJ-05:** Đảm bảo tính toàn vẹn và nhất quán của dữ liệu tồn kho, ngăn chặn tình trạng tồn kho âm và sai lệch do giao dịch đồng thời.
- **OBJ-06:** Quản lý các giao dịch bán hàng, hóa đơn và doanh thu của từng chi nhánh.
- **OBJ-07:** Quản lý thống nhất thông tin khách hàng thân thiết trên toàn chuỗi.
- **OBJ-08:** Tự động hóa việc cập nhật điểm thưởng cho khách hàng thân thiết bằng Trigger trong cơ sở dữ liệu.
- **OBJ-09:** Cung cấp các báo cáo tổng hợp về hàng hóa, tồn kho, bán hàng, doanh thu và khách hàng phục vụ công tác quản lý.
- **OBJ-10:** Đảm bảo an toàn dữ liệu thông qua cơ chế xác thực, phân quyền và ghi nhận lịch sử thao tác cần thiết.
- **OBJ-11:** Nâng cao hiệu năng và độ tin cậy của cơ sở dữ liệu, hỗ trợ xử lý giao dịch đồng thời, sao lưu và phục hồi dữ liệu.
- **OBJ-12:** Xây dựng ứng dụng quản lý có khả năng kết nối và khai thác cơ sở dữ liệu, hỗ trợ người dùng thực hiện các nghiệp vụ đã được đặc tả.

## 2.3. Kết quả mong đợi

Hệ thống sau khi hoàn thành có khả năng quản lý hoạt động của nhiều chi nhánh trên cùng một cơ sở dữ liệu, đảm bảo thông tin được lưu trữ và xử lý nhất quán.

Các nghiệp vụ nhập kho, xuất kho, chuyển kho, bán hàng và tích điểm khách hàng được thực hiện theo các quy tắc nghiệp vụ đã thống nhất.

Cơ sở dữ liệu được thiết kế có cấu trúc khoa học, đảm bảo các ràng buộc toàn vẹn, hỗ trợ truy vấn, thống kê, phân quyền và xử lý giao dịch hiệu quả.

Ứng dụng quản lý được tích hợp với cơ sở dữ liệu nhằm minh họa và kiểm chứng khả năng vận hành của hệ thống trong thực tế.

## 2.4. Tiêu chí đánh giá dự kiến

| Mã | Tiêu chí đánh giá dự kiến |
|---|---|
| OBJ-01 | Có thể quản lý và tra cứu dữ liệu của nhiều chi nhánh trên cùng hệ thống |
| OBJ-02 | Một hàng hóa có định danh thống nhất trong toàn chuỗi |
| OBJ-03 | Giao dịch nhập, xuất kho hợp lệ cập nhật đúng tồn kho |
| OBJ-04 | Chuyển kho hoàn tất không làm thay đổi tổng lượng hàng nếu không phát sinh hao hụt |
| OBJ-05 | Không cho phép giao dịch làm tồn kho âm, kể cả khi thực hiện đồng thời |
| OBJ-06 | Tổng tiền hóa đơn được tính chính xác theo các quy tắc nghiệp vụ đã thống nhất |
| OBJ-07 | Khách hàng thân thiết có thể được nhận diện tại các chi nhánh |
| OBJ-08 | Điểm thưởng được cập nhật tự động và chính xác theo chính sách đã chốt |
| OBJ-09 | Báo cáo khớp với dữ liệu giao dịch thực tế trong hệ thống |
| OBJ-10 | Người dùng không thể thực hiện nghiệp vụ ngoài quyền được cấp |
| OBJ-11 | Kiểm chứng được hiệu năng, tính nhất quán giao dịch và khả năng sao lưu, phục hồi |
| OBJ-12 | Ứng dụng có thể thực hiện các nghiệp vụ cốt lõi trên CSDL thực |

## 2.5. Truy vết sơ bộ

PB-01 đến PB-10 lần lượt tương ứng với OBJ-01 đến OBJ-10. OBJ-11 và OBJ-12 đáp ứng định hướng kỹ thuật và sản phẩm đầu ra của đồ án.
