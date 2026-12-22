# DT02 · Retail Core — Quản lý bán hàng và kho đa chi nhánh

## Báo cáo độc lập 021

[PDF](docs/report/k75/Retail-Core-DT02.pdf) · [Word](docs/report/k75/Retail-Core-DT02.docx) · [Đối chiếu K75](docs/report/k75/K75-8-chuong.md)

Báo cáo độc lập 021 gồm 50 trang. Hai trang đầu dành cho bìa và mục lục, tám chương ở trang 3–39, từ điển và phân công ở trang 40–50. Đặc tả 18 CORE nằm ngay trong báo cáo. Phóng trang 18 lên 400% để đọc khóa và kiểu dữ liệu trên ERD. ERD tự thiết kế, chứng minh 3NF cá nhân và phê duyệt giảng viên vẫn là PARTIAL.

## Sơ đồ và Use Case

[Nghiệm thu Docker 021 và hồ sơ K75](docs/report/k75/README.md) · 19 bước, 24 bảng, 146 cột, 23 PK, 39 FK. HTTP 20/20 và Testcontainers 28/28 trên môi trường riêng. ERD gốc, chứng minh 3NF cá nhân và xác nhận giảng viên còn mở.

**Bản làm việc 021** · [Sơ đồ kỹ thuật](docs/report/k75/ERD-021.md) · [Lưu ý nâng cấp sổ điểm](docs/report/k75/Migration-021.md). Compose có thể tự nâng cấp khi khởi động. Chỉ dùng môi trường riêng đã được duyệt. Ảnh DBeaver bên dưới lưu thiết kế 020.

[Báo cáo K75, minh chứng DT02 và các mục sinh viên tự hoàn thiện](docs/report/k75/README.md)

[ERD Retail Core](docs/design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](docs/design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf)

Ảnh WebP thể hiện các bảng và quan hệ trong DBeaver. Tệp PDF tập hợp các ca sử dụng.

Đồ án cơ sở dữ liệu cho chuỗi cửa hàng tiện lợi. Mục tiêu là theo dõi chứng từ, tồn kho, doanh thu và điểm thành viên trên một cơ sở dữ liệu tập trung, có phân quyền theo vai trò và chi nhánh.

## Phạm vi và kiến trúc

18 Use Case Core bao gồm đăng nhập, đăng xuất, quản trị tài khoản, chi nhánh, danh mục, hàng hóa và giá, nhà cung cấp, tồn và lịch sử, nhập, xuất, lập phiếu chuyển, xuất chuyển, nhận và xử lý sai lệch, bán và thanh toán giả lập, tra hóa đơn, thành viên và tích điểm, báo cáo bán hàng và báo cáo kho. Năm vai trò gồm quản trị, quản lý chuỗi, quản lý chi nhánh, nhân viên kho và bán hàng.

Trình duyệt → ASP.NET Core MVC trên .NET 10 (Razor, Bootstrap, JavaScript) → EF Core 10 và Microsoft.Data.SqlClient → SQL Server 2022 Developer. Service SQL nằm trong mạng Docker nội bộ. Sau khi SQL sẵn sàng, provision chạy migration, tạo tài khoản và quyền. Web kết nối bằng retail_app thuộc db_app. Các thủ tục thực hiện nghiệp vụ ghi, trigger ghi nhật ký và tích điểm, view và hàm hỗ trợ truy vấn. HANG_HOA lưu lịch sử giá theo temporal table. Ngày nghiệp vụ dùng UTC+7, AS OF nhận UTC.

| Thư mục | Nội dung |
|---|---|
| [database/sqlserver](database/sqlserver/) | Migration nền, bảo mật, truy vấn, chỉ mục, dữ liệu hiệu năng và kịch bản đồng thời hai phiên |
| [src/Retail.Web](src/Retail.Web/) | Ứng dụng, Dockerfile, Compose và script khởi động |
| [Data/Sql](src/Retail.Web/Data/Sql/) | Migration ứng dụng 014–021 |
| [tests](src/Retail.Web/tests/) | Testcontainers, HTTP, trình duyệt, phục hồi và benchmark |
| [scripts/demo](src/Retail.Web/scripts/demo/) | Quản lý bộ dữ liệu trình diễn riêng |
| [docs/requirements](docs/requirements/) và [docs/design](docs/design/) | [SRS v1.0](docs/requirements/SRS-v1.0.md), đề xuất Core 16–20 và thiết kế các giai đoạn |
| [docs/release-readiness](docs/release-readiness/) | Bằng chứng kiểm tra bản sao sạch và kế hoạch bàn giao |

