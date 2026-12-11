# Đặc tả 18 Use Case tinh gọn
Dự thảo theo tài liệu 16–19 và UC gốc tại 09-use-case-specifications.md. Không thay thế SRS v1.0. Áp dụng ma trận quyền 19; mọi thao tác ngoài đăng nhập cần xác thực, kiểm tra quyền phía server. Mọi thay đổi liên quan trong một nghiệp vụ phải nguyên tử. Các luồng bỏ lô dưới đây có điều kiện: nếu hướng dẫn riêng yêu cầu lô/hạn thì giữ kiểm tra FEFO/FIFO và truy vết lần nhận theo SRS cũ.

## CORE-01 — Đăng nhập
Actor: tất cả. Nguồn UC-01, FR-33.
- Tiền: có tài khoản. Hậu: phiên xác thực đúng vai trò và chi nhánh.
- Chính: nhập tên/mật khẩu; kiểm tra mật khẩu băm và trạng thái; tạo phiên; mở giao diện theo quyền.
- Ngoại lệ: sai thông tin hoặc khóa tài khoản, từ chối.

## CORE-02 — Đăng xuất
Actor: tất cả. Nguồn UC-02, FR-33.
- Tiền: có phiên. Hậu: phiên bị kết thúc.
- Chính: chọn đăng xuất; vô hiệu phiên; về trang đăng nhập.
- Ngoại lệ: phiên hết hạn, yêu cầu đăng nhập lại.

## CORE-03 — Tài khoản và vai trò
Actor: ACT-01. Nguồn UC-03/04, FR-34/35.
- Tiền: quyền quản trị. Hậu: tài khoản và phạm vi hợp lệ.
- Chính: chọn thêm/sửa; nhập thông tin; gán vai trò và chi nhánh nếu cần; kiểm tra tên duy nhất; lưu mật khẩu băm và ghi audit.
- Ngoại lệ: khóa/mở khóa; dữ liệu hoặc vai trò sai, từ chối.

## CORE-04 — Chi nhánh
Actor: ACT-02; ACT-03 xem. Nguồn UC-07, FR-01/02.
- Tiền: quyền phù hợp. Hậu: chi nhánh có đúng một kho.
- Chính: nhập thông tin; kiểm tra mã; tạo chi nhánh và kho cùng giao dịch.
- Ngoại lệ: sửa, tra cứu, đổi trạng thái; không xóa vật lý chứng từ; lỗi rollback.

## CORE-05 — Danh mục
Actor: ACT-02; ACT-03/04/05 xem. Nguồn UC-08, FR-03.
- Tiền: quyền phù hợp. Hậu: danh mục hợp lệ.
- Chính: thêm/sửa tên và danh mục cha; kiểm tra cha tồn tại, không chu trình; lưu.
- Ngoại lệ: dữ liệu sai hoặc chu trình, từ chối.

## CORE-06 — Hàng hóa và giá
Actor: ACT-02; ACT-03/04/05 xem hàng. Nguồn UC-09/10, FR-04/05.
- Tiền: danh mục hợp lệ. Hậu: hàng và giá chung được cập nhật.
- Chính: nhập mã, tên, đơn vị, danh mục, giá; kiểm tra; lưu; cập nhật giá qua temporal table; ACT-02 tra giá tại thời điểm chọn.
- Ngoại lệ: mã trùng, giá sai, thiếu quyền, từ chối; hóa đơn cũ giữ nguyên đơn giá.

## CORE-07 — Nhà cung cấp
Actor: ACT-02/03; ACT-04 xem. Nguồn UC-11, FR-10.
- Tiền: quyền phù hợp. Hậu: thông tin được lưu.
- Chính: tìm, thêm/sửa thông tin; kiểm tra; lưu.
- Ngoại lệ: dữ liệu sai, từ chối; giữ lịch sử chứng từ.

## CORE-08 — Tồn và lịch sử kho
Actor: ACT-02/03/04; ACT-05 chỉ xem tồn bán. Nguồn UC-12/17, FR-06/07/13/16.
- Tiền: quyền xem kho. Hậu: kết quả đúng phạm vi.
- Chính: chọn kho/hàng/thời gian; truy vấn tồn và lịch sử chứng từ; hiển thị kết quả.
- Ngoại lệ: không dữ liệu, thông báo; ACT-05 không xem giá nhập hoặc lịch sử kho.

## CORE-09 — Nhập kho
Actor: ACT-04; ACT-02/03 xem. Nguồn UC-15, FR-11/12.
- Tiền: kho, hàng, nhà cung cấp hợp lệ. Hậu: phiếu hoàn tất, tồn tăng một lần.
- Chính: lập phiếu; nhập hàng, lượng dương, giá nhập; kiểm thực tế; xác nhận; lưu chứng từ, tăng tồn, ghi biến động trong giao dịch.
- Ngoại lệ: sai dữ liệu hoặc hàng lệch, sửa trước xác nhận; lỗi rollback; không xác nhận trùng.

## CORE-10 — Xuất kho
Actor: ACT-04; ACT-02/03 xem. Nguồn UC-16, FR-14/15.
- Tiền: kho có hàng. Hậu: phiếu hoàn tất, tồn giảm một lần.
- Chính: lập phiếu, nhập hàng/lượng/lý do; kiểm tra lại tồn dưới kiểm soát đồng thời; xác nhận giảm tồn và ghi biến động.
- Ngoại lệ: thiếu tồn hoặc đã xác nhận, từ chối; lỗi rollback; không xuất riêng cho bán/chuyển.

