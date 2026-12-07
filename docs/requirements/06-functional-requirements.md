# 6. YÊU CẦU CHỨC NĂNG

Trạng thái: Đã chốt (DEC-20).

Hệ thống có 36 yêu cầu chức năng thuộc 12 nhóm. Các chức năng dựa trên phạm vi và quy trình nghiệp vụ đã thống nhất.

## 6.1. Quản lý chi nhánh

Phạm vi và quy trình: SCP-01; BP-01.

Actor chính: ACT-02.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-01 | Cho phép thêm, cập nhật và tra cứu thông tin chi nhánh. |
| FR-02 | Cho phép cập nhật trạng thái hoạt động của chi nhánh. |

## 6.2. Quản lý hàng hóa

Phạm vi và quy trình: SCP-02; BP-02.

Actor chính: ACT-02.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-03 | Cho phép quản lý danh mục hàng hóa theo cấu trúc cha – con (DEC-43). |
| FR-04 | Cho phép thêm, cập nhật, tìm kiếm và thay đổi trạng thái kinh doanh của hàng hóa. |
| FR-05 | Cho phép quản lý giá bán thống nhất trên toàn chuỗi. |

## 6.3. Quản lý tồn kho

Phạm vi và quy trình: SCP-03; BP-12.

Actor chính: ACT-02, ACT-03, ACT-04.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-06 | Cho phép tra cứu tồn kho theo chi nhánh, hàng hóa và lô hàng, phân biệt tồn thực tế với tồn có thể bán theo quyền được cấp. |
| FR-07 | Cho phép tra cứu lịch sử biến động tồn kho và truy vết số lượng nhập, xuất, còn lại theo từng lần nhập tại kho (DEC-49). |
| FR-08 | Cho phép thiết lập mức tồn tối thiểu theo hàng hóa và chi nhánh. Cảnh báo khi số lượng đủ điều kiện bán thấp hơn ngưỡng, loại trừ hàng hết hạn và hàng đang vận chuyển (DEC-53). |
| FR-09 | Cho phép theo dõi hạn sử dụng và cảnh báo hàng sắp hết hạn trước 7 ngày. |

## 6.4. Quản lý nhà cung cấp và nhập kho

Phạm vi và quy trình: SCP-04; BP-03, BP-04.

Actor chính: ACT-02, ACT-03, ACT-04 theo quyền được cấp.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-10 | Cho phép thêm, cập nhật và tra cứu thông tin nhà cung cấp. |
| FR-11 | Cho phép lập phiếu nhập kho với hàng hóa, số lượng, giá nhập, mã lô và hạn sử dụng. Mã lô duy nhất trong phạm vi từng hàng hóa (DEC-49). |
| FR-12 | Cho phép xác nhận nhập kho, cập nhật tồn theo lô và phân biệt từng lần nhập theo thời điểm xác nhận tại kho (DEC-49). |
| FR-13 | Cho phép tra cứu lịch sử nhập kho. |

## 6.5. Quản lý xuất kho

Phạm vi và quy trình: SCP-05; BP-05.

Actor chính: ACT-04.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-14 | Cho phép lập phiếu xuất kho, ghi nhận hàng hóa, lô hàng, số lượng và lý do xuất. |
| FR-15 | Cho phép xác nhận xuất kho, kiểm tra và cập nhật tồn kho, truy vết lượng xuất theo từng lần nhập (DEC-49). |
| FR-16 | Cho phép tra cứu lịch sử xuất kho. |

## 6.6. Quản lý chuyển kho

Phạm vi và quy trình: SCP-06; BP-06.

Actor chính: ACT-04, ACT-03.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-17 | Cho phép lập phiếu chuyển giữa hai chi nhánh và điều chỉnh lô có ghi nhận trước khi xác nhận xuất (DEC-50). |
| FR-18 | Kiểm tra lại tồn và FEFO/FIFO trước khi xác nhận xuất chuyển, cập nhật tồn kho gửi và giữ nguyên thông tin thực gửi sau xác nhận (DEC-50). |
| FR-19 | Cho phép xác nhận nhận hàng và cập nhật tồn khi hoàn tất. Lần nhập của hàng chuyển đến dùng thời điểm xác nhận nhập tại kho nhận (DEC-49). |
| FR-20 | Cho phép theo dõi trạng thái chuyển kho, ghi nhận và xử lý chênh lệch theo từng dòng hàng và lô (DEC-50). |

