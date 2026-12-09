# 9. ĐẶC TẢ CHI TIẾT USE CASE

Trạng thái: Đã chốt (DEC-23 đến DEC-28).

Ngoại trừ đăng nhập, người dùng phải được xác thực và có quyền phù hợp. UC-06 có thể thực hiện qua công cụ CSDL. Các bước cập nhật dữ liệu liên quan trong một nghiệp vụ phải thực hiện cùng giao dịch.

## UC-01 – Đăng nhập

- Actor: Tất cả.
- FR: FR-33.
- Mô tả: Truy cập hệ thống.
- Tiền điều kiện: Có tài khoản.
- Hậu điều kiện: Đăng nhập theo quyền.

Luồng chính:

1. Mở trang đăng nhập.
2. nhập tên và mật khẩu.
3. kiểm tra thông tin.
4. xác định vai trò và chi nhánh.
5. hiển thị giao diện.

Luồng thay thế và ngoại lệ: Sai thông tin hoặc tài khoản khóa: từ chối.

## UC-02 – Đăng xuất

- Actor: Tất cả.
- FR: FR-33.
- Mô tả: Kết thúc phiên.
- Tiền điều kiện: Đã đăng nhập.
- Hậu điều kiện: Phiên kết thúc.

Luồng chính:

1. Chọn đăng xuất.
2. kết thúc phiên.
3. về trang đăng nhập.

Luồng thay thế và ngoại lệ: Phiên hết hạn: về trang đăng nhập.

## UC-03 – Quản lý tài khoản

- Actor: ACT-01.
- FR: FR-34.
- Mô tả: Quản lý tài khoản nhân viên.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Tài khoản cập nhật.

Luồng chính:

1. Mở danh sách.
2. thêm hoặc sửa.
3. nhập thông tin.
4. kiểm tra.
5. lưu.

Luồng thay thế và ngoại lệ: Tra cứu, khóa hoặc mở khóa; trùng tên hoặc dữ liệu sai: không lưu.

## UC-04 – Phân quyền người dùng

- Actor: ACT-01.
- FR: FR-34, FR-35.
- Mô tả: Gán vai trò và phạm vi.
- Tiền điều kiện: Tài khoản tồn tại.
- Hậu điều kiện: Quyền cập nhật.

Luồng chính:

1. Chọn tài khoản.
2. chọn vai trò.
3. chọn chi nhánh nếu cần.
4. kiểm tra.
5. lưu.

Luồng thay thế và ngoại lệ: Vai trò hoặc chi nhánh sai: từ chối.

## UC-05 – Tra cứu nhật ký hệ thống

- Actor: ACT-01.
- FR: FR-35.
- Mô tả: Theo dõi thao tác.
- Tiền điều kiện: Có quyền xem.
- Hậu điều kiện: Hiển thị nhật ký.

Luồng chính:

1. Mở nhật ký.
2. chọn điều kiện.
3. truy vấn.
4. hiển thị.

Luồng thay thế và ngoại lệ: Không có dữ liệu: thông báo.

## UC-06 – Sao lưu và phục hồi CSDL

- Actor: ACT-01.
- FR: FR-36.
- Mô tả: Bảo vệ dữ liệu.
- Tiền điều kiện: Có quyền CSDL và công cụ.
- Hậu điều kiện: Có bản sao lưu hoặc dữ liệu phục hồi.

Luồng chính:

1. Chọn sao lưu.
2. thực hiện.
3. kiểm tra file.

Luồng thay thế và ngoại lệ: Phục hồi: chọn bản hợp lệ, phục hồi, kiểm tra dữ liệu; lỗi file hoặc quyền: báo lỗi.

## UC-07 – Quản lý chi nhánh

- Actor: ACT-02.
- FR: FR-01, FR-02.
- Mô tả: Quản lý chi nhánh.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Chi nhánh được lưu.

Luồng chính:

1. Mở danh sách.
2. thêm.
3. nhập thông tin.
4. kiểm tra mã.
5. lưu và thiết lập kho riêng.

Luồng thay thế và ngoại lệ: Sửa, tìm kiếm, đổi trạng thái; trùng mã hoặc sai dữ liệu: không lưu.

## UC-08 – Quản lý danh mục hàng hóa

- Actor: ACT-02.
- FR: FR-03.
- Mô tả: Phân loại hàng.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Danh mục cập nhật.

