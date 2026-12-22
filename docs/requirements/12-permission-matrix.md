# 12. MA TRẬN PHÂN QUYỀN

Trạng thái: Hoàn thiện theo quyền quyết định được giao (DEC-45).

1: thực hiện; 2: chỉ xem; 0: không có quyền. Quyền xem không cho phép sửa hoặc xác nhận. Các quyền xem bổ sung chỉ áp dụng trong phạm vi chi nhánh hoặc dữ liệu dùng chung.

| UC | Tên | ACT-01 | ACT-02 | ACT-03 | ACT-04 | ACT-05 |
|---|---|---|---|---|---|---|
| UC-01 | Đăng nhập | 1 | 1 | 1 | 1 | 1 |
| UC-02 | Đăng xuất | 1 | 1 | 1 | 1 | 1 |
| UC-03 | Quản lý tài khoản | 1 | 0 | 0 | 0 | 0 |
| UC-04 | Phân quyền người dùng | 1 | 0 | 0 | 0 | 0 |
| UC-05 | Tra cứu nhật ký hệ thống | 1 | 0 | 0 | 0 | 0 |
| UC-06 | Sao lưu và phục hồi CSDL | 1 | 0 | 0 | 0 | 0 |
| UC-07 | Quản lý chi nhánh | 0 | 1 | 2 | 0 | 0 |
| UC-08 | Quản lý danh mục hàng hóa | 0 | 1 | 2 | 2 | 2 |
| UC-09 | Quản lý hàng hóa | 0 | 1 | 2 | 2 | 2 |
| UC-10 | Cập nhật giá bán | 0 | 1 | 0 | 0 | 0 |
| UC-11 | Quản lý nhà cung cấp | 0 | 1 | 1 | 2 | 0 |
| UC-12 | Tra cứu tồn kho | 0 | 1 | 1 | 1 | 2 |
| UC-13 | Thiết lập mức tồn tối thiểu | 0 | 1 | 1 | 0 | 0 |
| UC-14 | Kiểm tra cảnh báo tồn kho và hạn sử dụng | 0 | 1 | 1 | 1 | 0 |
| UC-15 | Nhập kho | 0 | 2 | 2 | 1 | 0 |
| UC-16 | Xuất kho | 0 | 2 | 2 | 1 | 0 |
| UC-17 | Tra cứu lịch sử nhập, xuất kho | 0 | 1 | 1 | 1 | 0 |
| UC-18 | Lập phiếu chuyển kho | 0 | 2 | 2 | 1 | 0 |
| UC-19 | Xác nhận xuất chuyển | 0 | 2 | 2 | 1 | 0 |
| UC-20 | Xác nhận nhận hàng | 0 | 2 | 2 | 1 | 0 |
| UC-21 | Theo dõi và xử lý sai lệch chuyển kho | 0 | 2 | 1 | 1 | 0 |
| UC-22 | Lập hóa đơn bán hàng | 0 | 2 | 2 | 0 | 1 |
| UC-23 | Thanh toán hóa đơn | 0 | 2 | 2 | 0 | 1 |
| UC-24 | Tra cứu hóa đơn | 0 | 1 | 1 | 0 | 1 |
| UC-25 | Trả hàng và hoàn tiền | 0 | 2 | 1 | 0 | 1 |
| UC-26 | Quản lý khách hàng thân thiết | 0 | 2 | 2 | 0 | 1 |
| UC-27 | Sử dụng điểm thưởng | 0 | 0 | 0 | 0 | 1 |
| UC-28 | Tra cứu điểm thưởng | 0 | 1 | 1 | 0 | 1 |
| UC-29 | Xem báo cáo bán hàng | 0 | 1 | 1 | 0 | 0 |
| UC-30 | Xem báo cáo kho hàng | 0 | 1 | 1 | 0 | 0 |

## Quy tắc

- PER-01: Đăng nhập trước khi dùng chức năng cần xác thực.
- PER-02: Mỗi tài khoản một vai trò chính; ACT-03 đến ACT-05 thuộc một chi nhánh.
- PER-03: Chỉ quản trị viên tạo, phân quyền, khóa tài khoản.
- PER-04: Quản lý toàn chuỗi xem dữ liệu nghiệp vụ toàn chuỗi theo ma trận.
- PER-05: Quản lý chi nhánh chỉ quản lý chi nhánh mình, trừ dữ liệu dùng chung.
- PER-06: Nhân viên kho thao tác tại kho chi nhánh mình.
- PER-07: Nhân viên bán hàng lập và thanh toán hóa đơn tại chi nhánh mình.
- PER-08: Chỉ quản lý toàn chuỗi thay đổi giá, danh mục và hàng hóa.
- PER-09: Nhân viên kho gửi xác nhận xuất chuyển.
- PER-10: Nhân viên kho nhận xác nhận nhận hàng.
- PER-11: Quản lý chi nhánh nhận xác nhận hao hụt sau đối chiếu với chi nhánh gửi; nhân viên kho chỉ ghi sai lệch.
- PER-12: Nhân viên bán hàng xử lý trả hàng thông thường; quản lý chi nhánh xử lý ngoại lệ.
- PER-13: Khách hàng và điểm dùng chung toàn chuỗi; lịch sử hóa đơn chỉ xem theo phạm vi chi nhánh, trừ lịch sử mua của khách phục vụ nghiệp vụ đã chốt.
- PER-14: Backend kiểm tra quyền, không chỉ ẩn nút.
- PER-15: Ghi nhật ký thao tác quan trọng.

Quản trị viên chỉ quản trị kỹ thuật. Quản lý không kế thừa quyền thao tác của nhân viên. ACT-02 và ACT-03 được thêm sửa nhà cung cấp dùng chung. UC-21: ACT-04 ghi sai lệch, ACT-03 tại nơi nhận xác nhận hao hụt; UC-25: ACT-05 xử lý thông thường, ACT-03 xử lý ngoại lệ. ACT-05 chỉ xem tồn có thể bán, không xem giá nhập. Quyền xem UC-26 không cho phép sửa hồ sơ.

## Vai trò CSDL

- db_admin: quản trị, migration, sao lưu và phục hồi.
- db_app: quyền tối thiểu phục vụ nghiệp vụ, không có quyền DROP TABLE.
- db_readonly: chỉ đọc các đối tượng được cấp quyền.

Quyền GRANT/REVOKE cụ thể xác định khi thiết kế.

## Kiểm tra dự kiến

- TP-01: NVBH sửa giá: từ chối.
- TP-02: NVK xuất kho chi nhánh khác: từ chối.
- TP-03: QLC xem báo cáo toàn chuỗi: cho phép.
- TP-04: QLCN xem doanh thu chi nhánh khác: từ chối.
- TP-05: Tài khoản khóa đăng nhập: từ chối.
- TP-06: NVK xác nhận hao hụt: từ chối.
- TP-07: NVBH tra điểm khách chi nhánh khác: cho phép.
- TP-08: Gọi API ngoài quyền: từ chối.
- TP-09: db_readonly DELETE: từ chối.
- TP-10: db_app DROP TABLE: từ chối.
