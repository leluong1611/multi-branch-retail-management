# 8. DANH SÁCH USE CASE

Trạng thái: Đã chốt (DEC-22).

Hệ thống có 30 Use Case, liên kết với 36 yêu cầu chức năng và 5 Actor.

## 8.1. Quản lý tài khoản và hệ thống

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-01 | Đăng nhập | Tất cả | FR-33 |
| UC-02 | Đăng xuất | Tất cả | FR-33 |
| UC-03 | Quản lý tài khoản | ACT-01 | FR-34 |
| UC-04 | Phân quyền người dùng | ACT-01 | FR-34, FR-35 |
| UC-05 | Tra cứu nhật ký hệ thống | ACT-01 | FR-35 |
| UC-06 | Sao lưu và phục hồi CSDL | ACT-01 | FR-36 |

## 8.2. Quản lý chi nhánh và hàng hóa

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-07 | Quản lý chi nhánh | ACT-02 | FR-01, FR-02 |
| UC-08 | Quản lý danh mục hàng hóa | ACT-02 | FR-03 |
| UC-09 | Quản lý hàng hóa | ACT-02 | FR-04 |
| UC-10 | Cập nhật giá bán | ACT-02 | FR-05 |
| UC-11 | Quản lý nhà cung cấp | ACT-02, ACT-03 | FR-10 |

## 8.3. Quản lý kho hàng

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-12 | Tra cứu tồn kho | ACT-02, ACT-03, ACT-04 | FR-06, FR-07 |
| UC-13 | Thiết lập mức tồn tối thiểu | ACT-02, ACT-03 | FR-08 |
| UC-14 | Kiểm tra cảnh báo tồn kho và hạn sử dụng | ACT-02, ACT-03, ACT-04 | FR-08, FR-09 |
| UC-15 | Nhập kho | ACT-04 | FR-11, FR-12 |
| UC-16 | Xuất kho | ACT-04 | FR-14, FR-15 |
| UC-17 | Tra cứu lịch sử nhập, xuất kho | ACT-02, ACT-03, ACT-04 | FR-13, FR-16 |

## 8.4. Quản lý chuyển kho

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-18 | Lập phiếu chuyển kho | ACT-04 | FR-17 |
| UC-19 | Xác nhận xuất chuyển | ACT-04 | FR-18 |
| UC-20 | Xác nhận nhận hàng | ACT-04 | FR-19 |
| UC-21 | Theo dõi và xử lý sai lệch chuyển kho | ACT-03, ACT-04 | FR-20 |

## 8.5. Quản lý bán hàng và khách hàng

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-22 | Lập hóa đơn bán hàng | ACT-05 | FR-21 |
| UC-23 | Thanh toán hóa đơn | ACT-05 | FR-22, FR-27 |
| UC-24 | Tra cứu hóa đơn | ACT-02, ACT-03, ACT-05 | FR-23 |
| UC-25 | Trả hàng và hoàn tiền | ACT-05, ACT-03 | FR-24 |
| UC-26 | Quản lý khách hàng thân thiết | ACT-05 | FR-25, FR-26 |
| UC-27 | Sử dụng điểm thưởng | ACT-05 | FR-28 |
| UC-28 | Tra cứu điểm thưởng | ACT-02, ACT-03, ACT-05 | FR-29 |

## 8.6. Báo cáo và thống kê

| Mã UC | Tên Use Case | Actor | FR liên quan |
|---|---|---|---|
| UC-29 | Xem báo cáo bán hàng | ACT-02, ACT-03 | FR-30, FR-32 |
| UC-30 | Xem báo cáo kho hàng | ACT-02, ACT-03 | FR-31 |

## 8.7. Ghi chú

- ACT-01: Quản trị viên; ACT-02: Quản lý toàn chuỗi; ACT-03: Quản lý chi nhánh; ACT-04: Nhân viên kho; ACT-05: Nhân viên bán hàng.
- Gộp thêm, sửa, tìm kiếm vào Use Case quản lý tương ứng.
- Tích điểm tự động bằng Trigger thuộc UC-23, không tách Use Case riêng.
- Báo cáo chia thành hai nhóm chính.
- Quản lý toàn chuỗi và quản lý chi nhánh thiết lập mức tồn tối thiểu theo phạm vi quyền trong ma trận phân quyền.
- UC-06 có thể thực hiện bằng công cụ CSDL hoặc script, không bắt buộc có giao diện riêng.
- UC-27 «extend» UC-23 đã chốt theo DEC-23. Quan hệ Include khác chưa chốt; quyền xem bổ sung và quyền thao tác chi tiết xem 12-permission-matrix.md. Ví dụ kiểm tra tồn kho chỉ dùng để minh họa UML, không thêm vào danh sách chính thức.


Quyền thao tác và quyền chỉ xem áp dụng theo 12-permission-matrix.md (DEC-45). Danh sách Actor chính không bao gồm mọi quyền chỉ xem bổ sung. Quản lý chi nhánh nhận xác nhận hao hụt sau đối chiếu; nhân viên kho chỉ ghi sai lệch. Quản trị viên tạo tài khoản.
