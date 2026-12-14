# Bàn giao website Retail Core

## Chẩn đoán tải trang cổng 5114

- Trước bản sửa, web và SQL đều healthy. Health check, đăng nhập, CSS và JavaScript trả HTTP 200 trong khoảng 18–52 ms. Database trong container ở trạng thái ONLINE. Migration 020 và hai hàm đọc đã tồn tại. Kiểm tra SQL không thấy truy vấn bị chặn và tài khoản runtime đọc được tồn kho đúng phạm vi. Log ASP.NET trong khoảng kiểm tra không có SQL timeout.
- Log có hai lỗi giải mã antiforgery token. Trước đây Compose dùng khóa tạm trong bộ nhớ. Lần tạo lại container có thể làm token đã cấp không còn giải mã được. Cookie trước đây cũng dùng cùng tên giữa các stack Compose trên cùng hostname. Bản sửa lưu khóa trong volume `browser-keys` và đặt tên cookie theo project, dùng lại volume SQL `retailcore-final_core-data`.
- Chỉnh `Program.cs`, `Dockerfile` và `docker-compose.yml` cho cấu hình khóa phiên. Cập nhật `tests/http-smoke.ps1`, `tests/ux-readonly.ps1` và `tests/browser-layout.mjs` để nhận cookie có phạm vi và ghi nhận lỗi JavaScript hoặc lỗi tải CSS/JS.

## Nâng cấp giao diện Retail Core

- Bản nghiệm thu tại `http://127.0.0.1:5114` dùng lại volume `retailcore-final_core-data`. [Migration 020](../Data/Sql/020_web_ui_read_models.sql) chỉ bổ sung các hàm đọc phục vụ tìm kiếm, tên tham chiếu và lịch sử giá. Phạm vi role và chi nhánh được kiểm tra ở API và trong truy vấn SQL. Các procedure ghi, trigger và ràng buộc nghiệp vụ tiếp tục được dùng như trước.
- Sidebar phân nhóm theo vai trò, có nút thu gọn và mở trên khung hẹp. Header, breadcrumb, bảng, biểu mẫu, trạng thái và thông báo thống nhất. Dashboard có KPI, biểu đồ và đường tắt theo vai trò.
- POS tìm hàng theo mã, tên hoặc mã vạch, hiển thị tồn bán, đơn giá và thành tiền, gợi ý khách hàng, và yêu cầu máy chủ tính lại khi giỏ thay đổi. Nút thanh toán được khóa trong lúc chưa có báo giá hợp lệ. Transaction thanh toán xác minh lại giá và tồn.
- Báo cáo dùng dữ liệu thật. Biểu đồ báo cáo bảng biểu diễn tối đa tám dòng đầu trang và ghi rõ phạm vi. Dashboard sử dụng kỳ và phạm vi nêu trên từng chỉ số.
- Các view thay đổi gồm `Account/Login.cshtml`, `Account/Index.cshtml`, `MasterData/Index.cshtml`, `MasterData/Edit.cshtml`, `Warehouse/Document.cshtml`, `Inventory/Document.cshtml`, `Inventory/Documents.cshtml`, `Transfers/Create.cshtml`, `Transfers/Details.cshtml`, `Transfers/Index.cshtml`, `Sales/Create.cshtml`, `Sales/Index.cshtml`, `Sales/Details.cshtml`, `Reports/Table.cshtml`, `Reports/PriceHistory.cshtml` và các tệp dùng chung `Shared/_Layout.cshtml`, `Shared/_TransactionLines.cshtml`, `Shared/_RetailBars.cshtml`.
- Phần trình duyệt nằm trong `wwwroot/css/retail.css` và các script `retail-shell.js`, `retail-lookup.js`, `warehouse-document.js`, `sale-quote.js`. Các controller thay đổi là `AccountController`, `MasterDataController`, `ReportsController`, `InventoryController` và `UiLookupController`. Các model là `DashboardView`, `MasterDataModels` và `RetailUi`.
- Kiểm thử nằm trong `tests/browser-layout.mjs`, `tests/http-smoke.ps1`, `tests/ux-readonly.ps1` và `tests/ux-preservation.sql`. Các thao tác ghi hồi quy chạy trên Compose QA cổng `5115`. Kiểm thử trên cổng `5114` chỉ đọc nghiệp vụ. QA đã được dừng sau kiểm thử và giữ lại volume.

