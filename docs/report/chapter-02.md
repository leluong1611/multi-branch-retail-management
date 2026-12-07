# Chương 2. Khảo sát và phân tích yêu cầu

## 2.1. Khảo sát mô hình nghiệp vụ
Đề tài sử dụng mô hình giả định của chuỗi cửa hàng tiện lợi. Chưa có khảo sát thực địa hay phỏng vấn doanh nghiệp; các vấn đề được xác định từ phân tích nghiệp vụ, không phải số liệu khảo sát thực tế.

## 2.2. Quy trình nghiệp vụ
Hàng nhập được ghi theo lô và tăng tồn khi xác nhận. Xuất kho cần lý do và đủ tồn. Chuyển kho giảm tồn nơi gửi khi xuất chuyển, tăng tồn nơi nhận khi hoàn tất nhận; sai lệch phải xử lý trước khi hoàn tất. Bán hàng kiểm tra tồn và hạn sử dụng, cập nhật hóa đơn, tồn và điểm trong giao dịch. Yêu cầu hợp lệ trả toàn bộ hóa đơn tại chi nhánh bán phải được tiếp nhận trong tối đa 72 giờ từ thanh toán thành công. Yêu cầu đang chờ đủ điểm được tiếp tục sau 72 giờ (DEC-51).

## 2.3. Tác nhân
ACT-01 quản trị viên; ACT-02 quản lý toàn chuỗi; ACT-03 quản lý chi nhánh; ACT-04 nhân viên kho; ACT-05 nhân viên bán hàng. Khách hàng và nhà cung cấp không trực tiếp thao tác hệ thống.

## 2.4. Yêu cầu hệ thống
36 FR và 15 NFR được mô tả tại bộ đặc tả. Các nhóm chính gồm quản lý danh mục, kho, chuyển kho, bán hàng, khách hàng, điểm, báo cáo và quản trị. Yêu cầu phi chức năng gồm toàn vẹn, giao dịch, đồng thời, bảo mật, hiệu năng, sao lưu, triển khai và kiểm thử.

## 2.5. Use Case
30 UC chia thành sáu nhóm chức năng. UC-27 sử dụng điểm thưởng mở rộng UC-23 thanh toán hóa đơn. Trigger tích điểm là xử lý nội bộ. Sơ đồ tổng quan và sáu sơ đồ chi tiết đã có bản SVG tạo từ ma trận quyền; cần kiểm tra trực quan trước khi chốt báo cáo.

![Hình 2.1 – UCD-00](../design/images/UCD-00.svg)

![Hình 2.2 – UCD-01](../design/images/UCD-01.svg)

![Hình 2.3 – UCD-02](../design/images/UCD-02.svg)

![Hình 2.4 – UCD-03](../design/images/UCD-03.svg)

![Hình 2.5 – UCD-04](../design/images/UCD-04.svg)

![Hình 2.6 – UCD-05](../design/images/UCD-05.svg)

![Hình 2.7 – UCD-06](../design/images/UCD-06.svg)

## 2.6. Quy tắc và dữ liệu
40 BR quy định tồn không âm, FEFO/FIFO, giá bán thống nhất, điểm thưởng và trả hàng. Tích một điểm trên mỗi 10.000 đồng thực trả, sử dụng một điểm tương đương 100 đồng. Thực trả bằng 0 được hoàn tất mà không yêu cầu phương thức thanh toán, không thu tiền và không phát sinh điểm thưởng mới. Hóa đơn, tồn kho và điểm đã dùng vẫn được cập nhật trong cùng giao dịch. 24 DR mô tả dữ liệu cần quản lý, chưa phải danh sách bảng vật lý.

## 2.7. Phân quyền và nghiệm thu
15 PER xác định quyền theo vai trò và chi nhánh. Ma trận truy vết liên kết yêu cầu với Use Case và tiêu chí nghiệm thu. 30 TC, 15 TN và 10 TP là kế hoạch kiểm tra, chưa chạy.

## 2.8. Tài liệu chi tiết
Xem [SRS v1.0](../requirements/SRS-v1.0.md) để tra cứu đầy đủ BP, FR, NFR, UC, BR, DR, ma trận quyền, truy vết và nghiệm thu. Bản chương này là bản nháp tổng hợp, chưa thay thế các bảng chi tiết và hình vẽ trong báo cáo cuối kỳ.
