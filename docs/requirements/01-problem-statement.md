# 1. XÁC ĐỊNH BÀI TOÁN

Trạng thái: Đã chốt.

## 1.1. Đặt vấn đề

Trong hoạt động kinh doanh bán lẻ, việc mở rộng quy mô từ một cửa hàng thành chuỗi cửa hàng tại nhiều địa điểm khác nhau làm gia tăng nhu cầu quản lý và đồng bộ thông tin. Doanh nghiệp cần quản lý tập trung các dữ liệu liên quan đến chi nhánh, hàng hóa, tồn kho, giao dịch bán hàng và khách hàng thân thiết.

Đối với mô hình chuỗi cửa hàng tiện lợi, mỗi chi nhánh có kho hàng riêng và thực hiện các hoạt động nhập kho, xuất kho, chuyển kho và bán hàng. Các hoạt động này phát sinh liên tục và có thể diễn ra đồng thời tại nhiều chi nhánh.

Nếu không có hệ thống quản lý thống nhất, doanh nghiệp có thể gặp phải các vấn đề như trùng lặp thông tin hàng hóa, sai lệch số lượng tồn kho, thiếu đồng bộ dữ liệu bán hàng, tính toán điểm thưởng không chính xác và khó khăn trong việc tổng hợp báo cáo kinh doanh.

Đặc biệt, khi nhiều giao dịch cùng tác động đến số lượng tồn kho, hệ thống cần có cơ chế kiểm soát nhằm đảm bảo tính toàn vẹn và nhất quán của dữ liệu.

## 1.2. Phát biểu bài toán

Xây dựng hệ thống quản lý chuỗi bán lẻ đa chi nhánh áp dụng cho mô hình chuỗi cửa hàng tiện lợi, trong đó mỗi chi nhánh có kho hàng riêng.

Hệ thống cần hỗ trợ quản lý thông tin chi nhánh, hàng hóa, tồn kho, hoạt động nhập kho, xuất kho, chuyển kho, giao dịch bán hàng và khách hàng thân thiết.

Các giao dịch phát sinh phải được kiểm soát nhằm đảm bảo tính chính xác, toàn vẹn và nhất quán của dữ liệu, đặc biệt là dữ liệu tồn kho giữa các chi nhánh.

Hệ thống cần hỗ trợ tự động cập nhật điểm thưởng cho khách hàng thân thiết thông qua cơ chế Trigger trong cơ sở dữ liệu, đồng thời cung cấp các báo cáo tổng hợp phục vụ công tác quản lý và đánh giá tình hình kinh doanh.

Bên cạnh đó, hệ thống cần có cơ chế phân quyền, bảo mật và kiểm soát giao dịch đồng thời nhằm hạn chế các sai sót trong quá trình vận hành.

## 1.3. Định hướng giải quyết

Đề xuất xây dựng một hệ thống quản lý sử dụng cơ sở dữ liệu tập trung, cho phép các chi nhánh khai thác và cập nhật dữ liệu theo quyền hạn được cấp.

Cơ sở dữ liệu cần được thiết kế khoa học, đảm bảo các ràng buộc toàn vẹn, hạn chế dư thừa dữ liệu và hỗ trợ xử lý hiệu quả các nghiệp vụ của chuỗi cửa hàng.

Hệ thống được định hướng tích hợp với ứng dụng quản lý nhằm hỗ trợ người dùng thực hiện các nghiệp vụ và khai thác thông tin một cách thuận tiện.

Ghi chú: Kiến trúc cơ sở dữ liệu tập trung đã được xác nhận (DEC-04).

## 1.4. Danh sách vấn đề nghiệp vụ

| Mã | Vấn đề | Hậu quả có thể xảy ra |
|---|---|---|
| PB-01 | Thông tin chi nhánh được quản lý rời rạc | Khó quản lý toàn chuỗi |
| PB-02 | Thông tin hàng hóa không đồng nhất | Trùng lặp hoặc sai lệch dữ liệu |
| PB-03 | Khó theo dõi hoạt động nhập, xuất kho | Thất thoát hàng hóa |
| PB-04 | Khó kiểm soát chuyển hàng giữa các chi nhánh | Sai lệch tồn kho giữa nơi gửi và nơi nhận |
| PB-05 | Nhiều giao dịch cùng tác động đến tồn kho | Bán vượt tồn kho, mất nhất quán dữ liệu |
| PB-06 | Quản lý hóa đơn và giao dịch bán hàng thiếu đồng bộ | Sai lệch doanh thu |
| PB-07 | Quản lý thông tin khách hàng thân thiết phân tán | Khó nhận diện khách hàng trên toàn chuỗi |
| PB-08 | Tính toán điểm thưởng không chính xác | Sai lệch quyền lợi khách hàng |
| PB-09 | Khó tổng hợp báo cáo kinh doanh | Chậm đưa ra quyết định quản lý |
| PB-10 | Thiếu kiểm soát quyền truy cập và lịch sử thao tác | Rủi ro mất an toàn dữ liệu |

Đây là những vấn đề giả định của mô hình doanh nghiệp mà đồ án hướng đến giải quyết, không phải kết quả khảo sát thực địa.