Luồng chính:

1. Mở danh mục.
2. thêm hoặc sửa.
3. kiểm tra.
4. lưu.

Luồng thay thế và ngoại lệ: Tra cứu; vi phạm ràng buộc: không lưu.

## UC-09 – Quản lý hàng hóa

- Actor: ACT-02.
- FR: FR-04.
- Mô tả: Danh mục hàng chung.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Hàng hóa cập nhật.

Luồng chính:

1. Thêm hàng.
2. nhập mã, tên, danh mục, đơn vị và thông tin cần thiết.
3. kiểm tra.
4. lưu.

Luồng thay thế và ngoại lệ: Sửa, tìm kiếm, đổi trạng thái; trùng mã hoặc sai dữ liệu: từ chối.

## UC-10 – Cập nhật giá bán

- Actor: ACT-02.
- FR: FR-05.
- Mô tả: Giá chung toàn chuỗi.
- Tiền điều kiện: Hàng tồn tại.
- Hậu điều kiện: Giá hiện tại cập nhật.

Luồng chính:

1. Chọn hàng.
2. nhập giá mới.
3. kiểm tra.
4. xác nhận.
5. lưu.

Luồng thay thế và ngoại lệ: Giá sai: từ chối; không đổi giá hóa đơn cũ.

## UC-11 – Quản lý nhà cung cấp

- Actor: ACT-02, ACT-03.
- FR: FR-10.
- Mô tả: Quản lý đơn vị cung cấp.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Thông tin được lưu.

Luồng chính:

1. Mở danh sách.
2. thêm hoặc sửa.
3. nhập thông tin.
4. kiểm tra.
5. lưu.

Luồng thay thế và ngoại lệ: Tìm kiếm; sai dữ liệu: không lưu.

## UC-12 – Tra cứu tồn kho

- Actor: ACT-02, ACT-03, ACT-04.
- FR: FR-06, FR-07.
- Mô tả: Xem tồn và biến động.
- Tiền điều kiện: Có quyền xem kho.
- Hậu điều kiện: Hiển thị tồn.

Luồng chính:

1. Chọn chi nhánh trong phạm vi.
2. chọn hàng hoặc lô.
3. truy vấn.
4. hiển thị tồn thực tế và tồn có thể bán theo quyền được cấp.

Luồng thay thế và ngoại lệ: Xem lịch sử biến động và truy vết số nhập, xuất, còn lại theo lần nhập. Nếu không có dữ liệu hoặc quyền thì thông báo.

## UC-13 – Thiết lập mức tồn tối thiểu

- Actor: ACT-02, ACT-03.
- FR: FR-08.
- Mô tả: Đặt ngưỡng cảnh báo.
- Tiền điều kiện: Hàng và chi nhánh tồn tại.
- Hậu điều kiện: Ngưỡng cập nhật.

Luồng chính:

1. Chọn chi nhánh.
2. chọn hàng.
3. nhập ngưỡng.
4. kiểm tra.
5. lưu.

Luồng thay thế và ngoại lệ: Ngưỡng sai hoặc thiếu quyền: từ chối.

## UC-14 – Kiểm tra cảnh báo tồn kho và hạn sử dụng

- Actor: ACT-02, ACT-03, ACT-04.
- FR: FR-08, FR-09.
- Mô tả: Phát hiện thiếu hàng và hết hạn.
- Tiền điều kiện: Có quyền xem kho.
- Hậu điều kiện: Hiển thị cảnh báo.

Luồng chính:

1. Mở cảnh báo.
2. chọn chi nhánh.
3. xác định số lượng đủ điều kiện bán, loại trừ hàng hết hạn và đang vận chuyển, rồi so sánh với ngưỡng (DEC-53).
4. hiển thị hàng dưới ngưỡng, sắp hết hạn trong 7 ngày và đã hết hạn.

Luồng thay thế và ngoại lệ: Không có cảnh báo: danh sách trống.

## UC-15 – Nhập kho

- Actor: ACT-04.
- FR: FR-11, FR-12.
- Mô tả: Nhập hàng từ nhà cung cấp.
- Tiền điều kiện: Chi nhánh, nhà cung cấp, hàng hợp lệ.
- Hậu điều kiện: Phiếu hoàn tất, tồn tăng đúng.