| Kiểm tra | Kết quả | Bằng chứng |
|---|---|---|
| Build Release và cú pháp JavaScript | PASS | Build 0 lỗi, 0 cảnh báo. Sửa lỗi nhận nhầm biến Razor `page` thành chỉ thị. |
| 28 ca Testcontainers SQL Server | PASS | [Kết quả từng ca](ux-testcontainers.txt). TRX trong `tests/Retail.SqlTests/TestResults/ux-final.trx`. |
| Luồng HTTP QA | PASS | [Kết quả HTTP](ux-http-regression.txt) gồm quyền, kho, chuyển có thiếu, thanh toán và điểm. |
| Quyền tra cứu và menu theo vai trò | PASS | [Kiểm tra chỉ đọc trên 5114](ux-readonly-results.txt) mở menu đủ năm vai trò, kiểm tra quyền API, xác nhận kho khác chi nhánh trả mảng rỗng và kiểm tra giá, tồn POS, doanh thu cùng hai phiên bản giá. |
| Giao diện và POS trên Edge | PASS | [Kết quả Edge](ux-browser-results.txt) tại 390, 768 và 1366 px. Kiểm tra mở menu, bảng báo cáo, chọn hàng, tính giá và khóa xác nhận sau khi thay giỏ. |
| Dữ liệu nghiệm thu và Docker | PASS | [Trước](ux-before.txt) và [sau](ux-after.txt) trùng khớp. HH001 có cả giá 4.500 và 5.000, tồn KH01 là 45, KH02 là 20. Doanh thu CN01 là 125.000 và CN02 là 20.000. KH0001 có 10 điểm. Phiếu chuyển 20 gói giữ trạng thái hoàn tất. Compose 5114 đạt health check trên volume cũ. |
| Thiết bị di động thật | NOT RUN | Kiểm tra kích thước được thực hiện bằng khung nhìn của trình duyệt. |

Lần chạy đầu phát hiện PowerShell 5 đếm kết quả JSON rỗng như một phần tử và kiểm tra Edge đọc trạng thái menu trước khi script khởi tạo. Đã sửa cách kiểm tra và chạy lại thành công. Các trạng thái PASS được lấy từ lần chạy lại.

## Bổ sung CORE-03 sau kiểm toán

- Bản nghiệm thu cổng `5114` đã áp dụng [migration 019](../Data/Sql/019_web_self_password.sql). Quản trị viên chọn chi nhánh trong danh sách, cấp tài khoản, đặt lại mật khẩu và khóa hoặc mở khóa qua màn hình Tài khoản hiện có. Người dùng đổi mật khẩu trong Hồ sơ với xác minh mật khẩu hiện tại. Mật khẩu mới được băm BCrypt và các phiên cũ bị thu hồi.
- Quản trị viên dùng **Hồ sơ → Đổi tên đăng nhập quản trị** để nhập thông tin do mình chọn trên website. Tài khoản quản trị khởi tạo được giữ để người dùng tự thực hiện bước này.
- [Kiểm tra HTTP CORE-03](core03-results.txt) đạt trên tài khoản giả lập, gồm nhập sai mật khẩu hiện tại, CSRF, thu hồi phiên khác, khóa và mở khóa, đổi tên quản trị và đăng nhập lại. Build Release đạt với 0 lỗi và 0 cảnh báo. Hồi quy Testcontainers đạt 28/28, xem `tests/Retail.SqlTests/TestResults/core03-regression.trx`.

## Cách nghiệm thu

