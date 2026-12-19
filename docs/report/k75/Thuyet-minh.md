# Lời thuyết minh 02:40

Video chưa thu giọng. Mỗi cảnh 10 giây. Tệp SRT đi kèm có thể bật khi xem. Dừng một nhịp sau mỗi kết quả. Cảnh 8 là mô phỏng, cảnh 9 và 10 là hai nghiệp vụ độc lập.

**00:00 – 00:10**  Retail Core quản lý bán hàng và kho đa chi nhánh. Video tổng hợp ảnh nghiệm thu và kết quả SQL từ các môi trường thử riêng.

**00:10 – 00:20**  Báo cáo cho thấy lượng nhập, xuất và tồn. Một mặt hàng có thể hết tại kho này nhưng vẫn còn ở kho khác.

**00:20 – 00:30**  Đây là danh sách chứng từ. Tạo bản nháp giúp lưu thông tin, còn bước xác nhận mới làm thay đổi tồn kho.

**00:30 – 00:40**  Phiếu chuyển xác định kho nguồn và kho đích. Hai kho phải khác nhau để tránh ghi một giao dịch chuyển nội bộ vô nghĩa.

**00:40 – 00:50**  Sau khi xuất chuyển, hàng đang trên đường. Kho nhận chưa được tính lượng này vào tồn có thể bán.

**00:50 – 01:00**  Đây là màn hình nhập kho. Nhân viên chọn nhà cung cấp, đối chiếu số lượng và kiểm tra lại trước khi xác nhận.

**01:00 – 01:10**  Khi nhân viên lập giỏ, quầy khác vẫn có thể bán cùng mặt hàng. Vì thế tồn cần được kiểm tra lúc ghi giao dịch.

**01:10 – 01:20**  Trong mô phỏng, hai phiên cùng đọc tồn một và cùng ghi về không. Kho không âm nhưng tổng đã bán lại là hai.

**01:20 – 01:30**  Ở thử nghiệm xuất kho, phiên thứ hai chờ phiên đầu hoàn tất rồi nhận lỗi thiếu hàng. Chỉ một phiếu được xác nhận.

**01:30 – 01:40**  Khi hai hóa đơn tranh món cuối, một hóa đơn hoàn tất và một còn nháp. Sổ ghi duy nhất một lần xuất bán.

**01:40 – 01:50**  Có thể lần theo mã chứng từ để kiểm tra nguồn biến động. Tổng biến động được dùng để đối chiếu với tồn hiện tại.

**01:50 – 02:00**  Màn hình này cho phép tra cứu giá theo thời gian. Ta cần phân biệt giá danh mục từng thời điểm với đơn giá trên hóa đơn.

**02:00 – 02:10**  Tại hai mốc giờ quốc tế, giá tăng từ bốn nghìn năm trăm lên năm nghìn năm trăm đồng. Dòng bán vẫn giữ giá cũ.

**02:10 – 02:20**  Truy vấn cũ gộp hai chi nhánh trùng tên thành bốn mươi lăm. Thêm mã chi nhánh giúp tách đúng mười lăm và ba mươi.

**02:20 – 02:30**  Sau khi thêm chỉ mục, cả ba truy vấn đều đọc ít trang hơn. Riêng thời gian truy vấn hóa đơn vẫn là hai mili giây.

**02:30 – 02:40**  Bản clone đã đạt hai mươi mục kiểm tra nhanh và hai mươi tám ca Testcontainers. Kết quả bổ sung về xuất kho được lưu riêng.