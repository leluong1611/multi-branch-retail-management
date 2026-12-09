# 5. XÁC ĐỊNH TÁC NHÂN

Trạng thái: Đã chốt (DEC-19).

## 5.1. Danh sách tác nhân

| Mã | Tác nhân | Công việc chính |
|---|---|---|
| ACT-01 | Quản trị viên | Quản lý tài khoản, vai trò, quyền hạn, nhật ký hệ thống, sao lưu và phục hồi dữ liệu. |
| ACT-02 | Quản lý toàn chuỗi | Quản lý chi nhánh, danh mục hàng hóa, giá bán, nhà cung cấp; theo dõi tồn kho và báo cáo toàn chuỗi. |
| ACT-03 | Quản lý chi nhánh | Theo dõi hoạt động chi nhánh, quản lý nhà cung cấp, kiểm tra nhập xuất chuyển kho, xử lý sai lệch và yêu cầu trả hàng ngoại lệ, xem báo cáo chi nhánh. |
| ACT-04 | Nhân viên kho | Lập phiếu nhập, xuất, chuyển và nhận hàng; kiểm tra tồn kho, hạn sử dụng và tra cứu nhà cung cấp. |
| ACT-05 | Nhân viên bán hàng | Lập hóa đơn, ghi nhận thanh toán, đăng ký khách hàng thân thiết, tra cứu và sử dụng điểm, tiếp nhận trả hàng, tra cứu hàng hóa. |

## 5.2. Phạm vi hoạt động

Quản trị viên thực hiện công việc quản trị hệ thống. Quản lý toàn chuỗi theo dõi dữ liệu của tất cả chi nhánh. Quản lý chi nhánh và nhân viên làm việc trong phạm vi chi nhánh được giao, theo quyền được cấp.

Khách hàng và nhà cung cấp không trực tiếp sử dụng phần mềm nên không phải Actor trong đồ án. Trigger và CSDL là thành phần bên trong hệ thống. Ngân hàng không phải Actor vì không có tích hợp thanh toán thực tế.

## 5.3. Trách nhiệm dự kiến

| Nghiệp vụ | Actor chính |
|---|---|
| Quản lý tài khoản | ACT-01 |
| Quản lý chi nhánh, hàng hóa, giá bán | ACT-02 |
| Quản lý nhà cung cấp | ACT-02, ACT-03 |
| Nhập, xuất, chuyển và nhận hàng | ACT-04 |
| Xử lý sai lệch kho | ACT-03 |
| Bán hàng, đăng ký khách, sử dụng điểm, tiếp nhận trả hàng | ACT-05 |
| Xử lý trả hàng ngoại lệ | ACT-03 |
| Báo cáo chi nhánh | ACT-02, ACT-03 |
| Báo cáo toàn chuỗi | ACT-02 |
| Sao lưu, phục hồi | ACT-01 |

Bảng trên mô tả trách nhiệm chính, không phải danh sách quyền truy cập đầy đủ. Quyền cụ thể xem 12-permission-matrix.md.


Quyền thao tác và quyền chỉ xem áp dụng theo 12-permission-matrix.md (DEC-45). Danh sách Actor chính không bao gồm mọi quyền chỉ xem bổ sung. Quản lý chi nhánh nhận xác nhận hao hụt sau đối chiếu; nhân viên kho chỉ ghi sai lệch. Quản trị viên tạo tài khoản.