- Website nghiệm thu chạy bằng Compose tại `http://127.0.0.1:5114`. Mở hồ sơ để kiểm tra vai trò và chi nhánh. Swagger ở `/swagger`, health check ở `/health/ready`.
- Tên đăng nhập và khóa tra mật khẩu của tám tài khoản giả lập nằm trong [README](../README.md). Các mật khẩu riêng được sinh cục bộ trong `.retail-local/accounts.env`, tệp đã kiểm tra nằm ngoài Git.
- VT01 quản lý tài khoản, gán vai trò, khóa hoặc mở khóa. VT02 quản lý chi nhánh, danh mục, hàng hóa và xem báo cáo toàn chuỗi. VT03 xem chi nhánh mình, sửa nhà cung cấp và xử lý sai lệch phiếu đến. VT04 nhập xuất, chuyển và nhận kho theo chi nhánh. VT05 lập hóa đơn, chọn thanh toán giả lập và quản lý hồ sơ khách hàng.
- Nghiệm thu thay đổi dữ liệu trên database cô lập. Script `tests/http-smoke.ps1` khởi động website riêng và chỉ nhận tên database có tiền tố `RetailCore_WebSmoke_`. Script để lại dữ liệu giả lập phục vụ đối chiếu.
- Dùng [README](../README.md) để chạy, chuẩn bị SQL và kiểm tra Compose.

## Mã nguồn và dữ liệu

- Nhánh `simplify/core-system`, dùng ASP.NET Core MVC .NET 10, Razor, Bootstrap, EF Core, SQL Server và BCrypt. SRS v1.0 vẫn là tài liệu Full. Web theo nhiệm vụ Master và ma trận 18 Core, vốn mang trạng thái dự thảo trong tài liệu yêu cầu.
- [014_web_transactions.sql](../Data/Sql/014_web_transactions.sql) giới hạn đọc phiếu chuyển và hóa đơn theo nhân viên, vai trò và chi nhánh. Cấp quyền metadata trên `dbo.HOA_DON` để procedure thanh toán kiểm tra trigger tích điểm. Đã kiểm tra `retail_app` thấy trigger và quyền SELECT trực tiếp trên bảng hóa đơn bằng 0.
- [015_web_master_data.sql](../Data/Sql/015_web_master_data.sql) quản lý danh mục, tài khoản, chi nhánh, hàng, nhà cung cấp và khách. Procedure kiểm tra quyền ghi, tạo kho cùng chi nhánh, chặn chu trình danh mục và audit thay đổi quyền tài khoản. Nhật ký tài khoản chứa vai trò, chi nhánh và trạng thái.
- [016_web_reporting.sql](../Data/Sql/016_web_reporting.sql) cung cấp lịch sử, tồn kho, nhập xuất tồn, hàng bán chạy và phiếu nhập xuất theo phạm vi. Procedure sửa số lượng và giá dòng phiếu nháp khóa chứng từ rồi kiểm tra trạng thái và quyền kho.
- [017_web_core_completion.sql](../Data/Sql/017_web_core_completion.sql) cho phép kho gửi sửa số lượng phiếu chuyển nháp. Migration bổ sung tổng hàng đã gửi còn đang chuyển hoặc chờ xử lý và báo cáo số thành viên, hóa đơn thành viên, điểm tích theo chi nhánh.
- [018_web_final_audit.sql](../Data/Sql/018_web_final_audit.sql) bổ sung dấu phiên dựa trên thông tin xác thực để thu hồi cookie cũ khi đổi mật khẩu. Procedure thêm dòng phiếu chuyển khóa phiếu trước khi kiểm tra giới hạn 50 dòng để giữ khả năng kiểm đếm.
- Các thao tác nhập, xuất, chuyển và bán dùng procedure có sẵn. EF Core truyền tham số, bao transaction cho các thao tác nhiều bước. Số lượng và giá nhập trên phiếu nháp có thể sửa trước khi xác nhận. Hóa đơn lưu giá tại thời điểm lập chi tiết, kiểm tra lại tổng tiền khi ghi nhận thanh toán.
- Các thay đổi thuộc `Controllers`, `Models`, `Services/LiveAccountCookieEvents.cs`, `Views`, `wwwroot/js`, `Data/Sql`, `tests`, cấu hình Compose và các tài liệu trong thư mục này. Phiên đăng nhập được đối chiếu với vai trò, chi nhánh và trạng thái tài khoản hiện tại tại mỗi yêu cầu xác thực.

