# Ma trận quyền tinh gọn — dự thảo

> Tài liệu Core hiện hành · [ERD Retail Core](../design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.
Nguồn: [Use Case SRS v1.0](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md), 12-permission-matrix.md và 16-core-scope-proposal.md. Mã CORE tạm, chưa thay SRS. 1 thực hiện, 2 xem, 0 không quyền; quyền chi tiết bên dưới ưu tiên hơn ô tổng hợp.

| CORE | Nghiệp vụ | ACT-01 | ACT-02 | ACT-03 | ACT-04 | ACT-05 |
|---|---|---|---|---|---|---|
| 01 | Đăng nhập | 1 | 1 | 1 | 1 | 1 |
| 02 | Đăng xuất | 1 | 1 | 1 | 1 | 1 |
| 03 | Tài khoản và vai trò | 1 | 0 | 0 | 0 | 0 |
| 04 | Chi nhánh | 0 | 1 | 2 | 0 | 0 |
| 05 | Danh mục | 0 | 1 | 2 | 2 | 2 |
| 06 | Hàng hóa và giá | 0 | 1 | 2 | 2 | 2 |
| 07 | Nhà cung cấp | 0 | 1 | 1 | 2 | 0 |
| 08 | Tồn và lịch sử kho | 0 | 1 | 1 | 1 | 2 |
| 09 | Nhập kho | 0 | 2 | 2 | 1 | 0 |
| 10 | Xuất kho | 0 | 2 | 2 | 1 | 0 |
| 11 | Lập phiếu chuyển | 0 | 2 | 2 | 1 | 0 |
| 12 | Xuất chuyển | 0 | 2 | 2 | 1 | 0 |
| 13 | Nhận và xử lý sai lệch | 0 | 2 | 1 | 1 | 0 |
| 14 | Lập và thanh toán hóa đơn | 0 | 2 | 2 | 0 | 1 |
| 15 | Tra hóa đơn | 0 | 1 | 1 | 0 | 1 |
| 16 | Khách hàng và điểm | 0 | 1 | 1 | 0 | 1 |
| 17 | Báo cáo bán | 0 | 1 | 1 | 0 | 0 |
| 18 | Báo cáo kho | 0 | 1 | 1 | 0 | 0 |

## Giới hạn bắt buộc
- CORE-06: chỉ ACT-02 thay giá và dữ liệu hàng; quyền tra lịch sử giá chi tiết tạm giới hạn ACT-02, không mở rộng quyền UC-10.
- CORE-08: ACT-05 chỉ xem tồn có thể bán, không xem lịch sử nhập xuất hoặc giá nhập.
- CORE-13: ACT-04 kho nhận xác nhận nhận hàng và ghi sai lệch; ACT-03 nơi nhận chỉ xử lý sai lệch, xác nhận hao hụt sau đối chiếu kho gửi, không thay nhân viên xác nhận nhận thông thường.
- CORE-16: ACT-02/03 chỉ xem hồ sơ, tra điểm; ACT-05 tạo/sửa hồ sơ và tra điểm, không tự chỉnh số dư. Khách và điểm dùng chung, lịch sử hóa đơn theo phạm vi và ngoại lệ nghiệp vụ cũ.
- Giữ PER-01–11,13–15; PER-12 chỉ ngừng áp dụng nếu bỏ trả hàng được chốt.
- Giữ audit và backup cho ACT-01 qua công cụ kỹ thuật; không cấp quyền nghiệp vụ cho admin.
- Giữ ba vai trò CSDL db_admin, db_app, db_readonly; backend kiểm tra quyền và phạm vi chi nhánh; không chỉ ẩn nút.
- Giữ TP-01–10, bổ sung kiểm tra quyền sau gộp UC: ACT-05 xem lịch sử nhập bị từ chối; ACT-03 sửa khách bị từ chối; ACT-03 xác nhận nhận thông thường bị từ chối; ACT-04 duyệt hao hụt bị từ chối. Đây là ca kiểm thử dự kiến, chưa chạy.
- Không phụ thuộc quyết định bỏ lô. Chưa thay ma trận chính thức, chưa sửa SQL hoặc ứng dụng.
