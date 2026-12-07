# 11. YÊU CẦU DỮ LIỆU

Trạng thái: Đã chốt (DEC-37 đến DEC-44).

| Mã | Nhóm dữ liệu | Thông tin cần quản lý |
|---|---|---|
| DR-01 | Chi nhánh | Mã, tên, địa chỉ, số điện thoại, trạng thái. |
| DR-02 | Kho hàng | Mã, tên, chi nhánh quản lý, trạng thái. |
| DR-03 | Danh mục hàng hóa | Mã, tên, mô tả, danh mục cha nếu có. |
| DR-04 | Hàng hóa | Mã, tên, danh mục, đơn vị tính cố định, giá bán, loại quản lý hạn, trạng thái. Không bắt buộc mã vạch. |
| DR-05 | Nhà cung cấp | Mã, tên, địa chỉ, số điện thoại, thông tin liên hệ. |
| DR-06 | Lô hàng | Mã lô duy nhất trong phạm vi từng hàng hóa, hàng hóa và hạn sử dụng nếu có. |
| DR-07 | Tồn kho | Kho, hàng hóa, lô, tồn thực tế và tồn có thể bán. Phân biệt từng lần nhập cùng lô, thời điểm xác nhận nhập tại kho hiện tại, số lượng nhập, xuất và còn lại theo lần nhập (DEC-49, DEC-53). |
| DR-08 | Mức tồn tối thiểu | Chi nhánh, hàng hóa và ngưỡng để so sánh với số lượng đủ điều kiện bán. Loại trừ hàng hết hạn và hàng đang vận chuyển khi tính số lượng so sánh (DEC-53). |
| DR-09 | Biến động tồn kho | Kho, hàng hóa, lô, loại giao dịch, số lượng thay đổi, thời gian và chứng từ liên quan. Truy vết biến động đến lần nhập tại kho để đối chiếu số nhập, xuất và còn lại (DEC-49). |
| DR-10 | Phiếu nhập kho | Mã phiếu, kho nhập, nhà cung cấp, nhân viên lập, thời điểm lập, thời điểm xác nhận nhập và trạng thái. |
| DR-11 | Chi tiết phiếu nhập | Phiếu, hàng hóa, lô, số lượng, giá nhập và thông tin nhận diện lần nhập tại kho. |
| DR-12 | Phiếu xuất kho | Mã phiếu, kho xuất, nhân viên lập, thời gian, lý do, trạng thái. |
| DR-13 | Chi tiết phiếu xuất | Phiếu, hàng hóa, lô, số lượng xuất và thông tin truy đến lần nhập liên quan (DEC-49). |
| DR-14 | Phiếu chuyển kho | Mã phiếu, kho gửi, kho nhận, người lập, người xuất, người nhận, thời gian từng bước, trạng thái. |
| DR-15 | Chi tiết chuyển kho | Phiếu, dòng hàng, hàng hóa, lô và số lượng yêu cầu, thực gửi, thực nhận. Ghi nhận điều chỉnh lô trước khi xác nhận xuất, giữ nguyên thông tin thực gửi sau xác nhận (DEC-50). |
| DR-16 | Sai lệch chuyển kho | Phiếu, dòng hàng và lô liên quan, số lượng chênh lệch, hao hụt xác nhận, lý do, người và thời gian xử lý (DEC-50). |
| DR-17 | Hóa đơn bán hàng | Mã, chi nhánh, nhân viên, khách hàng nếu có, thời gian, tổng tiền, tiền giảm bằng điểm, thực trả, trạng thái. |
| DR-18 | Chi tiết hóa đơn | Hóa đơn, hàng hóa, số lượng, giá lúc mua, thông tin lô và số lượng xuất theo lô, truy được đến các lần nhập liên quan (DEC-49). |
| DR-19 | Thanh toán và đối chiếu | Hóa đơn, tiền thực trả, thời gian xác nhận và kết quả. Nếu thực trả lớn hơn 0, ghi tiền mặt hoặc chuyển khoản. Nếu bằng 0, ghi số tiền 0 và không yêu cầu phương thức. Dữ liệu đối chiếu nhận tiền và hoàn tiền gồm mã giao dịch, số tiền, thời gian, nhân viên, phương thức, trạng thái và nội dung xử lý. Dữ liệu này cần tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Khi CSDL mất kết nối hoàn toàn, cần bằng chứng đối chiếu bên ngoài trước khi xử lý lại (DEC-52). |
| DR-20 | Khách hàng thân thiết | Mã, họ tên, số điện thoại, ngày đăng ký, số dư điểm. |
| DR-21 | Lịch sử điểm thưởng | Khách hàng, hóa đơn hoặc chứng từ, loại giao dịch, số điểm thay đổi, thời gian. |
| DR-22 | Trả hàng và hoàn tiền | Mã chứng từ, hóa đơn gốc, nhân viên, thời điểm tiếp nhận yêu cầu hợp lệ, lý do, tình trạng từng hàng trả, số lượng nhập lại theo lô, tiền hoàn, điểm hoàn và thu hồi, trạng thái và thời điểm hoàn tất. Ghi được thời điểm xác nhận nhập lại tại kho và đối chiếu hoàn tiền theo DR-19 (DEC-49, DEC-51, DEC-52). |
| DR-23 | Tài khoản và phân quyền | Mã tài khoản, họ tên nhân viên, tên đăng nhập, mật khẩu đã băm, vai trò, phạm vi chi nhánh, trạng thái. Không tách hồ sơ nhân sự. |
| DR-24 | Nhật ký hệ thống | Người thực hiện, thời gian, hành động, đối tượng và thông tin thay đổi cần thiết. |

## Quy định chung

- Số lượng giao dịch là số nguyên dương; tồn kho, thực nhận khi hao hụt và số lượng nhập lại khi trả hàng có thể bằng 0. Biến động tồn có thể mang dấu âm hoặc dương.
- Mỗi mặt hàng có một đơn vị tính cố định, không quy đổi đơn vị. Danh mục hỗ trợ cha – con, không tạo vòng lặp.
- Không lưu thêm email, địa chỉ hay ngày sinh khách hàng. Dữ liệu mẫu là giả lập.
- Hóa đơn thực trả 0 vẫn ghi nhận thời điểm hoàn tất, giảm tồn và trừ điểm, không thu tiền hoặc tích thêm điểm.
- Tổng tồn toàn chuỗi, doanh thu, hàng bán chạy và cảnh báo được tính từ dữ liệu nghiệp vụ. Nếu lưu số dư điểm, tổng tiền hoặc tồn thì phải đảm bảo nhất quán và giải thích khi thiết kế.
- 24 nhóm dữ liệu không phải 24 bảng bắt buộc. Cấu trúc lưu lần nhập theo DEC-49, cách lưu bằng chứng đối chiếu theo DEC-52, khóa, kiểu dữ liệu và chuẩn hóa được xác định ở giai đoạn thiết kế.

## Liên kết sơ bộ với Use Case

| UC | DR |
|---|---|
| 01–06 | 23, 24 và dữ liệu cần sao lưu |
| 07 | 01, 02 |
| 08–10 | 03, 04 |
| 11 | 05 |
| 12–14 | 06–09 |
| 15 | 05–07, 09–11 |
| 16 | 06, 07, 09, 12, 13 |
| 17 | 10–13 |
| 18–21 | 06, 07, 09, 14–16 |
| 22–24 | 04, 06, 07, 09, 17–21, 23 |
| 25 | 06, 07, 09, 17–23 |
| 26–28 | 17, 20, 21 |
| 29–30 | Dữ liệu bán hàng, kho và khách hàng |
