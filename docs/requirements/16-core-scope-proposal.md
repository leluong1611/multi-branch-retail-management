# Phạm vi tinh gọn — đề xuất chuyển đổi

Trạng thái: đề xuất trên nhánh simplify/core-system; chưa thay thế SRS v1.0. Không dùng làm bằng chứng triển khai hay kiểm thử.

## Phạm vi mục tiêu
Giữ 5 tác nhân hiện tại. Quản lý chuỗi bán lẻ tập trung, mỗi chi nhánh một kho. Stack mục tiêu C# ASP.NET Core MVC, EF Core, Microsoft SQL Server. Giữ giá chung toàn chuỗi, lịch sử giá bằng temporal table, tồn không âm, chuyển kho có giao dịch, tích điểm tự động, audit và phân quyền.

## Ánh xạ 30 UC cũ sang 18 UC mục tiêu
Mã CORE tạm thời để tránh nhầm với mã SRS cũ.

| Mã | Nghiệp vụ | UC nguồn |
|---|---|---|
| CORE-01 | Đăng nhập | UC-01 |
| CORE-02 | Đăng xuất | UC-02 |
| CORE-03 | Quản lý tài khoản và gán vai trò | UC-03, UC-04 |
| CORE-04 | Quản lý chi nhánh | UC-07 |
| CORE-05 | Quản lý danh mục | UC-08 |
| CORE-06 | Quản lý hàng hóa, cập nhật và tra lịch sử giá | UC-09, UC-10 |
| CORE-07 | Quản lý nhà cung cấp | UC-11 |
| CORE-08 | Tra cứu tồn và lịch sử nhập xuất | UC-12, UC-17 |
| CORE-09 | Nhập kho | UC-15 |
| CORE-10 | Xuất kho | UC-16 |
| CORE-11 | Lập phiếu chuyển | UC-18 |
| CORE-12 | Xác nhận xuất chuyển | UC-19 |
| CORE-13 | Xác nhận nhận hàng, kiểm tra số lượng | UC-20, UC-21 (rút gọn) |
| CORE-14 | Lập và thanh toán hóa đơn | UC-22, UC-23 |
| CORE-15 | Tra cứu hóa đơn | UC-24 |
| CORE-16 | Quản lý khách hàng và tra điểm | UC-26, UC-28 |
| CORE-17 | Báo cáo bán hàng | UC-29 |
| CORE-18 | Báo cáo kho | UC-30 |

UC-05, UC-06 chuyển sang yêu cầu kỹ thuật (audit, backup/restore), không cần màn hình riêng. Đề xuất bỏ UC-13, UC-14, UC-25, UC-27. Không xóa tích điểm tự động. Đề xuất bỏ quản lý lô, hạn sử dụng, FEFO/FIFO; phải kiểm tra yêu cầu riêng trước khi chốt. Thanh toán ghi nhận tiền mặt/chuyển khoản giả lập, không tích hợp ngân hàng. Không mô phỏng thu tiền thật ngoài giao dịch rồi bỏ cơ chế xử lý lỗi. Chuyển kho phải có quy trình xử lý sai lệch an toàn; chưa chốt cách xử lý, không được tự cộng tồn sai.

## Điều kiện bắt buộc trước khi thay thế SRS
- Slide K75: >=3 actor, >=15 UC, >=10 BR, >=10 thực thể, >=12 bảng; 1-1, 1-n, n-n, thực thể yếu hoặc phân cấp; 3NF và chứng minh phụ thuộc hàm >=3 bảng.
- >=20 truy vấn, >=3 view (1 phân quyền), >=3 procedure, >=2 function, >=2 trigger (nghiệp vụ và audit), >=5 index; dữ liệu giao dịch >=10.000 và bảng đo hiệu năng >=100.000 dòng; đo trước/sau >=3 truy vấn.
- DT02: T-SQL, giao dịch chuyển kho, temporal table; demo hai giao dịch tranh mặt hàng cuối không âm tồn và truy giá lịch sử.
- Không giảm tiêu chí bảo mật, backup/restore, ORM, kiểm thử, triển khai và báo cáo. Đối chiếu thêm tài liệu Yêu cầu và hướng dẫn thực hiện mục 5 (chưa kiểm tra).
- Sinh viên tự thiết kế ERD và chuẩn hóa; AI hỗ trợ rà soát. Không chốt số bảng bằng cách xóa cơ học.

## Trình tự
1. Đối chiếu FR/BR/DR/DEC, ma trận quyền và truy vết; chốt thay đổi phạm vi.
2. Đồng bộ đặc tả và báo cáo, giữ ánh xạ mã cũ/mới.
3. Sinh viên thiết kế ERD và chuẩn hóa, rà soát phụ thuộc, sau đó triển khai migration SQL Server riêng.
4. Kiểm thử thực tế rồi mới đề nghị merge. Không force push, không xóa bản đầy đủ, không sửa main.