Các thư mục database ngoài sqlserver lưu triển khai PostgreSQL cũ. Không chạy migrate.psql hay lấy số bảng từ ERD cũ để mô tả bản này. [AGENTS.md](AGENTS.md) ghi rõ chênh lệch giữa các mã UC và phạm vi Core. SRS và đề xuất tinh gọn còn những khác biệt cần giảng viên xác nhận. Bản đang bàn giao không xử lý thanh toán thật, trả hàng, đổi điểm, phân bổ theo lô, FEFO/FIFO hoặc cảnh báo hạn dùng.

## Cài mới trên Windows

Cần Git, PowerShell, Docker Desktop với Linux containers x64 và Compose v2 hỗ trợ --wait. Cần khả năng tải image Microsoft và gói NuGet nếu máy chưa có cache. Chạy từng môi trường khi RAM hạn chế. .NET SDK 10 chỉ cần cho build/test trực tiếp trên máy. Demo bổ sung Python 3.12 và bcrypt.

Lấy **toàn bộ** repository của phiên bản được duyệt. Không sao chép riêng thư mục web vì Compose gắn cả database/sqlserver/migrations. Từ gốc dự án chạy hai lệnh sau để vào thư mục ứng dụng và tạo stack cơ sở.

```powershell
Set-Location src/Retail.Web
powershell -NoProfile -ExecutionPolicy Bypass -File Start-RetailCore.ps1
```