Luồng chính:

1. Lập phiếu.
2. chọn nhà cung cấp.
3. thêm hàng.
4. nhập số lượng, giá nhập, mã lô, hạn.
5. kiểm tra thực tế.
6. xác nhận.
7. lưu phiếu, ghi thời điểm xác nhận nhập tại kho và tăng tồn theo lô. Phân biệt lần nhập này với các lần nhập khác cùng lô (DEC-49).
8. báo thành công.

Luồng thay thế và ngoại lệ: Sai dữ liệu: sửa; hàng không khớp: điều chỉnh hoặc từ chối; lỗi CSDL: hoàn tác.

## UC-16 – Xuất kho

- Actor: ACT-04.
- FR: FR-14, FR-15.
- Mô tả: Xuất hàng hỏng, hết hạn hoặc lý do khác.
- Tiền điều kiện: Hàng có trong kho.
- Hậu điều kiện: Phiếu hoàn tất, tồn giảm.

Luồng chính:

1. Lập phiếu.
2. chọn hàng và lô.
3. nhập số lượng, lý do.
4. kiểm tra tồn.
5. xác nhận.
6. lưu, giảm tồn và ghi số lượng xuất theo lần nhập để đối chiếu phần còn lại (DEC-49).

Luồng thay thế và ngoại lệ: Vượt tồn: từ chối; lỗi CSDL: hoàn tác; không xuất riêng cho bán hoặc chuyển kho.

## UC-17 – Tra cứu lịch sử nhập, xuất kho

- Actor: ACT-02, ACT-03, ACT-04 theo phạm vi quyền trong ma trận phân quyền.
- FR: FR-13, FR-16.
- Mô tả: Xem giao dịch kho.
- Tiền điều kiện: Có quyền xem kho.
- Hậu điều kiện: Hiển thị phiếu.

Luồng chính:

1. Chọn loại phiếu.
2. thời gian.
3. tìm kiếm.
4. xem chi tiết.

Luồng thay thế và ngoại lệ: Không tìm thấy: thông báo.

## UC-18 – Lập phiếu chuyển kho

- Actor: ACT-04.
- FR: FR-17.
- Mô tả: Yêu cầu chuyển hàng.
- Tiền điều kiện: Hai chi nhánh hợp lệ.
- Hậu điều kiện: Phiếu được lập, chưa đổi tồn.

Luồng chính:

1. Chọn kho nhận.
2. thêm hàng, lô, số lượng.
3. kiểm tra.
4. lưu.

Luồng thay thế và ngoại lệ: Cho phép điều chỉnh lô có ghi nhận khi phiếu chưa xác nhận xuất (DEC-50). Nếu trùng chi nhánh hoặc dữ liệu sai thì không lưu.

## UC-19 – Xác nhận xuất chuyển

- Actor: ACT-04.
- FR: FR-18.
- Mô tả: Xác nhận hàng rời kho gửi.
- Tiền điều kiện: Phiếu đã lập, chưa xuất; nhân viên kho gửi.
- Hậu điều kiện: Tồn gửi giảm, hàng đang vận chuyển.

Luồng chính:

1. Chọn phiếu.
2. kiểm tra trạng thái.
3. kiểm tra lại tồn theo lô và FEFO/FIFO. Nếu cần thay lô, ghi nhận điều chỉnh trước khi xác nhận. Hệ thống không tự thay lô mà không ghi nhận (DEC-50).
4. xác nhận và giữ nguyên thông tin thực gửi từ thời điểm này.
5. giảm tồn gửi, ghi số lượng xuất theo lần nhập tại kho gửi (DEC-49).
6. chuyển trạng thái đang vận chuyển.

Luồng thay thế và ngoại lệ: Thiếu hàng hoặc đã xuất: từ chối; lỗi CSDL: hoàn tác.

## UC-20 – Xác nhận nhận hàng

- Actor: ACT-04.
- FR: FR-19.
- Mô tả: Xác nhận hàng đến kho.
- Tiền điều kiện: Phiếu đang vận chuyển đến chi nhánh của nhân viên.
- Hậu điều kiện: Tồn nhận tăng khi hoàn tất.

Luồng chính:

