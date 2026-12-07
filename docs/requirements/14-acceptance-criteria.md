# 14. TIÊU CHÍ NGHIỆM THU

Tất cả ca dưới đây chưa chạy. Khi thực hiện cần ghi dữ liệu đầu vào, kết quả thực tế, đạt/không đạt và bằng chứng.

| Mã | UC | Kết quả mong đợi |
|---|---|---|
| TC-01 | UC-01 | Đăng nhập đúng và sai; tài khoản khóa |
| TC-02 | UC-02 | Đăng xuất rồi truy cập lại bị từ chối |
| TC-03 | UC-03 | Thêm, sửa, khóa tài khoản; trùng tên bị từ chối |
| TC-04 | UC-04 | Gán vai trò và chi nhánh; truy cập ngoài quyền bị từ chối |
| TC-05 | UC-05 | Thao tác quan trọng xuất hiện trong nhật ký |
| TC-06 | UC-06 | Sao lưu, xóa thử trong môi trường test, phục hồi và đối chiếu |
| TC-07 | UC-07 | Thêm, sửa, tìm chi nhánh; trùng mã bị từ chối; mỗi chi nhánh một kho |
| TC-08 | UC-08 | Thêm sửa danh mục cha con; từ chối vòng lặp |
| TC-09 | UC-09 | Thêm sửa tìm hàng; trùng mã bị từ chối |
| TC-10 | UC-10 | Đổi giá chung; hóa đơn cũ giữ giá |
| TC-11 | UC-11 | Thêm sửa tra cứu nhà cung cấp đúng quyền |
| TC-12 | UC-12 | Tồn và lịch sử khớp giao dịch theo kho, lô |
| TC-13 | UC-13 | Đặt ngưỡng riêng từng chi nhánh |
| TC-14 | UC-14 | Cảnh báo dưới ngưỡng và trong 7 ngày; hàng hết hạn không bán |
| TC-15 | UC-15 | Nhập 10 tăng 10 khi xác nhận; số lượng 0 bị từ chối |
| TC-16 | UC-16 | Xuất 3 từ tồn 10 còn 7; xuất vượt tồn bị từ chối |
| TC-17 | UC-17 | Tra cứu đúng phiếu nhập xuất và thời gian |
| TC-18 | UC-18 | Lập phiếu khác chi nhánh, chưa đổi tồn; cùng chi nhánh bị từ chối |
| TC-19 | UC-19 | Gửi 30 giảm kho gửi 30, không tăng kho nhận; không xuất hai lần |
| TC-20 | UC-20 | Nhận đủ 30 tăng kho nhận 30; không nhận hai lần |
| TC-21 | UC-21 | Gửi 30 nhận 28, quản lý xác nhận hao hụt 2; nhận thừa chưa hoàn tất |
| TC-22 | UC-22 | Lập hóa đơn đúng giá, số lượng; từ chối hàng hết hạn |
| TC-23 | UC-23 | Thực trả lớn hơn 0 dùng tiền mặt hoặc chuyển khoản và xác nhận đủ tiền. Hóa đơn thành viên đủ điều kiện tích đúng điểm theo BR-31. Thực trả bằng 0 hoàn tất không yêu cầu phương thức, không thu tiền, không tích điểm mới và vẫn trừ điểm đã dùng. Hóa đơn, tồn và điểm liên quan cập nhật nhất quán một lần. Lỗi CSDL phải hoàn tác và đối chiếu nếu đã nhận tiền. |
| TC-24 | UC-24 | Tra cứu hóa đơn đúng phạm vi |
| TC-25 | UC-25 | Trả toàn bộ trong 72 giờ đúng chi nhánh; hoàn tiền và điểm đúng; thiếu điểm thu hồi thì chờ quản lý và chưa hoàn tất đến khi đủ điểm; trả lần hai bị từ chối |
| TC-26 | UC-26 | Đăng ký, sửa, tìm khách; trùng điện thoại bị từ chối; lịch sử toàn chuỗi |
| TC-27 | UC-27 | Dùng 50 điểm giảm 5000 đồng; vượt số dư bị từ chối |
| TC-28 | UC-28 | Số dư khớp lịch sử điểm |
| TC-29 | UC-29 | Doanh thu, trả hàng, khách và điểm khớp dữ liệu nguồn |
| TC-30 | UC-30 | Báo cáo tồn, chuyển kho, cảnh báo khớp giao dịch |

## Kiểm tra phi chức năng

| Mã | NFR | Cách kiểm tra |
|---|---|---|
| TN-01 | NFR-01 | Thử nhập dữ liệu vi phạm ràng buộc. |
| TN-02 | NFR-02 | Tạo lỗi giữa giao dịch và kiểm tra dữ liệu có được hoàn tác không. |
| TN-03 | NFR-03 | Mở hai phiên SQL cùng bán một mặt hàng; tái hiện ít nhất một lỗi đồng thời và chứng minh cách khắc phục. |
| TN-04 | NFR-04 | Dùng tài khoản nhân viên thử truy cập chức năng quản lý. |
| TN-05 | NFR-05 | Kiểm tra dữ liệu mật khẩu trong CSDL. |
| TN-06 | NFR-06 | Kiểm tra mã nguồn và thử dữ liệu đầu vào bất thường. |
| TN-07 | NFR-07 | Kiểm tra quyền của các vai trò CSDL. |
| TN-08 | NFR-08 | Đo thời gian phản hồi thao tác tra cứu. |
| TN-09 | NFR-09 | Đo thời gian phản hồi báo cáo. |
| TN-10 | NFR-10 | Sử dụng EXPLAIN ANALYZE để so sánh. |
| TN-11 | NFR-11 | Sao lưu, xóa thử dữ liệu rồi phục hồi. |
| TN-12 | NFR-12 | Thao tác thử các chức năng trên giao diện. |
| TN-13 | NFR-13 | Người khác đọc README và cài đặt thử. |
| TN-14 | NFR-14 | Khởi chạy dự án trên môi trường sạch. |
| TN-15 | NFR-15 | Chạy bộ kiểm thử tự động. |

## Kiểm tra bổ sung

- TP-01 đến TP-10: theo 12-permission-matrix.md.
- Thử hai phiên cùng bán 4 và 3 sản phẩm khi tồn 5; không được âm tồn, chỉ giao dịch đủ tồn được hoàn tất.
- Kiểm tra FEFO, FIFO, lô cùng hạn; kiểm tra trả hàng đúng mốc 72 giờ và điểm hoàn đủ thu hồi.
- Kiểm tra ràng buộc, Trigger tích điểm, nhật ký, giao dịch lỗi giữa chừng trên CSDL thật.
- Các mốc 2 giây và 5 giây đo theo NFR-08, NFR-09, ghi cấu hình và dữ liệu.
- Nghiệm thu cuối kỳ còn phải đối chiếu đầy đủ slide giảng viên, không chỉ các ca trên. Ít nhất 15 kiểm thử tự động tầng dữ liệu bằng Testcontainers; các ca thủ công không thay thế yêu cầu này.
