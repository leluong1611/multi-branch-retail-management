# 7. YÊU CẦU PHI CHỨC NĂNG

Trạng thái: Đã chốt (DEC-21).

Các yêu cầu dưới đây giúp hệ thống hoạt động đúng, an toàn và dễ sử dụng.

## 7.1. Tính toàn vẹn và nhất quán dữ liệu

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-01 | Dữ liệu phải đảm bảo đúng các ràng buộc, không trùng mã định danh, không sai khóa ngoại và không âm tồn kho. | Thử nhập dữ liệu vi phạm ràng buộc. |
| NFR-02 | Các nghiệp vụ nhập kho, xuất kho, chuyển kho, bán hàng và trả hàng phải sử dụng giao dịch để tránh cập nhật dữ liệu thiếu hoặc sai. | Tạo lỗi giữa giao dịch và kiểm tra dữ liệu có được hoàn tác không. |
| NFR-03 | Khi nhiều người cùng thực hiện giao dịch, hệ thống phải đảm bảo số lượng tồn kho và điểm thưởng không bị sai lệch. | Mở hai phiên SQL cùng bán một mặt hàng; tái hiện ít nhất một lỗi đồng thời và chứng minh cách khắc phục. |

## 7.2. Bảo mật và phân quyền

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-04 | Người dùng chỉ được truy cập chức năng và dữ liệu phù hợp với vai trò, phạm vi chi nhánh được cấp. | Dùng tài khoản nhân viên thử truy cập chức năng quản lý. |
| NFR-05 | Mật khẩu phải được băm bằng bcrypt hoặc Argon2, không lưu mật khẩu dạng văn bản thông thường. | Kiểm tra dữ liệu mật khẩu trong CSDL. |
| NFR-06 | Sử dụng truy vấn có tham số để hạn chế SQL Injection. Thông tin kết nối CSDL và các thông tin bí mật phải được lưu trong biến môi trường. | Kiểm tra mã nguồn và thử dữ liệu đầu vào bất thường. |
| NFR-07 | CSDL có ít nhất 3 vai trò được phân quyền bằng GRANT và REVOKE. Ứng dụng không sử dụng tài khoản quản trị CSDL để kết nối. | Kiểm tra quyền của các vai trò CSDL. |

## 7.3. Hiệu năng

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-08 | Các thao tác thông thường như tra cứu hàng hóa, tồn kho và khách hàng có thời gian phản hồi không quá 2 giây trong môi trường kiểm thử đã thống nhất. | Đo thời gian phản hồi thao tác tra cứu. |
| NFR-09 | Các báo cáo tổng hợp thông thường có thời gian phản hồi không quá 5 giây trong môi trường kiểm thử đã thống nhất. | Đo thời gian phản hồi báo cáo. |
| NFR-10 | Sử dụng ít nhất 5 chỉ mục phù hợp và đo hiệu năng trước, sau khi tối ưu ít nhất 3 truy vấn. | Sử dụng EXPLAIN ANALYZE để so sánh. |

## 7.4. Sao lưu và phục hồi

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-11 | Có script sao lưu và phục hồi CSDL bằng công cụ phù hợp. Nhóm phải trình diễn được việc phục hồi dữ liệu sau khi xóa nhầm trong môi trường kiểm thử. | Sao lưu, xóa thử dữ liệu rồi phục hồi. |

## 7.5. Khả năng sử dụng

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-12 | Giao diện sử dụng tiếng Việt, dễ thao tác, bố trí chức năng rõ ràng và hiển thị thông báo khi thực hiện thành công hoặc xảy ra lỗi. | Thao tác thử các chức năng trên giao diện. |

## 7.6. Khả năng bảo trì và triển khai

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-13 | Mã nguồn được tổ chức rõ ràng, có tài liệu hướng dẫn cài đặt và sử dụng để các thành viên có thể tiếp tục phát triển. | Thành viên khác đọc README và cài đặt thử. |
| NFR-14 | Hệ thống có thể khởi chạy bằng docker compose up, bao gồm CSDL, migration, dữ liệu mẫu và ứng dụng trên máy sạch. | Khởi chạy dự án trên môi trường sạch. |

## 7.7. Khả năng kiểm thử

| Mã | Yêu cầu | Cách kiểm tra dự kiến |
|---|---|---|
| NFR-15 | Có ít nhất 15 ca kiểm thử tự động cho tầng dữ liệu, chạy trên CSDL thật bằng Testcontainers, bao gồm cả trường hợp vi phạm ràng buộc. | Chạy bộ kiểm thử tự động. |

## 7.8. Ghi chú

- Mốc phản hồi 2 giây, 5 giây và giao diện tiếng Việt là mục tiêu do nhóm đề xuất và đã thống nhất, không phải ngưỡng bắt buộc của giảng viên. Khi đo cần ghi cấu hình máy, lượng dữ liệu và điều kiện kiểm thử.
- Các yêu cầu về giao dịch đồng thời, bảo mật, chỉ mục, sao lưu, triển khai và kiểm thử bám theo slide yêu cầu chung của giảng viên. Chỉ mục cần có lý do sử dụng, gồm ít nhất một composite và một covering hoặc partial.
- Năm Actor của ứng dụng không nhất thiết tương ứng với năm vai trò CSDL.
- Các tiêu chí trên là kế hoạch kiểm tra, chưa phải kết quả thực tế. Các yêu cầu kỹ thuật khác trong slide vẫn áp dụng ở phần thiết kế và triển khai.
