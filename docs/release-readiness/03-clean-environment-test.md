# Kiểm tra môi trường sạch ngày 15/12/2026

Bản sao local trong %TEMP%/RetailClean-yxrs7vaj lấy từ cây làm việc và danh sách Git tại 01. Trước khi chạy, so sánh từng byte và kiểm tra đúng 350 đường dẫn, không kèm .git, .retail-local, thư mục build hoặc backup. Các tệp Markdown được đồng bộ lại sau khi ghi kết quả. Máy có Docker Desktop và cache gói, không phải một máy ảo mới. Tài khoản và cấu hình SQL được tạo riêng trong bản sao.

Thực hiện từ src/Retail.Web theo [README](../../README.md#kiểm-thử-cô-lập). Dùng -ReleaseCheck cho Compose project retailcore-release-check, chỉ mở 127.0.0.1 trên cổng 5120. Không kết nối volume của 5114 và 5116.

| Kiểm tra | Trạng thái | Bằng chứng |
|---|---|---|
| Tập tệp nguồn | PASS | manifest.sha256 và danh sách cục bộ tại 01 |
| Compose và build | PASS | SDK 10 restore và publish Release, provision kết thúc thành công, SQL và web healthy, mã thoát 0 |
| SQL Server 2022 và web | PASS | GET /health/ready trả 200, sqlcmd đọc MultiBranchRetailCore_Test |
| WebComposeMigration | PASS | 18 dòng gồm 001–007, 008_views_functions, 009_indexes, 010_security và 013–020 đến 020_web_ui_read_models.sql |
| Seed 002 trước smoke | PASS | 5 chi nhánh, 5 kho, 100 hàng hóa, 10 danh mục, 500 khách, 15 nhà cung cấp, 30 tài khoản, 500 dòng tồn, 0 hóa đơn |
| Đăng nhập | PASS | CORE-01 xác thực cả năm vai trò |
| HTTP smoke | PASS | 20 dòng PASS, mã thoát 0, kiểm tra quyền, CSRF, giao dịch kho, hóa đơn, điểm, báo cáo, Swagger, đăng xuất |
| Testcontainers | PASS | 28 đạt, 0 lỗi, 0 bỏ qua, 13 giây thực thi theo clean.trx và dotnet test, gồm bán đồng thời |

Dừng riêng hai container web và SQL của bản kiểm tra sau smoke, giữ nguyên volume. Bài test SQL chạy sau đó với RETAIL_TEST_SQL bỏ trống để dùng container riêng. Log start.log, smoke.log và test.log ở thư mục cục bộ nêu tại 01.

008_business_queries, 009_benchmark, bộ sinh dữ liệu lớn 011 và kịch bản đồng thời 012 là công cụ riêng, không tính vào số migration provision. NOT RUN cho tái tạo demo sáu tháng, benchmark lớn, kiểm thử giao diện toàn bộ và phục hồi trong đợt này. Không dùng kết quả final-review cũ làm kết quả kiểm thử mới. Tại mốc 5120 chưa push. Kết quả clone đã được bổ sung bên dưới.


## Kết quả Docker sau khi khởi động lại ngày 15/12/2026

Windows từng khởi động với HYPERVISORLAUNCHTYPE=OFF nên WSL2 không tạo được máy ảo. Đã đổi riêng hypervisorlaunchtype của mục {current} sang Auto theo phê duyệt. Sau khi khởi động lại, HypervisorPresent=True, docker-desktop chạy trên WSL2, Docker Engine Linux 29.10.1 hoạt động. Không reset Docker, không nạp lại demo.

| Hạng mục | Kết quả | Bằng chứng |
|---|---|---|
| Website nghiệm thu và demo | PASS | Dùng lại container hiện có, SQL healthy và /health/ready trả HTTP 200 trên cả 5114 và 5116 |
| Dữ liệu demo | PASS | 6.699 hóa đơn, 23.518 chi tiết hóa đơn, 33.036 đơn vị tồn kho, 540.075.000 đồng doanh thu, 35.400 điểm. Khớp 5/5 mốc yêu cầu |
| Docker Compose từ clone 12348b8 | PASS | Project retailcore-github-check trên 5121, volume riêng, 18 migration đến 020, 100 hàng hóa và 0 hóa đơn trước smoke |
| HTTP smoke trên Docker | PASS | 20 mục gồm đăng nhập năm vai trò, quyền, kho, bán hàng, báo cáo và đăng xuất |
| Testcontainers | PASS | 28/28 ca đạt, 0 lỗi, 0 bỏ qua. Không dùng RETAIL_TEST_SQL |

Đã dừng riêng web và SQL thử nghiệm 5121 sau HTTP smoke để chạy Testcontainers tuần tự. Giữ nguyên volume. Kết quả 5121 trên Docker bổ sung cho lần chạy SQL trực tiếp trên Windows.

Bằng chứng cục bộ nằm trong .retail-local/release của web, gồm bcd-verification.txt, after-reboot.txt, compose5121.log, compose-smoke5121.log và testcontainers5121.log. Kết quả tests/Retail.SqlTests/TestResults/Docker5121.trx trong clone ghi total=28, passed=28, failed=0, notExecuted=0. Không đưa log thô hoặc cấu hình riêng vào ZIP.