1. Chọn phiếu.
2. kiểm tra hàng thực tế.
3. nhập số lượng nhận theo từng dòng hàng và lô.
4. đối chiếu với thông tin thực gửi đã xác nhận.
5. xác nhận.
6. tăng tồn nhận và hoàn tất. Dùng thời điểm xác nhận nhập ở kho nhận khi xét FIFO (DEC-49).

Luồng thay thế và ngoại lệ: Sai lệch: ghi nhận, chuyển UC-21, chưa tăng tồn có thể bán; đã nhận: từ chối; lỗi CSDL: hoàn tác.

## UC-21 – Theo dõi và xử lý sai lệch chuyển kho

- Actor: ACT-03, ACT-04.
- FR: FR-20.
- Mô tả: Theo dõi và xử lý chênh lệch.
- Tiền điều kiện: Phiếu tồn tại.
- Hậu điều kiện: Sai lệch được ghi nhận; nếu hao hụt được xác nhận thì phiếu hoàn tất.

Luồng chính:

1. Tra cứu phiếu.
2. xem trạng thái và số lượng.
3. nhân viên ghi thực nhận nếu lệch và chỉ rõ dòng hàng, lô (DEC-50).
4. quản lý kiểm tra nguyên nhân.
5. nếu xác nhận thiếu do hao hụt, ghi lý do và số lượng hao hụt, xác nhận thực nhận.
6. cập nhật tồn nhận theo thực nhận và hoàn tất trong cùng giao dịch. Dùng thời điểm xác nhận nhập ở kho nhận khi xét FIFO (DEC-49).

Luồng thay thế và ngoại lệ: Chưa rõ nguyên nhân: giữ chưa hoàn tất; nhận thừa: ghi sai lệch, giữ chưa hoàn tất đến khi đối chiếu đúng số gửi; lỗi CSDL: hoàn tác.

## UC-22 – Lập hóa đơn bán hàng

- Actor: ACT-05.
- FR: FR-21.
- Mô tả: Lập hóa đơn.
- Tiền điều kiện: Hàng đang kinh doanh.
- Hậu điều kiện: Hóa đơn được lập, chưa trừ tồn.

Luồng chính:

1. Lập hóa đơn.
2. tìm và chọn hàng.
3. nhập số lượng.
4. kiểm tra tồn và hạn.
5. tính tổng tiền.
6. xác định thành viên nếu có.
7. chuyển thanh toán.

Luồng thay thế và ngoại lệ: Sửa số lượng hoặc bỏ hàng trước thanh toán; thiếu tồn, hết hạn hoặc ngừng kinh doanh: từ chối.

## UC-23 – Thanh toán hóa đơn

- Actor: ACT-05.
- FR: FR-22, FR-27.
- Mô tả: Hoàn tất bán hàng.
- Tiền điều kiện: Hóa đơn hợp lệ, chưa thanh toán.
- Hậu điều kiện: Hóa đơn đã thanh toán, tồn kho và điểm thưởng liên quan được cập nhật nhất quán.

Luồng chính:

1. Kiểm tra hóa đơn. Thực hiện UC-27 nếu khách dùng điểm, sau đó xác định số tiền thực trả.
2. Nếu thực trả lớn hơn 0, chọn một phương thức là tiền mặt hoặc chuyển khoản và xác nhận đã nhận đủ tiền. Ghi dữ liệu phục vụ đối chiếu nhận tiền theo DR-19. Nếu thực trả bằng 0, tiếp tục mà không yêu cầu phương thức và không thu tiền (DEC-41, BR-26).
3. Kiểm tra lại tồn có thể bán, hạn sử dụng và điểm đã dùng nếu có.
4. Trong cùng một giao dịch CSDL, ghi nhận hóa đơn đã thanh toán và thông tin thanh toán (DR-17, DR-19), giảm tồn theo FEFO/FIFO và truy vết lượng lấy theo lần nhập (DR-07, DR-09, DR-18), trừ điểm đã dùng nếu có và cập nhật lịch sử điểm liên quan (DR-20, DR-21). Trigger tích điểm theo BR-31 và BR-35 nếu đủ điều kiện. Thực trả bằng 0 không phát sinh điểm thưởng mới.
5. Hoàn tất sau khi giao dịch CSDL thành công.