## Đối chiếu từng Use Case

| Mã | Trạng thái | Bằng chứng đã chạy |
|---|---|---|
| CORE-01 | PASS | Đăng nhập seed theo năm vai trò, từ chối thông tin sai và POST thiếu CSRF. |
| CORE-02 | PASS | Đăng xuất qua HTTP, cookie bị xóa. |
| CORE-03 | PASS | Tạo tài khoản và gán vai trò qua HTTP, khóa và thu hồi phiên đã cấp. Test SQL kiểm tra audit. |
| CORE-04 | PASS | Tạo chi nhánh qua HTTP, kiểm tra tạo đúng một kho. Test SQL kiểm tra phạm vi của quản lý chi nhánh. |
| CORE-05 | PASS | Tạo danh mục cha–con qua HTTP và từ chối chu trình qua SQL. |
| CORE-06 | PASS | Tạo hàng qua HTTP, kiểm tra giá cũ và mới bằng truy vấn temporal trong test SQL. |
| CORE-07 | PASS | Quản lý chi nhánh tạo nhà cung cấp qua HTTP. Test SQL từ chối nhân viên kho ghi dữ liệu. |
| CORE-08 | PASS | Lịch sử kho hiển thị biến động của kho gửi và loại chứng từ bán ở kho nhận. Test SQL từ chối lịch sử đối với VT05. |
| CORE-09 | PASS | Tạo nháp, xác nhận và đối chiếu tồn qua HTTP. Test SQL kiểm tra sửa số lượng trước xác nhận. |
| CORE-10 | PASS | Tạo nháp và xác nhận qua HTTP. Test SQL xác nhận từ chối vượt tồn và rollback. |
| CORE-11 | PASS | Lập và sửa số lượng phiếu chuyển nháp qua HTTP và SQL. |
| CORE-12 | PASS | Xác nhận xuất qua HTTP. Test SQL từ chối nhân viên kho nhận xuất thay kho gửi. |
| CORE-13 | PASS | Kho nhận đếm thiếu, quản lý kho đến xử lý, nhân viên nhận xác nhận. HTTP kiểm tra hao hụt đúng một đơn vị. |
| CORE-14 | PASS | Tính giá, thanh toán giả lập qua HTTP, đối chiếu tiền và điểm. Test SQL kiểm tra tài khoản runtime, thanh toán trùng và tranh tồn. |
| CORE-15 | PASS | API trả hóa đơn và giá lưu. Test SQL xác nhận nhân viên bán hàng chi nhánh khác không tra được. |
| CORE-16 | PASS | Tạo thành viên, xem điểm qua HTTP. Test SQL xác nhận vai trò quản lý chi nhánh chỉ đọc. |
| CORE-17 | PASS | Doanh thu, hàng bán chạy và điểm thành viên mở qua HTTP. Ca SQL đối chiếu tổng điểm và quyền theo chi nhánh. |
| CORE-18 | PASS | Báo cáo nhập xuất tồn và hàng đang chuyển mở qua HTTP. Ca SQL đối chiếu số cuối kỳ và phạm vi hàng đang chuyển. |

## Kiểm toán cuối

