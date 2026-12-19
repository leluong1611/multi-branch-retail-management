# 3. PHẠM VI HỆ THỐNG

Trạng thái: Đã chốt (DEC-08 đến DEC-16).

## 3.1. Phạm vi tổng quát

Hệ thống phục vụ một chuỗi cửa hàng tiện lợi đa chi nhánh, mỗi chi nhánh có kho riêng và sử dụng chung cơ sở dữ liệu tập trung.

## 3.2. Phạm vi chức năng

| Mã | Phân hệ | Nội dung | Mục tiêu |
|---|---|---|---|
| SCP-01 | Chi nhánh | Thêm, cập nhật, tra cứu thông tin và trạng thái chi nhánh | OBJ-01 |
| SCP-02 | Hàng hóa | Danh mục, mã hàng, tên hàng, đơn vị tính, giá bán, trạng thái kinh doanh; danh mục và giá thống nhất toàn chuỗi | OBJ-02 |
| SCP-03 | Tồn kho | Tồn theo chi nhánh và lô, hạn sử dụng, lịch sử biến động, kiểm soát tồn âm và giao dịch đồng thời, cảnh báo dưới mức tối thiểu | OBJ-03, OBJ-05 |
| SCP-04 | Nhà cung cấp và nhập kho | Quản lý nhà cung cấp, phiếu nhập và chi tiết, cập nhật tồn khi nhập hoàn tất | OBJ-03 |
| SCP-05 | Xuất kho | Phiếu xuất ngoài bán hàng và chuyển kho, lý do xuất, kiểm tra và cập nhật tồn | OBJ-03, OBJ-05 |
| SCP-06 | Chuyển kho | Phiếu chuyển, xuất chuyển, đang vận chuyển, xác nhận nhận hàng; nhất quán tồn nơi gửi và nhận | OBJ-04, OBJ-05 |
| SCP-07 | Bán hàng | Hóa đơn, chi tiết, tổng tiền, thanh toán tiền mặt hoặc chuyển khoản, cập nhật tồn, trả hàng và hoàn tiền | OBJ-06 |
| SCP-08 | Khách hàng thân thiết | Đăng ký, cập nhật, tra cứu toàn chuỗi, lịch sử mua hàng | OBJ-07 |
| SCP-09 | Điểm thưởng | Tích điểm tự động bằng Trigger, sử dụng điểm khi mua hàng, tra cứu số dư và lịch sử, kiểm soát tính chính xác | OBJ-08 |
| SCP-10 | Báo cáo | Doanh thu theo thời gian và chi nhánh, tồn kho, nhập xuất chuyển kho, hàng bán chạy, khách hàng thân thiết, tổng hợp toàn chuỗi | OBJ-09 |
| SCP-11 | Tài khoản và phân quyền | Đăng nhập, xác thực, quản lý tài khoản và quyền, giới hạn truy cập, lịch sử thao tác cần thiết | OBJ-10 |
| SCP-12 | Quản trị và vận hành | Giao dịch đồng thời, tối ưu truy vấn, sao lưu phục hồi, ứng dụng kết nối CSDL thực | OBJ-11, OBJ-12 |

## 3.3. Ngoài phạm vi

| Mã | Nội dung |
|---|---|
| OUT-01 | Website thương mại điện tử |
| OUT-02 | Giao hàng tận nhà |
| OUT-03 | Tích hợp ngân hàng, cổng thanh toán thật |
| OUT-04 | Kế toán, kê khai thuế chuyên sâu |
| OUT-05 | Chấm công, tính lương |
| OUT-06 | Quản lý nhiều doanh nghiệp độc lập |
| OUT-07 | AI dự báo nhu cầu hàng hóa |
| OUT-08 | Tích hợp phần cứng POS, IoT |
| OUT-09 | Hoạt động ngoại tuyến và đồng bộ lại |

Ngoài ra, không quản lý chương trình khuyến mãi (DEC-11).

## 3.4. Các lựa chọn nghiệp vụ đã chốt

- DEC-09: Quản lý theo lô hàng và hạn sử dụng.
- DEC-10: Hỗ trợ trả hàng và hoàn tiền.
- DEC-11: Không quản lý khuyến mãi.
- DEC-12: Tích điểm và sử dụng điểm khi mua hàng.
- DEC-13: Lập phiếu → Xuất chuyển → Đang vận chuyển → Xác nhận nhận hàng.
- DEC-14: Tiền mặt và chuyển khoản; không tích hợp ngân hàng thật.
- DEC-15: Giá bán thống nhất toàn chuỗi.
- DEC-16: Cảnh báo tồn kho dưới mức tối thiểu.

## 3.5. Phạm vi dữ liệu và triển khai

Quản lý dữ liệu chi nhánh, hàng hóa, nhà cung cấp, lô hàng, hạn sử dụng, tồn kho, nhập xuất chuyển kho, hóa đơn, trả hàng, khách hàng thân thiết, điểm thưởng, tài khoản và lịch sử thao tác. Sử dụng dữ liệu giả lập, không sử dụng thông tin cá nhân thực tế.

Ứng dụng kết nối CSDL quan hệ tập trung, kiểm chứng toàn vẹn, bảo mật, hiệu năng và giao dịch đồng thời. Môi trường phát triển hiện tại dùng PostgreSQL 17 (DEC-05). Backend, Frontend và ORM chưa chốt.

## 3.6. Quy tắc nghiệp vụ và chi tiết thiết kế

Áp dụng các quy trình, chính sách và [quy tắc nghiệp vụ](10-business-rules.md) đã chốt cho điểm thưởng, trả hàng, lựa chọn lô, hạn sử dụng, ngưỡng tồn tối thiểu, thanh toán và sai lệch chuyển kho. Quyền thao tác và quyền xem theo [ma trận phân quyền](12-permission-matrix.md). Áp dụng DEC-49 đến DEC-53 cho lô và lần nhập, chuyển kho, thời hạn tiếp nhận trả hàng, đối chiếu thanh toán và cảnh báo tồn. Cấu trúc bảng và cách triển khai đối chiếu sẽ được xác định ở bước thiết kế.