Luồng thay thế và ngoại lệ: Thiếu tồn hoặc điểm, chưa nhận đủ tiền khi thực trả lớn hơn 0, hoặc hóa đơn đã thanh toán thì không hoàn tất giao dịch. Khi có lỗi CSDL, hoàn tác và thông báo. Nếu đã nhận tiền, đối chiếu dữ liệu tồn tại độc lập với phần bị hoàn tác trước khi xử lý lại. Nếu CSDL mất kết nối hoàn toàn, cần bằng chứng đối chiếu bên ngoài trước khi xử lý lại. Hoàn lại tiền nếu không thể hoàn tất, và tránh thu tiền, hoàn tiền, trừ tồn hoặc cộng điểm trùng (BR-28, DEC-52).

## UC-24 – Tra cứu hóa đơn

- Actor: ACT-02, ACT-03, ACT-05 theo phạm vi quyền trong ma trận phân quyền.
- FR: FR-23.
- Mô tả: Xem hóa đơn.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Hiển thị hóa đơn.

Luồng chính:

1. Nhập mã hoặc điều kiện.
2. truy vấn.
3. chọn hóa đơn.
4. xem chi tiết.

Luồng thay thế và ngoại lệ: Không tìm thấy hoặc ngoài phạm vi quyền: thông báo.

## UC-25 – Trả hàng và hoàn tiền

- Actor: ACT-05, ACT-03.
- FR: FR-24.
- Mô tả: Trả toàn bộ hóa đơn.
- Tiền điều kiện: Có hóa đơn gốc đã thanh toán, đủ điều kiện trả.
- Hậu điều kiện: Ghi trả hàng, hoàn tiền và điều chỉnh dữ liệu.

Luồng chính:

1. Tiếp nhận.
2. tra hóa đơn.
3. kiểm tra đúng chi nhánh và giới hạn tối đa 72 giờ từ thanh toán thành công tại thời điểm tiếp nhận.
4. kiểm tra hàng nguyên vẹn chưa mở bao bì hoặc lỗi được xác nhận.
5. lập chứng từ trả toàn bộ, ghi thời điểm tiếp nhận yêu cầu hợp lệ và trạng thái (DEC-51).
6. kiểm tra số dư hiện tại cộng điểm được hoàn đủ thu hồi.
7. ghi hoàn tiền thực trả và dữ liệu đối chiếu theo DR-19. Hoàn điểm đã dùng, thu hồi điểm đã tích, nhập lại hàng đủ điều kiện bán và điều chỉnh doanh thu. Ghi thời điểm xác nhận nhập lại tại kho để xét FIFO (DEC-49). Cập nhật trạng thái và thời điểm hoàn tất khi giao dịch CSDL thành công.

Luồng thay thế và ngoại lệ: Quá hạn, sai chi nhánh, đã trả hoặc không đủ điều kiện: từ chối; thiếu điểm thu hồi: ghi trạng thái chờ quản lý, chỉ hoàn tất khi đủ điểm. Yêu cầu hợp lệ đã tiếp nhận trong hạn được tiếp tục sau 72 giờ. Khi lỗi CSDL, hoàn tác giao dịch nghiệp vụ, giữ dữ liệu đối chiếu độc lập và đối chiếu việc hoàn tiền thực tế theo BR-28 trước khi xử lý lại. Nếu CSDL mất kết nối hoàn toàn, cần bằng chứng đối chiếu bên ngoài. Không hoàn tiền trùng.

## UC-26 – Quản lý khách hàng thân thiết

- Actor: ACT-05.
- FR: FR-25, FR-26.
- Mô tả: Quản lý thành viên.
- Tiền điều kiện: Có quyền.
- Hậu điều kiện: Hồ sơ lưu hoặc hiển thị.

Luồng chính:

1. Nhập thông tin.
2. kiểm tra số điện thoại.
3. tạo hồ sơ.
4. báo thành công.

Luồng thay thế và ngoại lệ: Sửa, tìm kiếm, xem lịch sử mua toàn chuỗi; trùng điện thoại hoặc dữ liệu sai: từ chối.

## UC-27 – Sử dụng điểm thưởng

- Actor: ACT-05.
- FR: FR-28.
- Mô tả: Giảm tiền thanh toán.
- Tiền điều kiện: Khách thành viên có điểm.
- Hậu điều kiện: Tính giảm trừ, chỉ trừ điểm khi thanh toán thành công.

Luồng chính:

