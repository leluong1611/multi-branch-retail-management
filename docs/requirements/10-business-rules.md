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
| BR-07 | Quản lý tồn theo chi nhánh, hàng hóa và lô. | UC-12, UC-15 |
| BR-08 | Không bán từ ngày hết hạn ghi trên lô. | UC-22, UC-23 |
| BR-09 | Bán và chuyển kho ưu tiên lô còn hạn có hạn gần nhất (FEFO); cùng hạn ưu tiên lô nhập trước. | UC-19, UC-23 |
| BR-10 | Hàng không có hạn để trống ngày hết hạn và áp dụng FIFO. Mỗi mặt hàng thống nhất một loại quản lý hạn sử dụng. | UC-15, UC-19, UC-23 |
| BR-11 | Cảnh báo hàng sắp hết hạn trước 7 ngày. | UC-14 |
| BR-12 | Cảnh báo khi tồn thấp hơn mức tối thiểu riêng của hàng tại chi nhánh. | UC-13, UC-14 |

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
| BR-19 | Chỉ xuất chuyển phiếu đã lập, chưa xuất và đủ tồn. | UC-19 |
| BR-20 | Xác nhận xuất chuyển giảm tồn gửi tương ứng. | UC-19 |
| BR-21 | Chỉ tăng tồn nhận khi hoàn tất xác nhận nhận hàng. | UC-20, UC-21 |
| BR-22 | Hàng đang vận chuyển không tính vào tồn có thể bán ở kho nhận. | UC-19, UC-20 |
| BR-23 | Nhận thiếu: quản lý xác nhận hao hụt, ghi lý do và số thực nhận trước khi hoàn tất. Nhận thừa: ghi sai lệch, chưa hoàn tất đến khi đối chiếu đúng số gửi. | UC-21 |

## 10.5. Bán hàng và thanh toán

| Mã | Quy tắc | Use Case |
|---|---|---|
| BR-24 | Số lượng bán lớn hơn 0 và không vượt tồn có thể bán. | UC-22, UC-23 |
| BR-25 | Hóa đơn lưu giá bán tại thời điểm mua. | UC-22, UC-23 |
| BR-26 | Khi thực trả lớn hơn 0, hóa đơn dùng một phương thức là tiền mặt hoặc chuyển khoản. Khi thực trả bằng 0, hóa đơn được hoàn tất mà không yêu cầu phương thức, không thu tiền và không tích thêm điểm (DEC-41). | UC-23 |
| BR-27 | Không xác nhận thanh toán thành công nhiều lần cho một hóa đơn. | UC-23 |
| BR-28 | Nếu CSDL lỗi sau nhận tiền, thông báo, đối chiếu và hoàn tiền nếu không thể hoàn tất. | UC-23 |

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
| BR-36 | Chỉ trả toàn bộ hóa đơn trong tối đa 72 giờ từ lúc thanh toán thành công, có hóa đơn gốc và tại chi nhánh đã mua. | UC-25 |
| BR-37 | Hàng còn nguyên vẹn, chưa mở bao bì hoặc có lỗi được xác nhận. | UC-25 |
| BR-38 | Chỉ nhập lại tồn có thể bán đối với hàng đủ điều kiện bán. | UC-25 |
| BR-39 | Hoàn tiền thực trả, hoàn điểm đã dùng, thu hồi điểm đã tích. Kiểm tra số dư hiện tại cộng điểm được hoàn đủ thu hồi; nếu thiếu, chờ quản lý và chưa hoàn tất. | UC-25 |
| BR-40 | Mỗi hóa đơn chỉ hoàn tất trả hàng một lần. | UC-25 |

## 10.8. Ghi chú triển khai

Các quy tắc được kiểm tra bằng ràng buộc, giao dịch, Trigger hoặc xử lý nghiệp vụ phù hợp. Chưa chốt thiết kế SQL. Quyền truy cập và xử lý đồng thời vẫn tuân theo FR/NFR đã chốt. Ví dụ trả hàng: số dư 10, hoàn 50, thu hồi 19 thì còn 41 điểm. Hóa đơn thực trả 0 vẫn ghi nhận bán hàng, giảm tồn và trừ điểm đã dùng.