## CORE-11 — Lập phiếu chuyển
Actor: ACT-04; ACT-02/03 xem. Nguồn UC-18, FR-17.
- Tiền: hai kho hợp lệ, khác nhau. Hậu: phiếu nháp, tồn chưa đổi.
- Chính: chọn kho nhận; nhập hàng và lượng; kiểm tra; lưu.
- Ngoại lệ: dữ liệu sai, từ chối; chỉ sửa trước xuất.

## CORE-12 — Xuất chuyển
Actor: ACT-04 kho gửi; ACT-02/03 xem. Nguồn UC-19, FR-18.
- Tiền: phiếu chưa xuất. Hậu: đang vận chuyển, tồn gửi giảm một lần.
- Chính: kiểm quyền, trạng thái, tồn; xác nhận lượng thực gửi; khóa thông tin gửi; giảm tồn, ghi biến động và trạng thái trong giao dịch.
- Ngoại lệ: thiếu tồn, sai kho, đã xuất, từ chối; lỗi rollback.

## CORE-13 — Nhận hàng và sai lệch
Actor: ACT-04 kho nhận; ACT-03 xử lý sai lệch; ACT-02 xem. Nguồn UC-20/21, FR-19/20.
- Tiền: đang vận chuyển hoặc chờ xử lý. Hậu: hoàn tất khi nhận hợp lệ, tồn nhận tăng đúng một lần.
- Chính: nhân viên nhập lượng thực nhận; so lượng gửi; nếu khớp, xác nhận tăng tồn và ghi biến động cùng giao dịch.
- Ngoại lệ: ghi sai lệch, chưa tăng tồn; quản lý nơi nhận đối chiếu với kho gửi, xác nhận hao hụt có lý do, lượng gửi = nhận + hao hụt; nhận thừa chờ đối chiếu về đúng lượng gửi. Đây là giữ quy tắc cũ để tránh mất dữ liệu, chưa chốt cơ chế lưu đơn giản hóa. Lỗi rollback; nhận trùng bị từ chối.

## CORE-14 — Lập và thanh toán hóa đơn
Actor: ACT-05; ACT-02/03 xem. Nguồn UC-22/23, FR-21/22/27.
- Tiền: hàng đang kinh doanh, đúng chi nhánh. Hậu: hóa đơn hoàn tất, tồn và điểm nhất quán.
- Chính: chọn hàng/lượng, thành viên nếu có; tính tổng theo giá bán; chọn tiền mặt hoặc chuyển khoản giả lập; kiểm lại tồn và trạng thái; ghi hóa đơn/đơn giá/thanh toán, giảm tồn, ghi biến động và trigger tích điểm trong một giao dịch.
- Ngoại lệ: sửa giỏ trước xác nhận; thiếu tồn hoặc hoàn tất trùng, từ chối; lỗi rollback. Không thu tiền thật ngoài giao dịch; không đổi điểm trong phương án này. Nếu bỏ lô chưa được duyệt, giữ kiểm tra hạn và phân bổ cũ.

## CORE-15 — Tra hóa đơn
Actor: ACT-02/03/05. Nguồn UC-24, FR-23.
- Tiền: quyền xem. Hậu: hiển thị hóa đơn đúng phạm vi.
- Chính: tìm theo mã/thời gian; xem chi tiết, đơn giá lịch sử và thanh toán.
- Ngoại lệ: không tìm thấy hoặc ngoài phạm vi, không tiết lộ dữ liệu.

## CORE-16 — Khách hàng và điểm
Actor: ACT-05; ACT-02/03 xem. Nguồn UC-26/28, FR-25/26/29.
- Tiền: quyền phù hợp. Hậu: hồ sơ hợp lệ hoặc kết quả tra cứu.
- Chính: tìm theo điện thoại; ACT-05 thêm/sửa tên và điện thoại duy nhất; xem số dư, lịch sử tích điểm và lịch sử mua theo quyền.
- Ngoại lệ: trùng điện thoại, sai dữ liệu, từ chối; không chỉnh điểm thủ công. Điểm chung toàn chuỗi, không hết hạn; tích floor(tiền thực trả/10000) đúng một lần.

## CORE-17 — Báo cáo bán
Actor: ACT-02/03. Nguồn UC-29, FR-30/32.
- Tiền: quyền báo cáo. Hậu: thống kê đúng phạm vi.
- Chính: chọn chi nhánh/thời gian; tổng hợp hóa đơn hoàn tất, doanh thu, hàng bán chạy, khách và điểm.
- Ngoại lệ: thời gian sai, thiếu quyền, từ chối; không dữ liệu, hiển thị rỗng. Bỏ chỉ tiêu trả hàng nếu phạm vi được duyệt.

## CORE-18 — Báo cáo kho
Actor: ACT-02/03. Nguồn UC-30, FR-31.
- Tiền: quyền báo cáo. Hậu: số liệu đúng phạm vi.
- Chính: chọn kho/thời gian; tổng hợp nhập xuất tồn và chuyển kho; phân biệt hàng đang chuyển với tồn tại kho.
- Ngoại lệ: sai điều kiện hoặc thiếu quyền, từ chối. Chỉ bỏ chỉ tiêu hạn và cảnh báo khi phạm vi tương ứng được duyệt.

## Yêu cầu kỹ thuật ngoài UC giao diện
Audit, backup/restore, ba vai trò CSDL, T-SQL, temporal table, kiểm thử giao dịch đồng thời, bảo mật và triển khai vẫn bắt buộc. Không dùng include để biểu diễn thứ tự thao tác. Chưa chạy test; chưa thay đặc tả cũ; chưa xác minh hướng dẫn riêng mục 5.
