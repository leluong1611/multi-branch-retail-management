# 10. QUY TẮC NGHIỆP VỤ

Trạng thái: Đã chốt (DEC-29 đến DEC-36).

## 10.1. Chi nhánh và hàng hóa

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-01 | Mã chi nhánh duy nhất. | UC-07 |
| BR-02 | Mỗi chi nhánh có một kho riêng. | UC-07 |
| BR-03 | Mã hàng hóa duy nhất toàn chuỗi. | UC-09 |
| BR-04 | Giá bán thống nhất toàn chuỗi. | UC-10 |
| BR-05 | Không xóa vật lý dữ liệu đã phát sinh giao dịch. | UC-07, UC-09, UC-11 |

## 10.2. Tồn kho và hạn sử dụng

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-06 | Tồn kho không âm. | UC-15, UC-16, UC-19, UC-23 |
| BR-07 | Quản lý tồn theo chi nhánh, hàng hóa và lô. Mã lô duy nhất trong phạm vi từng hàng hóa. Phân biệt các lần nhập cùng lô và truy vết được số lượng nhập, xuất, còn lại theo từng lần nhập tại kho (DEC-49). | UC-12, UC-15, UC-16, UC-19, UC-20, UC-21, UC-23, UC-25 |
| BR-08 | Không bán từ ngày hết hạn ghi trên lô. | UC-22, UC-23 |
| BR-09 | Khi bán và chuyển kho, FEFO ưu tiên lô còn hạn có hạn gần nhất. Nếu cùng hạn, xét FIFO theo BR-10 (DEC-49). | UC-19, UC-23 |
| BR-10 | Hàng không có hạn để trống ngày hết hạn và áp dụng FIFO. Mỗi mặt hàng thống nhất một loại quản lý hạn. FIFO dựa trên thời điểm xác nhận nhập tại kho hiện tại. Hàng chuyển đến và hàng trả được nhập lại dùng thời điểm xác nhận nhập tại kho đó (DEC-49). | UC-15, UC-19, UC-20, UC-21, UC-23, UC-25 |
| BR-11 | Cảnh báo hàng sắp hết hạn trước 7 ngày. | UC-14 |
| BR-12 | Cảnh báo khi số lượng đủ điều kiện bán thấp hơn mức tồn tối thiểu của hàng tại chi nhánh. Loại trừ hàng hết hạn và hàng đang vận chuyển. Báo cáo phân biệt tồn thực tế với tồn có thể bán (DEC-53). | UC-13, UC-14, UC-30 |

## 10.3. Nhập và xuất kho

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-13 | Số lượng nhập, xuất lớn hơn 0. | UC-15, UC-16 |
| BR-14 | Chỉ tăng tồn khi xác nhận nhập thành công. | UC-15 |
| BR-15 | Chỉ giảm tồn khi xác nhận xuất thành công và đủ tồn. | UC-16 |
| BR-16 | Phiếu xuất có lý do. | UC-16 |
| BR-17 | Không lập thêm phiếu xuất để trừ tồn lần nữa cho bán hàng hoặc chuyển kho. | UC-16, UC-19, UC-23 |

## 10.4. Chuyển kho

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-18 | Chi nhánh gửi và nhận khác nhau. | UC-18 |
| BR-19 | Chỉ xuất chuyển phiếu đã lập, chưa xác nhận xuất và đủ tồn. Cho phép điều chỉnh lô trước khi xác nhận xuất và phải ghi nhận việc thay đổi, kể cả khi hệ thống đề xuất lô khác. Kiểm tra lại tồn và FEFO/FIFO trước khi xác nhận. Giữ nguyên thông tin thực gửi sau xác nhận (DEC-50). | UC-18, UC-19 |
| BR-20 | Xác nhận xuất chuyển giảm tồn gửi tương ứng. | UC-19 |
| BR-21 | Chỉ tăng tồn nhận khi hoàn tất xác nhận nhận hàng. | UC-20, UC-21 |
| BR-22 | Hàng đang vận chuyển không tính vào tồn có thể bán ở kho nhận. | UC-19, UC-20 |
| BR-23 | Ghi sai lệch theo từng dòng hàng và lô. Nhận thiếu: quản lý chi nhánh nhận xác nhận hao hụt, ghi lý do và số thực nhận trước khi hoàn tất. Nhận thừa: ghi sai lệch, chưa hoàn tất đến khi đối chiếu đúng số gửi (DEC-50). | UC-20, UC-21 |