| Hạng mục | Kết quả | Minh chứng |
|---|---|---|
| Build Release, JavaScript | PASS | 0 lỗi và 0 cảnh báo. Hai script JavaScript của audit và giỏ hàng qua kiểm tra cú pháp. |
| Menu, liên kết, biểu mẫu và quyền máy chủ | PASS | [Audit HTTP](final-http-audit-results.txt) theo tất cả liên kết menu của cả năm vai trò. Kiểm tra các quyền bị từ chối, CSRF, khóa tài khoản, đổi mật khẩu và đăng xuất. |
| Phạm vi chi nhánh | PASS | Audit HTTP chặn kho nhận xuất thay kho gửi và trả 404 khi nhân viên bán hàng ngoài chi nhánh tra hóa đơn. Đối chiếu luồng kho, hóa đơn và điểm bằng SQL. |
| ORM, tối thiểu 6 nghiệp vụ | PASS | Quản lý dữ liệu nền, nhập, xuất, chuyển kho, bán hàng, tra hóa đơn và báo cáo đều chạy qua EF Core. [Audit HTTP](final-http-audit-results.txt) có đối chiếu kết quả sau thao tác. |
| Testcontainers SQL Server 2022 | PASS | [28/28 ca](testcontainers-results.txt), gồm 26 ca trước và hai ca hồi quy dấu phiên và giới hạn dòng chuyển. TRX gốc nằm trong `tests/Retail.SqlTests/TestResults/final-audit.trx`. |
| Docker Compose tự dựng | PASS | [Audit Compose](compose-results.txt). SQL container riêng, provision migration và seed, web chờ provision hoàn tất. Khởi động sạch trên volume mới và đưa website vào trạng thái healthy. |
| Backup, xóa nhầm và phục hồi | PASS | [Recovery audit](recovery-audit-results.txt) trên database thử tạo riêng trong container. Ghi một dòng giả lập, backup và VERIFYONLY, xóa dòng thử, restore sang database khác, đối chiếu dòng đã phục hồi và CHECKDB. |
| Benchmark 3 truy vấn | PASS | [Số liệu CSV](benchmark-audit/summary.csv) và sáu actual execution plans cùng thống kê SQL Server nằm trong `docs/benchmark-audit`. Các pha dùng cùng một database giả lập riêng. |
| Git ignore và quét bí mật | PASS | [Kết quả quét](secret-audit-results.txt). Đã gỡ thông tin đăng nhập demo cố định và hash seed cũ. Credential cục bộ tạo mới nằm ngoài Git. |
| Giao diện trình duyệt | PASS | [Audit Edge](final-browser-audit-results.txt) ở khung 390 × 844 và 1366 × 768. Đã tương tác với gợi ý sản phẩm, nút tính tổng và thêm dòng; giỏ thay đổi thì yêu cầu tính lại. |
| Thiết bị di động thật | NOT RUN | Đã kiểm tra ở khung mô phỏng trên Edge. |

Các lần ghi dữ liệu kiểm thử cuối chạy trên database cô lập hoặc volume Docker. Database phát triển có sẵn không bị ghi đè hoặc cập nhật trong đợt audit này. Chạy trực tiếp bản nguồn mới với database phát triển cần áp dụng migration 018 theo README. Các dữ liệu giả lập trong stack nghiệm thu được giữ để đối chiếu. Git vẫn hiển thị thay đổi cục bộ và các file website chưa được theo dõi.

### Đối chiếu tích hợp ORM

| Nghiệp vụ | Mã nguồn | Đường kiểm tra |
|---|---|---|
| Quản lý chi nhánh, danh mục, hàng hóa | [MasterDataController](../Controllers/MasterDataController.cs) | EF Core `ExecuteSqlInterpolatedAsync` lưu dữ liệu và `SqlQuery` đọc theo quyền. |
| Nhập kho | [WarehouseController](../Controllers/WarehouseController.cs) | EF Core mở transaction, gọi procedure lập và xác nhận. HTTP kiểm tra số lượng sửa trước khi xác nhận. |
| Xuất kho | [WarehouseController](../Controllers/WarehouseController.cs) | EF Core gọi procedure và đọc chi tiết theo phạm vi. HTTP kiểm tra đã xác nhận, SQL thử xuất quá tồn. |
| Chuyển kho | [TransfersController](../Controllers/TransfersController.cs) | EF Core gọi stored procedure và đọc chứng từ bằng `SqlQuery`. HTTP kiểm tra gửi, nhận và hao hụt. |
| Bán hàng và thanh toán | [SalesController](../Controllers/SalesController.cs) | EF LINQ lấy giá. EF Core mở transaction thanh toán, kiểm tra đơn giá, số tiền và điểm qua HTTP. |
| Tra cứu hóa đơn | [SalesController](../Controllers/SalesController.cs) | EF Core `SqlQuery` có tham số. HTTP kiểm tra hóa đơn hợp lệ và chi nhánh khác nhận 404. |
| Tồn và báo cáo | [InventoryController](../Controllers/InventoryController.cs) | EF Core lọc biến động, báo cáo theo phạm vi. HTTP và SQL đối chiếu dữ liệu kho. |

