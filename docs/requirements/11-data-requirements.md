# 11. YÊU CẦU DỮ LIỆU

Trạng thái: Đã chốt (DEC-37 đến DEC-44).

| Mã | Nhóm dữ liệu | Thông tin cần quản lý |
|---|---|---|
| DR-01 | Chi nhánh | Mã, tên, địa chỉ, số điện thoại, trạng thái. |
| DR-02 | Kho hàng | Mã, tên, chi nhánh quản lý, trạng thái. |
| DR-03 | Danh mục hàng hóa | Mã, tên, mô tả, danh mục cha nếu có. |
| DR-04 | Hàng hóa | Mã, tên, danh mục, đơn vị tính cố định, giá bán, loại quản lý hạn, trạng thái. Không bắt buộc mã vạch. |
| DR-05 | Nhà cung cấp | Mã, tên, địa chỉ, số điện thoại, thông tin liên hệ. |
| DR-06 | Lô hàng | Mã lô, hàng hóa, hạn sử dụng nếu có. |
| DR-07 | Tồn kho | Kho, hàng hóa, lô, số lượng tồn, thông tin thời điểm nhập để áp dụng FIFO. |
| DR-08 | Mức tồn tối thiểu | Chi nhánh, hàng hóa, mức tồn tối thiểu. |
| DR-09 | Biến động tồn kho | Kho, hàng hóa, lô, loại giao dịch, số lượng thay đổi, thời gian, chứng từ liên quan. |
| DR-10 | Phiếu nhập kho | Mã phiếu, kho nhập, nhà cung cấp, nhân viên lập, thời gian, trạng thái. |
| DR-11 | Chi tiết phiếu nhập | Phiếu, hàng hóa, lô, số lượng, giá nhập. |
| DR-12 | Phiếu xuất kho | Mã phiếu, kho xuất, nhân viên lập, thời gian, lý do, trạng thái. |
| DR-13 | Chi tiết phiếu xuất | Phiếu, hàng hóa, lô, số lượng. |
| DR-14 | Phiếu chuyển kho | Mã phiếu, kho gửi, kho nhận, người lập, người xuất, người nhận, thời gian từng bước, trạng thái. |
| DR-15 | Chi tiết chuyển kho | Phiếu, hàng hóa, lô, số lượng yêu cầu, gửi, thực nhận. |
| DR-16 | Sai lệch chuyển kho | Phiếu và hàng liên quan, số lượng chênh lệch, hao hụt xác nhận, lý do, người và thời gian xử lý. |
| DR-17 | Hóa đơn bán hàng | Mã, chi nhánh, nhân viên, khách hàng nếu có, thời gian, tổng tiền, tiền giảm bằng điểm, thực trả, trạng thái. |
| DR-18 | Chi tiết hóa đơn | Hóa đơn, hàng hóa, số lượng, giá lúc mua, thông tin lô và số lượng xuất theo lô. |
| DR-19 | Thanh toán | Hóa đơn, số tiền thực trả, thời gian xác nhận và kết quả. Khi thực trả lớn hơn 0, ghi một phương thức là tiền mặt hoặc chuyển khoản. Khi thực trả bằng 0, ghi số tiền bằng 0 và không yêu cầu phương thức (DEC-41, BR-26). |
| DR-20 | Khách hàng thân thiết | Mã, họ tên, số điện thoại, ngày đăng ký, số dư điểm. |
| DR-21 | Lịch sử điểm thưởng | Khách hàng, hóa đơn hoặc chứng từ, loại giao dịch, số điểm thay đổi, thời gian. |
| DR-22 | Trả hàng và hoàn tiền | Mã chứng từ, hóa đơn gốc, nhân viên, thời gian, lý do, tình trạng từng hàng trả, số lượng nhập lại theo lô, tiền hoàn, điểm hoàn và thu hồi, trạng thái. |
| DR-23 | Tài khoản và phân quyền | Mã tài khoản, họ tên nhân viên, tên đăng nhập, mật khẩu đã băm, vai trò, phạm vi chi nhánh, trạng thái. Không tách hồ sơ nhân sự. |
| DR-24 | Nhật ký hệ thống | Người thực hiện, thời gian, hành động, đối tượng và thông tin thay đổi cần thiết. |

## Quy định chung

- Số lượng giao dịch là số nguyên dương; tồn kho, thực nhận khi hao hụt và số lượng nhập lại khi trả hàng có thể bằng 0. Biến động tồn có thể mang dấu âm hoặc dương.
- Mỗi mặt hàng có một đơn vị tính cố định, không quy đổi đơn vị. Danh mục hỗ trợ cha – con, không tạo vòng lặp.
- Không lưu thêm email, địa chỉ hay ngày sinh khách hàng. Dữ liệu mẫu là giả lập.
- Hóa đơn thực trả 0 vẫn ghi nhận thời điểm hoàn tất, giảm tồn và trừ điểm, không thu tiền hoặc tích thêm điểm.
- Tổng tồn toàn chuỗi, doanh thu, hàng bán chạy và cảnh báo được tính từ dữ liệu nghiệp vụ. Nếu lưu số dư điểm, tổng tiền hoặc tồn thì phải đảm bảo nhất quán và giải thích khi thiết kế.
- 24 nhóm dữ liệu không phải 24 bảng bắt buộc. Cách lưu nhiều lần nhập cùng lô, khóa, kiểu dữ liệu và chuẩn hóa do nhóm xác định ở giai đoạn thiết kế.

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
| 22–24 | 04, 06, 07, 09, 17–21 |
| 25 | 06, 07, 09, 17–22 |
| 26–28 | 17, 20, 21 |
| 29–30 | Dữ liệu bán hàng, kho và khách hàng |
