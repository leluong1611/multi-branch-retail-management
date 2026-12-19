# NHẬT KÝ QUYẾT ĐỊNH DỰ ÁN

## 1. Thông tin dự án

- Đề tài: Chuỗi bán lẻ đa chi nhánh.
- Mô hình: Chuỗi cửa hàng tiện lợi.
- Nhân sự: Một sinh viên thực hiện toàn bộ năm nhóm công việc.
- Phiên bản tài liệu: v1.0, chờ review PR #8 theo yêu cầu của giảng viên. Chưa có người review và chưa được đánh dấu review hoàn thành.

## 2. Danh sách quyết định

| Mã | Nội dung | Quyết định | Trạng thái |
|---|---|---|---|
| DEC-01 | Đề tài | Chuỗi bán lẻ đa chi nhánh | Đã chốt |
| DEC-02 | Mô hình kinh doanh | Chuỗi cửa hàng tiện lợi | Đã chốt |
| DEC-03 | Mô hình kho | Mỗi chi nhánh có kho riêng | Đã chốt |
| DEC-04 | Kiến trúc dữ liệu | Cơ sở dữ liệu tập trung | Đã chốt |
| DEC-05 | Hệ quản trị CSDL | PostgreSQL 17 cho môi trường phát triển hiện tại | Đã chốt cho môi trường phát triển |
| DEC-06 | Phát biểu bài toán | Nội dung bước 3 | Đã chốt |
| DEC-07 | Mục tiêu hệ thống | OBJ-01 đến OBJ-12 và các tiêu chí đánh giá dự kiến | Đã chốt |
| DEC-08 | Phạm vi hệ thống | SCP-01 đến SCP-12 và OUT-01 đến OUT-09 | Đã chốt |
| DEC-09 | Hạn sử dụng | Quản lý theo lô hàng và hạn sử dụng | Đã chốt |
| DEC-10 | Trả hàng | Hỗ trợ trả hàng và hoàn tiền | Đã chốt |
| DEC-11 | Khuyến mãi | Không quản lý | Đã chốt |
| DEC-12 | Điểm thưởng | Tích điểm và sử dụng điểm khi mua hàng | Đã chốt |
| DEC-13 | Chuyển kho | Lập phiếu → Xuất chuyển → Đang vận chuyển → Xác nhận nhận hàng | Đã chốt |
| DEC-14 | Thanh toán | Tiền mặt và chuyển khoản | Đã chốt |
| DEC-15 | Giá bán | Thống nhất toàn chuỗi | Đã chốt |
| DEC-16 | Cảnh báo tồn kho | Cảnh báo dưới mức tối thiểu | Đã chốt |
| DEC-17 | Quy trình nghiệp vụ | BP-01 đến BP-15 | Đã chốt |
| DEC-18 | Chính sách nghiệp vụ | POL-01 đến POL-18 và quy định bổ sung | Đã chốt |
| DEC-19 | Tác nhân | ACT-01 đến ACT-05 và phạm vi trách nhiệm dự kiến | Đã chốt |
| DEC-20 | Yêu cầu chức năng | FR-01 đến FR-36 | Đã chốt |
| DEC-21 | Yêu cầu phi chức năng | NFR-01 đến NFR-15 và tiêu chí kiểm tra dự kiến | Đã chốt |
| DEC-22 | Danh sách Use Case | UC-01 đến UC-30 và cách phân nhóm | Đã chốt |
| DEC-23 | Đặc tả Use Case | UC-01 đến UC-30; UC-27 extend UC-23 | Đã chốt |
| DEC-24 | Điều kiện trả hàng | Nguyên vẹn, chưa mở bao bì hoặc lỗi được xác nhận | Đã chốt |
| DEC-25 | Thiếu điểm thu hồi | Chờ quản lý, chỉ hoàn tất khi đủ điểm | Đã chốt |
| DEC-26 | Chuyển kho thiếu | Quản lý xác nhận hao hụt, ghi lý do, nhập thực nhận | Đã chốt |
| DEC-27 | Lô không hạn | FIFO | Đã chốt |
| DEC-28 | Lỗi CSDL sau nhận tiền | Thông báo, đối chiếu, hoàn tiền nếu không thể hoàn tất | Đã chốt |
| DEC-29 | Business Rules | BR-01 đến BR-40 | Đã chốt |
| DEC-30 | Nhận thừa | Ghi sai lệch, chưa hoàn tất đến khi đối chiếu đúng số gửi | Đã chốt |
| DEC-31 | Lô cùng hạn | Ưu tiên nhập trước | Đã chốt |
| DEC-32 | Quản lý hạn | Một loại quản lý hạn cho mỗi mặt hàng | Đã chốt |
| DEC-33 | Thời hạn trả | Tối đa 72 giờ từ thanh toán thành công, kiểm tra tại thời điểm tiếp nhận yêu cầu hợp lệ theo DEC-51 | Đã chốt |
| DEC-34 | Điểm thu hồi | Số dư hiện tại cộng điểm được hoàn đủ thu hồi | Đã chốt |
| DEC-35 | Ngày hết hạn | Không bán từ ngày hết hạn | Đã chốt |
| DEC-36 | Thực trả 0 | Hoàn tất không thu tiền, không tích thêm điểm | Đã chốt |
| DEC-37 | Yêu cầu dữ liệu | DR-01 đến DR-24 | Đã chốt |
| DEC-38 | Nhân viên | Chung thông tin với tài khoản | Đã chốt |
| DEC-39 | Đơn vị tính | Một đơn vị cố định mỗi hàng | Đã chốt |
| DEC-40 | Mã vạch | Không bắt buộc | Đã chốt |
| DEC-41 | Thanh toán 0 đồng | Không cần phương thức | Đã chốt |
| DEC-42 | Khách hàng | Họ tên, điện thoại và thông tin thành viên | Đã chốt |
| DEC-43 | Danh mục | Cha – con | Đã chốt |
| DEC-44 | Số lượng giao dịch | Số nguyên dương | Đã chốt |
| DEC-45 | Phân quyền | Ma trận 30 UC, PER-01 đến PER-15, ba vai trò CSDL dự kiến; hoàn thiện theo quyền quyết định được giao | Đã chốt |
| DEC-46 | Ma trận truy vết | 30 UC, 36 FR, 40 BR, 24 DR, 15 NFR; liên kết kiểm tra | Hoàn thiện theo quyền được giao |
| DEC-47 | Nghiệm thu | 30 TC, 15 TN, 10 TP và kiểm tra bổ sung | Kế hoạch, chưa chạy |
| DEC-48 | SRS | v1.0, bộ tài liệu tham chiếu thống nhất, chờ review PR #8 | Hoàn thiện theo quyền được giao |
| DEC-49 | Quản lý lô và lần nhập | Mã lô duy nhất theo hàng hóa. Phân biệt các lần nhập cùng lô và truy vết số nhập, xuất, còn lại. FIFO theo thời điểm xác nhận nhập tại kho hiện tại, kể cả hàng chuyển đến và hàng trả nhập lại. FEFO ưu tiên hạn gần nhất, cùng hạn xét FIFO. | Đã chốt |
| DEC-50 | Lô hàng chuyển kho | Chỉ điều chỉnh lô có ghi nhận trước xác nhận xuất. Kiểm tra lại tồn và FEFO/FIFO, giữ nguyên thông tin thực gửi sau xác nhận. Truy sai lệch đến từng dòng hàng và lô. | Đã chốt |
| DEC-51 | Thời hạn trả hàng | Kiểm tra 72 giờ tại lúc tiếp nhận yêu cầu hợp lệ. Yêu cầu đang chờ đủ điểm được tiếp tục sau 72 giờ. Ghi thời điểm tiếp nhận, trạng thái và thời điểm hoàn tất. Áp dụng điều kiện trả và thu hồi điểm đã chốt. | Đã chốt |
| DEC-52 | Đối chiếu thanh toán | Ghi đối chiếu nhận tiền và hoàn tiền gồm mã giao dịch, số tiền, thời gian, nhân viên, phương thức, trạng thái và nội dung xử lý. Dữ liệu đối chiếu tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Khi CSDL mất kết nối hoàn toàn, cần bằng chứng bên ngoài trước khi xử lý lại. Ngăn thu tiền, hoàn tiền, trừ tồn và cộng điểm trùng. Không tích hợp ngân hàng thật. | Đã chốt |
| DEC-53 | Cảnh báo tồn kho | So sánh ngưỡng với lượng đủ điều kiện bán, loại trừ hàng hết hạn và hàng đang vận chuyển. Báo cáo phân biệt tồn thực tế với tồn có thể bán. | Đã chốt |

PostgreSQL 17.12 đã được cài đặt và kết nối thành công với DBeaver. Docker Desktop, WSL2, Git, VS Code và Codex đã hoạt động. Draw.io đã được cài đặt. Chưa có bằng chứng giảng viên phê duyệt lựa chọn công nghệ.

## 3. Nội dung chưa thống nhất

- Cấu trúc dữ liệu để thực hiện DEC-49 đến DEC-53 và công nghệ lưu bằng chứng đối chiếu theo DEC-52 sẽ được xác định ở giai đoạn thiết kế.
- Quan hệ Include khác nếu cần khi vẽ sơ đồ.
- Công nghệ Backend, Frontend và ORM.

## 4. Nguyên tắc quản lý thay đổi

- Không tự ý thay đổi các quyết định đã chốt.
- Thay đổi phạm vi đã chốt phải được thảo luận và xác nhận. Chi tiết trong phạm vi được hoàn thiện theo quyền quyết định người dùng giao.
- Cập nhật tài liệu khi có quyết định mới.
- Sử dụng SRS v1.0 cho cả năm nhóm công việc.
- Mọi thay đổi phải được kiểm tra trước khi gộp vào nhánh `main`. Không tự merge PR #8.