## Bằng chứng và phạm vi đã có trước audit

- Build .NET 10 thành công, 0 lỗi và 0 cảnh báo. JavaScript giỏ hàng qua `node --check`. Swagger trả 200 và chứa API tra hóa đơn cùng tính giá.
- [Kết quả HTTP trước audit](http-smoke-results.txt) dùng SQL Server cục bộ cô lập `RetailCore_WebSmoke_b039c03a`. Bản chạy tại cổng `5111` đã xác minh dashboard cho cả năm vai trò và trang tồn cho bốn vai trò được phép. TRX của 26 ca ban đầu đặt tại `tests/Retail.SqlTests/TestResults/core-final.trx`.
- Compose trước audit đã chạy với Docker Engine Linux 29.10.1 và SQL Server bên ngoài container. Bản nghiệm thu hiện tại đã thay thế cấu hình đó bằng SQL Server nội bộ và dùng cổng `5114`.
- Đã chạy backup COPY_ONLY, VERIFYONLY, restore sang `RetailCore_WebSmoke_Restore_E8243B5470` và DBCC CHECKDB. Database nguồn và database phục hồi đều là môi trường giả lập.
- Dataset hiệu năng gồm 10.000 hóa đơn, 100.000 chi tiết hóa đơn và 100.500 biến động kho. Trên cùng database benchmark, số trang đọc logic giảm từ 177 xuống 16 ở truy vấn hóa đơn, 648 xuống 10 ở chi tiết hóa đơn và 1.124 xuống 5 ở biến động kho. Kết quả ghi riêng [trước index](benchmark-before.txt), [sau index](benchmark-after.txt) và [trên database hiệu năng hiện có](benchmark-current.txt). Thời gian chạy có thể thay đổi theo cache và tải máy.
- NuGet không báo gói dễ tổn thương tại thời điểm kiểm tra cho cả website lẫn project kiểm thử, sau khi cập nhật hai phụ thuộc gián tiếp của công cụ kiểm thử. Phiên bản vá tham chiếu [SSH.NET](https://github.com/sshnet/SSH.NET/security/advisories) và [System.Security.Cryptography.Pkcs](https://github.com/dotnet/runtime/security/advisories/GHSA-846f-f764-76mx).
- Các ca PASS ở trên bao phủ luồng chính cùng các ngoại lệ ghi trong cột bằng chứng. [Kiểm tra Edge headless](browser-layout-results.txt) đạt trên bản chạy trực tiếp và Compose, với đăng nhập, menu, tồn kho và hàng đang chuyển ở khung mô phỏng 390 × 844 và báo cáo điểm ở 1366 × 768. Chưa chạy trên thiết bị di động thật. Giỏ hàng gợi ý mã sản phẩm qua API và dùng mã thành viên đã tra cứu.
- Quy tắc hạn sử dụng theo lô trong SRS Full còn khác phạm vi schema SQL Server Core. Tạo hàng mới qua web dùng `KHONG_HSD`. Hàng cũ giữ cấu hình hiện tại. Việc chốt bỏ lô và các điều khoản FR/BR Full tiếp tục theo tài liệu Core và xác nhận học thuật.
- SQL Server phát triển được bổ sung đối tượng đọc/ghi và quyền theo đối tượng trong các migration web. Giao dịch smoke và dữ liệu kiểm thử được tạo ở database cô lập. Các database benchmark và restore được giữ để tra bằng chứng.

## Phần sử dụng AI

AI rà soát đặc tả Core, lập trình website và migration, xây dựng bộ test tự động, chạy thử trên SQL Server và Docker, thu thập số liệu và soạn tài liệu bàn giao. Sinh viên dùng mục này để khai báo trong phụ lục học thuật.
