# Retail Core

[Hướng dẫn đầy đủ từ gốc repository](../../README.md) · [Kiểm tra phát hành](../../docs/release-readiness/00-release-summary.md)

## Chạy độc lập với Docker Compose

Từ thư mục `src/Retail.Web` trên Windows, mở Docker Desktop ở chế độ Linux containers rồi chạy một lệnh.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Start-RetailCore.ps1
```

Mở [website](http://127.0.0.1:5114), [Swagger](http://127.0.0.1:5114/swagger) hoặc [health check](http://127.0.0.1:5114/health/ready). Có thể truyền `-Port` khi cổng mặc định đang bận.

Stack dùng SQL Server Developer trong mạng Docker nội bộ, một volume riêng và service provision chạy migration và seed trước khi mở web. SQL Server không publish cổng ra máy chủ. Service web dùng `retail_app` với quyền `db_app`. Service provision dùng tài khoản cài đặt riêng, ghi lại các migration đã áp dụng trong `dbo.WebComposeMigration` và giữ tài khoản cùng dữ liệu qua các lần khởi động lại. Chỉ cổng web được bind vào loopback. Stack này phục vụ phát triển và nghiệm thu bằng dữ liệu giả lập.

Compose lưu khóa phiên trong volume riêng `browser-keys` và đặt tên cookie theo project. Lần chuyển sang cấu hình này cần đăng nhập lại một lần. Các lần khởi động lại web sau đó giữ khóa để xác thực cookie và biểu mẫu hiện có.

## Tài khoản nghiệm thu

Mở tệp cục bộ [accounts.env](.retail-local/accounts.env) và lấy giá trị theo khóa của tài khoản muốn thử. Thư mục `.retail-local` được giới hạn quyền trên Windows và nằm ngoài Git và Docker build context.

| Tên đăng nhập | Vai trò | Khóa trong accounts.env |
|---|---|---|
| `admin` | Quản trị viên | `RETAIL_ACCEPTANCE_VT01` |
| `quanlychuoi` | Quản lý toàn chuỗi | `RETAIL_ACCEPTANCE_VT02` |
| `nv003` | Quản lý CN01 | `RETAIL_ACCEPTANCE_VT03` |
| `nv008` | Nhân viên kho CN01 | `RETAIL_ACCEPTANCE_VT04` |
| `nv018` | Nhân viên bán hàng CN01 | `RETAIL_ACCEPTANCE_VT05` |
| `nv004` | Quản lý CN02 | `RETAIL_ACCEPTANCE_VT03_CN02` |
| `nv010` | Nhân viên kho CN02 | `RETAIL_ACCEPTANCE_VT04_CN02` |
| `nv019` | Nhân viên bán hàng CN02 | `RETAIL_ACCEPTANCE_VT05_CN02` |

Để thử chuyển kho và thanh toán, dùng NV kho nhập hàng trước, sau đó lập phiếu chuyển từ CN01 sang CN02. Nhân viên nhận kiểm đếm, quản lý CN02 xử lý chênh lệch nếu có, rồi nhân viên kho xác nhận nhận hàng. Nhân viên bán hàng tại chi nhánh có tồn chọn mặt hàng và thanh toán giả lập. Các tài khoản hỗ trợ CN02 dùng cho ca liên chi nhánh.

Mật khẩu SQL ở `.retail-local/sql.env`. Website dùng thông tin đó qua cấu hình của Compose. Tệp được giữ cùng volume để lần khởi động lại tiếp tục dùng SQL hiện có.

### Thiết lập tài khoản quản trị của bạn

1. Đăng nhập tại [cổng 5114](http://127.0.0.1:5114/Account/Login) bằng `admin` và mật khẩu khởi tạo ở khóa `RETAIL_ACCEPTANCE_VT01`.
2. Mở **Hồ sơ → Đổi tên đăng nhập quản trị**. Nhập tên đăng nhập và mật khẩu mới do bạn chọn. Giữ vai trò **Quản trị viên**, để trống chi nhánh và giữ tài khoản mở khóa.
3. Bấm **Lưu** rồi đăng nhập lại bằng thông tin mới. Tài khoản khởi tạo vẫn là cùng một tài khoản nhân viên. Tệp mật khẩu khởi tạo chỉ phục vụ lần đăng nhập đầu và giá trị đã thay sẽ hết hiệu lực.

Để cấp tài khoản nhân viên, mở **Tài khoản → Thêm bản ghi**. Quản trị viên đặt lại mật khẩu hoặc khóa/mở khóa qua **Tài khoản → Sửa**. Người dùng tự đổi mật khẩu trong **Hồ sơ → Đổi mật khẩu** sau khi xác minh mật khẩu hiện tại. Website lưu BCrypt hash. Không có trang tự đăng ký.

## Chạy phát triển với SQL Server có sẵn

```powershell
dotnet run --launch-profile http
```

Profile này dành cho cấu hình phát triển đã có User Secrets cho `retail_app` và `MultiBranchRetailCore_Test`. Bản mã mới yêu cầu migration đến `020`. Dùng tài khoản triển khai để áp dụng migration còn thiếu. Bản seed SQL dùng giá trị đánh dấu cần thiết lập thông tin đăng nhập. Compose tự tạo BCrypt hash cho tài khoản nghiệm thu.

Với database mới, thứ tự Core gồm `001_foundation`, `002_seed_master_data`, `003_inbound`, `004_outbound`, `005_transfer`, `006_sales`, `007_triggers`, `008_views_functions`, `009_indexes`, `010_security`, `013_web_authentication`, rồi `014`–`020` trong [Data/Sql](Data/Sql). Khi chạy SQL bằng `sqlcmd`, dùng `-b -I -f 65001` để báo lỗi, bật `QUOTED_IDENTIFIER` và đọc UTF-8.

## Giao diện vận hành

Sidebar hiển thị chức năng theo vai trò. Dùng nút menu để mở điều hướng trên điện thoại hoặc thu gọn trên máy tính. Dashboard lấy số liệu thật theo phạm vi người dùng.

- **Kho vận**. Tìm kho, nhà cung cấp hoặc hàng theo tên và chọn mã trong danh sách. Với phiếu nhập, giá trị dòng và tổng phiếu cập nhật khi thay đổi số lượng hoặc đơn giá. Phiếu chuyển có tiến trình từ bản nháp đến hoàn tất.
- **Quầy bán hàng**. Tìm theo mã, tên hoặc mã vạch, chọn hàng từ danh sách, sửa số lượng và chọn thành viên nếu có. Giỏ tự gửi yêu cầu tính giá đến máy chủ. Hóa đơn chỉ hoàn tất khi stored procedure xác minh thanh toán và tồn kho.
- **Báo cáo**. Dùng bộ lọc thời gian và mã chi nhánh hoặc mã hàng theo từng trang. Biểu đồ báo cáo chung hiển thị tối đa tám dòng đầu của trang hiện tại. Dashboard dùng số liệu thực tế ở phạm vi và kỳ ghi trên từng chỉ số.

## Kiểm thử

Dùng project riêng để smoke test có thao tác ghi. Trong thư mục này, các lệnh sau dựng môi trường 5120, chạy kiểm tra HTTP và chạy Testcontainers. Không truyền RETAIL_TEST_SQL nếu muốn Testcontainers tự cô lập.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Start-RetailCore.ps1 -ReleaseCheck
powershell -NoProfile -ExecutionPolicy Bypass -File tests/http-smoke.ps1 -Compose -ComposeProject retailcore-release-check -Port 5120
dotnet test tests/Retail.SqlTests/Retail.SqlTests.csproj -c Release
```

tests/browser-layout.mjs và tests/ux-readonly.ps1 dùng các giả định của fixture lịch sử. Không dùng số liệu này để đánh giá database mới nạp 002. [Hồ sơ demo](docs/demo/00-demo-overview.md) mô tả bộ 5116. Xem [README gốc](../../README.md) để chuẩn bị image, seed, backup và phục hồi. [Nhật ký tiến độ](docs/implementation-progress.md) phản ánh các đợt trước. Ảnh và log được giữ trong gói nghiệm thu cục bộ.
