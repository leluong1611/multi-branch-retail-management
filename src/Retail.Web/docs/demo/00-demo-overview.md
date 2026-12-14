# Retail Core · Bản trình diễn DT02

[Mở demo](http://127.0.0.1:5116) · [Số liệu](01-demo-data-inventory.md) · [Vận hành](02-demo-setup.md) · [Kiểm tra](03-demo-validation.md) · [Kịch bản](04-demo-scenarios.md) · [Phục hồi](05-demo-backup-restore.md) · [Nghiệm thu](06-demo-final-audit.md)

Dữ liệu giả lập từ 14/06 đến 14/12/2026, gồm 6.699 hóa đơn tại 5 chi nhánh. Bản demo chạy trên project Docker retailcore-demo, SQL Server 2022, database RetailCore_WebSmoke_DemoDT02. Tiền tố WebSmoke do RuntimeDatabase.cs yêu cầu khi dùng catalog riêng. Cổng 5114 thuộc bản nghiệm thu và dùng volume khác. Không triển khai thêm Use Case.

Tài khoản và khóa tra trong tệp cục bộ .retail-local/demo/accounts.env, không đưa tệp này vào báo cáo. Mật khẩu riêng cho demo. Không dùng mật khẩu nghiệm thu.

| Vai trò | Tên đăng nhập | Hậu tố sau RETAIL_ACCEPTANCE_ |
|---|---|---|
| Quản trị | admin | VT01 |
| Quản lý chuỗi | quanlychuoi | VT02 |
| Quản lý CN01 | nv003 | VT03 |
| Kho CN01 | nv008 | VT04 |
| Bán hàng CN01 | nv018 | VT05 |
| Quản lý CN02 | nv004 | VT03_CN02 |
| Kho CN02 | nv010 | VT04_CN02 |
| Bán hàng CN02 | nv019 | VT05_CN02 |

22 nhân viên còn lại dùng thông tin riêng tại .retail-local/demo/staff.env. Các tệp tài khoản, kết nối và thư viện cục bộ đều được Git bỏ qua.