## 10.5. Bán hàng và thanh toán

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-24 | Số lượng bán lớn hơn 0 và không vượt tồn có thể bán. | UC-22, UC-23 |
| BR-25 | Hóa đơn lưu giá bán tại thời điểm mua. | UC-22, UC-23 |
| BR-26 | Khi thực trả lớn hơn 0, hóa đơn dùng một phương thức là tiền mặt hoặc chuyển khoản. Khi thực trả bằng 0, hóa đơn được hoàn tất mà không yêu cầu phương thức, không thu tiền và không tích thêm điểm (DEC-41). | UC-23 |
| BR-27 | Không xác nhận thanh toán thành công nhiều lần cho một hóa đơn. | UC-23 |
| BR-28 | Khi lỗi xảy ra sau nhận tiền hoặc hoàn tiền, thông báo và đối chiếu trước khi xử lý lại. Nếu đã nhận tiền và không thể hoàn tất bán hàng, hoàn lại tiền. Dữ liệu đối chiếu phải tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Nếu CSDL mất kết nối hoàn toàn, phải có bằng chứng đối chiếu bên ngoài trước khi xử lý lại. Ngăn thu tiền, hoàn tiền, trừ tồn hoặc cộng điểm trùng. Không tích hợp ngân hàng thật (DEC-52). | UC-23, UC-25 |

## 10.6. Khách hàng và điểm thưởng

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-29 | Số điện thoại thành viên không trùng. | UC-26 |
| BR-30 | Chỉ thành viên được tích và dùng điểm. | UC-23, UC-27 |
| BR-31 | Cứ 10.000 đồng thực trả sau giảm điểm được 1 điểm, làm tròn xuống. | UC-23 |
| BR-32 | 1 điểm sử dụng bằng 100 đồng. | UC-27 |
| BR-33 | Điểm không hết hạn. | UC-28 |
| BR-34 | Điểm dùng không vượt số dư; tiền giảm không vượt giá trị hóa đơn. | UC-27 |
| BR-35 | Điểm chỉ cập nhật khi giao dịch thành công; tích bằng Trigger, không tích trùng hóa đơn. | UC-23, UC-27 |

## 10.7. Trả hàng và hoàn tiền

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-36 | Chỉ trả toàn bộ hóa đơn, có hóa đơn gốc và tại chi nhánh đã mua. Kiểm tra giới hạn tối đa 72 giờ từ thanh toán thành công tại thời điểm tiếp nhận yêu cầu hợp lệ. Yêu cầu hợp lệ đang chờ đủ điểm thu hồi có thể tiếp tục sau 72 giờ (DEC-51). | UC-25 |
| BR-37 | Hàng còn nguyên vẹn, chưa mở bao bì hoặc có lỗi được xác nhận. | UC-25 |
| BR-38 | Chỉ nhập lại tồn có thể bán đối với hàng đủ điều kiện bán. | UC-25 |
| BR-39 | Hoàn tiền thực trả, hoàn điểm đã dùng, thu hồi điểm đã tích. Kiểm tra số dư hiện tại cộng điểm được hoàn đủ thu hồi; nếu thiếu, chờ quản lý và chưa hoàn tất. | UC-25 |
| BR-40 | Mỗi hóa đơn chỉ hoàn tất trả hàng một lần. | UC-25 |

## 10.8. Ghi chú triển khai

Các quy tắc được kiểm tra bằng ràng buộc, giao dịch, Trigger hoặc xử lý nghiệp vụ phù hợp. Chưa chốt thiết kế SQL. Quyền truy cập và xử lý đồng thời vẫn tuân theo FR/NFR đã chốt. Ví dụ trả hàng: số dư 10, hoàn 50, thu hồi 19 thì còn 41 điểm. Hóa đơn thực trả 0 vẫn ghi nhận bán hàng, giảm tồn và trừ điểm đã dùng.