1. Tra khách.
2. nhập điểm muốn dùng.
3. kiểm tra số dư.
4. quy đổi 100 đồng/điểm.
5. kiểm tra không vượt giá hóa đơn.
6. tính tiền còn lại.
7. tiếp tục UC-23.

Luồng thay thế và ngoại lệ: Thiếu điểm hoặc dữ liệu sai: nhập lại.

## UC-28 – Tra cứu điểm thưởng

- Actor: ACT-02, ACT-03, ACT-05 theo phạm vi quyền trong ma trận phân quyền.
- FR: FR-29.
- Mô tả: Xem số dư và lịch sử.
- Tiền điều kiện: Thành viên tồn tại.
- Hậu điều kiện: Hiển thị điểm.

Luồng chính:

1. Tìm khách.
2. chọn khách.
3. truy vấn.
4. hiển thị số dư và lịch sử tích, dùng, điều chỉnh.

Luồng thay thế và ngoại lệ: Không tìm thấy: thông báo.

## UC-29 – Xem báo cáo bán hàng

- Actor: ACT-02, ACT-03.
- FR: FR-30, FR-32.
- Mô tả: Theo dõi bán hàng và khách.
- Tiền điều kiện: Có quyền báo cáo.
- Hậu điều kiện: Hiển thị thống kê.

Luồng chính:

1. Mở báo cáo.
2. chọn loại, chi nhánh, thời gian.
3. kiểm tra quyền.
4. tổng hợp.
5. hiển thị doanh thu, hàng bán chạy, khách thân thiết, điểm, trả hàng và hoàn tiền.

Luồng thay thế và ngoại lệ: Thời gian sai, không có dữ liệu hoặc thiếu quyền: thông báo.

## UC-30 – Xem báo cáo kho hàng

- Actor: ACT-02, ACT-03.
- FR: FR-31.
- Mô tả: Theo dõi kho.
- Tiền điều kiện: Có quyền báo cáo.
- Hậu điều kiện: Hiển thị thống kê.

Luồng chính:

1. Chọn báo cáo kho.
2. chọn chi nhánh, loại, thời gian nếu cần.
3. kiểm tra quyền.
4. tổng hợp.
5. hiển thị riêng tồn thực tế và tồn có thể bán, cùng nhập xuất tồn, chuyển kho và cảnh báo sắp hết hạn. Cảnh báo dưới ngưỡng theo số lượng đủ điều kiện bán, loại trừ hàng hết hạn và hàng đang vận chuyển (DEC-53).

Luồng thay thế và ngoại lệ: Điều kiện sai, không có dữ liệu hoặc thiếu quyền: thông báo.

## Quan hệ Use Case

UC-27 «extend» UC-23 khi khách muốn dùng điểm và đủ điều kiện. Không dùng Include để thể hiện thứ tự chuyển kho hay đăng nhập.

## Quy định áp dụng chung

- FEFO cho lô còn hạn có hạn gần nhất. Nếu cùng hạn hoặc hàng không có hạn, xét FIFO theo thời điểm xác nhận nhập tại kho hiện tại (DEC-49). Mỗi mặt hàng thống nhất một loại quản lý hạn. Không bán từ ngày hết hạn.
- Tích điểm làm tròn xuống tiền thực trả / 10.000; 1 điểm dùng bằng 100 đồng. Không cộng điểm hai lần.
- Chuyển kho thiếu: số gửi = số thực nhận + hao hụt được xác nhận. Không tính hàng đang chuyển vào tồn có thể bán ở kho nhận.
- Hoàn tác SQL không hoàn lại tiền thực tế. Phải đối chiếu trước khi thử lại hoặc hoàn tiền.
- Quyền chi tiết và các trường hợp chưa quy định sẽ được làm rõ ở bước BR và ma trận phân quyền.

## Bổ sung theo DEC-30 đến DEC-36

UC-21 và UC-25 áp dụng quy tắc nhận thừa và thu hồi điểm trong [quy tắc nghiệp vụ](10-business-rules.md).


Quyền thao tác và quyền chỉ xem áp dụng theo 12-permission-matrix.md (DEC-45). Danh sách Actor chính không bao gồm mọi quyền chỉ xem bổ sung. Quản lý chi nhánh nhận xác nhận hao hụt sau đối chiếu; nhân viên kho chỉ ghi sai lệch. Quản trị viên tạo tài khoản.
