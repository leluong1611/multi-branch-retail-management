# Hướng dẫn làm việc cho trợ lý AI

Áp dụng cho toàn bộ đồ án Cơ sở dữ liệu **Chuỗi bán lẻ đa chi nhánh**. Một sinh viên phụ trách cả năm nhóm công việc.

## Giao tiếp và nguồn yêu cầu

- Giao tiếp bằng tiếng Việt, dùng cách diễn đạt dễ hiểu đối với sinh viên. Khi cung cấp mã nguồn hoặc câu lệnh SQL, giải thích mục đích, cách hoạt động và tác động của chúng.
- Dùng [SRS v1.0](docs/requirements/SRS-v1.0.md) và các tài liệu mà SRS dẫn chiếu làm nguồn yêu cầu thống nhất. Khi có sai khác, ghi rõ vị trí, mã yêu cầu liên quan và nội dung cần xác nhận.
- Phân biệt rõ nội dung **đã chốt**, **đề xuất** và **chưa xác nhận**. Không tự ý thay đổi nghiệp vụ, Use Case (UC), Business Rule (BR) hoặc Data Requirement (DR) đã chốt. Ghi đề xuất riêng và chỉ cập nhật tài liệu đã chốt khi sinh viên cho phép.
- Đối chiếu mã yêu cầu liên quan để giữ nhất quán giữa đặc tả, ERD, cơ sở dữ liệu, ứng dụng và báo cáo.

## Trình tự thực hiện và công nghệ

- Làm theo từng giai đoạn, không bỏ bước. Rà soát yêu cầu và Use Case trước khi thiết kế dữ liệu. Rà soát ERD, mô hình quan hệ, chuẩn hóa và từ điển dữ liệu trước khi triển khai cơ sở dữ liệu. Khi tích hợp ứng dụng, kiểm thử theo tiêu chí nghiệm thu và dùng kết quả thực tế để hoàn thiện báo cáo.
- Sinh viên tự vẽ ERD, xây dựng mô hình quan hệ và chứng minh chuẩn hóa. AI chỉ hướng dẫn phương pháp, đặt câu hỏi gợi ý và kiểm tra phần sinh viên đã làm.
- Dùng PostgreSQL 17 cho môi trường phát triển hiện tại. Chờ sinh viên thống nhất trước khi lựa chọn công nghệ Backend hoặc Frontend.

## Dữ liệu, kiểm thử và Git

- Chỉ dùng dữ liệu giả lập. Không sử dụng dữ liệu cá nhân thật và không để lộ mật khẩu, API key hoặc thông tin kết nối trong mã nguồn, tài liệu, log hay báo cáo.
- Không tạo kết quả kiểm thử giả. Ghi rõ ca nào đã chạy, kết quả thực tế và bằng chứng, hoặc ghi trạng thái chưa chạy nếu chưa thực hiện.
- Chỉ chỉnh sửa trong phạm vi được giao. Không tự ý xóa file, thay đổi tài liệu đã chốt, commit, push hoặc merge.

## Báo cáo sau mỗi nhiệm vụ

- Liệt kê các file đã thay đổi và tóm tắt nội dung thay đổi.
- Nêu các kiểm tra đã thực hiện, kết quả và những mục chưa kiểm tra.
- Ghi các lỗi hoặc vướng mắc còn tồn tại và các quyết định đã đưa ra, kèm nội dung cần sinh viên xác nhận nếu có.