## 6.7. Quản lý bán hàng

Phạm vi và quy trình: SCP-07; BP-07, BP-08.

Actor chính: ACT-05, ACT-03 đối với trường hợp ngoại lệ.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-21 | Cho phép tra cứu hàng hóa, lập hóa đơn và tính tổng tiền. |
| FR-22 | Ghi nhận thanh toán bằng tiền mặt hoặc chuyển khoản khi thực trả lớn hơn 0. Thực trả 0 không yêu cầu phương thức và không thu tiền. Cập nhật hóa đơn, tồn kho và điểm liên quan trong cùng giao dịch CSDL. Ghi nhận và đối chiếu việc nhận tiền theo BR-28 để tránh thu tiền, trừ tồn hoặc cộng điểm trùng (DEC-52). |
| FR-23 | Cho phép tra cứu hóa đơn và lịch sử bán hàng. |
| FR-24 | Cho phép tiếp nhận yêu cầu trả toàn bộ hóa đơn hợp lệ trong tối đa 72 giờ kể từ thanh toán thành công, theo dõi trạng thái và hoàn tất yêu cầu đang chờ đủ điểm kể cả sau 72 giờ. Hoàn tiền và điều chỉnh tồn kho, doanh thu, điểm theo quy định. Ghi nhận và đối chiếu việc hoàn tiền theo BR-28, xác định thời điểm xác nhận nhập lại tại kho theo DEC-49. |

## 6.8. Quản lý khách hàng thân thiết

Phạm vi và quy trình: SCP-08; BP-09.

Actor chính: ACT-05.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-25 | Cho phép đăng ký, cập nhật và tra cứu thông tin khách hàng thân thiết. |
| FR-26 | Cho phép tra cứu lịch sử mua hàng của khách hàng trên toàn chuỗi. |

## 6.9. Quản lý điểm thưởng

Phạm vi và quy trình: SCP-09; BP-10, BP-11.

Actor chính: ACT-05; tích điểm tự động bởi hệ thống.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-27 | Tự động tích điểm cho khách hàng thân thiết bằng Trigger khi hóa đơn được thanh toán thành công và đủ điều kiện theo BR-31, BR-35. Khi thực trả bằng 0, không phát sinh điểm thưởng mới. |
| FR-28 | Cho phép sử dụng điểm thưởng để giảm số tiền phải thanh toán. |
| FR-29 | Cho phép tra cứu số dư và lịch sử biến động điểm thưởng. |

## 6.10. Báo cáo và thống kê

Phạm vi và quy trình: SCP-10; BP-13.

Actor chính: ACT-02, ACT-03 theo phạm vi được cấp.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-30 | Cho phép xem báo cáo doanh thu, hàng bán chạy, trả hàng và hoàn tiền theo chi nhánh và thời gian. |
| FR-31 | Cho phép xem báo cáo tồn kho, nhập – xuất – tồn, chuyển kho, hàng sắp hết hạn và hàng dưới mức tồn tối thiểu. Báo cáo phân biệt tồn thực tế với tồn có thể bán và dùng tồn có thể bán để cảnh báo dưới ngưỡng (DEC-53). |
| FR-32 | Cho phép xem báo cáo khách hàng thân thiết và điểm thưởng. |

## 6.11. Quản lý tài khoản và phân quyền

Phạm vi và quy trình: SCP-11; BP-14.

Actor chính: ACT-01; tất cả người dùng đối với đăng nhập, đăng xuất.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-33 | Cho phép người dùng đăng nhập và đăng xuất. |
| FR-34 | Cho phép quản lý tài khoản, trạng thái tài khoản, vai trò và phạm vi chi nhánh của người dùng. |
| FR-35 | Cho phép kiểm tra quyền truy cập, ghi nhận và tra cứu lịch sử thao tác cần thiết. |

## 6.12. Quản trị hệ thống

Phạm vi và quy trình: SCP-12; BP-15.

Actor chính: ACT-01.

| Mã | Yêu cầu chức năng |
|---|---|
| FR-36 | Hỗ trợ quản trị viên thực hiện sao lưu và phục hồi cơ sở dữ liệu. |

Sao lưu và phục hồi có thể thực hiện bằng công cụ quản trị CSDL hoặc script, không bắt buộc có giao diện riêng. Quyền cụ thể theo 12-permission-matrix.md. Các quy định nghiệp vụ đã chốt vẫn được áp dụng.