Kiểm tra [ready](http://127.0.0.1:5114/health/ready) trả Healthy rồi mở [đăng nhập](http://127.0.0.1:5114). Lệnh trên dùng project retailcore-final, tạo volume riêng trên máy mới và mở cổng loopback. Lần đầu chỉ có dữ liệu nền và tồn 0. Chạy lại dùng lịch sử WebComposeMigration để bỏ qua migration đã áp dụng. Không chạy lệnh này để dựng bản thử thứ hai trên máy đã có 5114. Chỉ đổi -Port không tách volume.

### Tài khoản và cấu hình

Script tự tạo hai tệp riêng trong .retail-local. sql.env giữ RETAIL_SQL_ADMIN_PASSWORD cho cài đặt và RETAIL_SQL_RUNTIME_PASSWORD cho ứng dụng. accounts.env giữ các khóa RETAIL_ACCEPTANCE_ theo vai trò. Đăng nhập quản lý chuỗi bằng quanlychuoi và giá trị VT02, quản trị bằng admin và VT01. Xem [bảng tài khoản và cách đổi mật khẩu](src/Retail.Web/README.md) và [tệp mẫu không có bí mật](src/Retail.Web/.env.example). RETAIL_WEB_PORT chọn cổng, RETAIL_ACCOUNTS_FILE trỏ đến tệp tài khoản của đúng project. Không cần cấu hình user secrets để chạy Compose. Giữ các tệp này cùng bản sao lưu riêng tư. Không gửi chúng lên Git hoặc chia sẻ đầu ra docker inspect hay docker compose config đầy đủ.

## Bản trình diễn 5116

Trên máy mới, sau khi build bản cơ sở để có image provision retailcore-final-web:local, ở src/Retail.Web chạy tuần tự các lệnh sau. Lệnh tag đặt tên thứ hai cho đúng image web mới build. Bỏ qua init và seed nếu đã có demo. Không áp dụng chuỗi cài mới cho demo đang chạy.

```powershell
docker image tag retailcore-final-web:local retailcore-demo-web:review
python -m pip install --target .retail-local/demo/deps bcrypt
python -X utf8 scripts/demo/manage.py init
python -X utf8 scripts/demo/manage.py seed
python -X utf8 scripts/demo/manage.py validate
python -X utf8 scripts/demo/manage.py inventory
python -X utf8 scripts/demo/manage.py backup
python -X utf8 scripts/demo/manage.py start
```

init tạo project retailcore-demo, nền 021 trên bản cài mới và database RetailCore_WebSmoke_DemoDT02. seed ghi giao dịch giả lập sáu tháng theo ngày chạy, validate kiểm tra toàn vẹn, inventory ghi thống kê, backup lưu trạng thái chuẩn, start mở [demo](http://127.0.0.1:5116). Dùng .retail-local/demo/accounts.env. Dữ liệu, mốc thời gian và mã phát sinh trên máy mới có thể khác [bản mẫu ngày 14/12/2026](src/Retail.Web/docs/demo/01-demo-data-inventory.md). Có thể dừng riêng web và SQL bản cơ sở khi không sử dụng trên máy mới. Không xóa volume.

## Kiểm thử cô lập

Nếu volume 5120 đã tồn tại, có thể thử một clone mới bằng hai lệnh dưới đây tại src/Retail.Web trên máy còn trống project retailcore-github-check và cổng 5121. Script tự sinh cấu hình trong .retail-local/github-check. Không dùng lại volume cũ để xác nhận cài mới.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Start-RetailCore.ps1 -GitHubCheck
powershell -NoProfile -ExecutionPolicy Bypass -File tests/http-smoke.ps1 -Compose -ComposeProject retailcore-github-check -Port 5121
```


Ở src/Retail.Web, lệnh đầu tạo project retailcore-release-check trên 5120 với bộ bí mật tự sinh tại .retail-local/release-check. Lệnh hai thực hiện đăng nhập, thử quyền và **tạo thêm chứng từ** chỉ trên bản thử. Chạy trên volume thử mới, không dùng smoke test ghi cho 5114 hay 5116. Lệnh cuối cần SDK 10 và Docker, tự dựng container SQL tạm. Để trống RETAIL_TEST_SQL.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File Start-RetailCore.ps1 -ReleaseCheck
powershell -NoProfile -ExecutionPolicy Bypass -File tests/http-smoke.ps1 -Compose -ComposeProject retailcore-release-check -Port 5120
dotnet test tests/Retail.SqlTests/Retail.SqlTests.csproj -c Release
```

Xem [kiểm thử sạch](docs/release-readiness/03-clean-environment-test.md) trước khi kết luận khả năng tái tạo. Script 008_business_queries, 009_benchmark, 011_large_dataset và các phiên 012 không phải migration khởi động. tests/benchmark-audit.ps1 cần SQL Server cục bộ, sqlcmd, quyền tạo database và tên instance phù hợp. Chỉ thử 012 trong instance SQL riêng vì tên catalog mà script yêu cầu trùng tên cơ sở của Compose.

## Sao lưu và phục hồi

Từ src/Retail.Web, dùng python -X utf8 scripts/demo/manage.py backup để tạo bản sao chuẩn mới trong volume demo và xác minh checksum. Sao chép tệp .bak ra nơi lưu riêng ngoài Git, đối chiếu SHA-256 và giữ tệp cấu hình cùng thông tin đăng nhập riêng. Dùng python -X utf8 scripts/demo/manage.py restore để phục hồi sang tên mới, kiểm tra rồi chuyển web demo. Lệnh này có thể làm gián đoạn phiên demo. Không chạy backup ngay trước khi muốn quay lại mốc cũ. Xem [hướng dẫn chi tiết](src/Retail.Web/docs/demo/05-demo-backup-restore.md). tests/recovery-audit.sql chỉ diễn tập trên dữ liệu thử mới tạo.

## Giới hạn bàn giao

Đây là môi trường trình diễn cục bộ dùng HTTP, Development và Swagger. Không công khai dịch vụ lên Internet. Dashboard phụ thuộc ngày máy chủ. Các hồ sơ ảnh, execution plan, log và ZIP cục bộ lưu riêng. Các liên kết đến log lịch sử trong biên bản cũ chỉ hoạt động khi có bộ minh chứng tương ứng. Repository không chứa bản sao database hay mật khẩu. Kết quả trên workspace sạch không xác nhận một clone GitHub cho đến khi phiên bản được đẩy lên và kiểm tra lại.

### Tài liệu tự kiểm tra DT02

Báo cáo chính có 18 hình UML riêng, mỗi trang hai hình từ trang 6 đến 14. [DBeaver và 39 FK](docs/report/k75/Kiem-tra-ERD-021.md) · [Khóa và FD](docs/report/k75/Ra-soat-FD-021.md) · [Phiếu tự chứng minh](docs/report/k75/Tu-chung-minh-3NF.md) · [Khai báo dự thảo](docs/report/k75/Thanh-vien-AI.md).
