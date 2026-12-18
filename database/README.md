# Khởi tạo CSDL PostgreSQL 17

> Tài liệu Core hiện hành · [ERD Retail Core](../docs/design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](../docs/design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

Migration tạo 35 bảng nghiệp vụ theo [ERD](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) và [từ điển dữ liệu](../docs/design/14-data-dictionary.md). Tên bảng và cột giữ nguyên như thiết kế, nên các truy vấn sử dụng dấu ngoặc kép cho các định danh này.

## Chạy từ thư mục gốc

Ví dụ PowerShell. Dùng tài khoản PostgreSQL đã được cấp quyền và thay cổng nếu cấu hình của máy khác. Lệnh tạo database cần quyền `CREATEDB`. Tùy chọn `-W` yêu cầu nhập mật khẩu qua trình khách. Nếu đã cấu hình tệp mật khẩu PostgreSQL cục bộ, có thể bỏ tùy chọn này.

```powershell
$pg = 'C:/Program Files/PostgreSQL/17/bin'
$dbUser = Read-Host 'Tai khoan PostgreSQL'
$db = 'multi_branch_retail'
& "$pg/createdb.exe" -h localhost -p 5432 -U $dbUser -W --template=template0 --encoding=UTF8 $db
if ($LASTEXITCODE -ne 0) { throw 'Khong tao duoc database. Kiem tra quyen hoac database da ton tai.' }
& "$pg/psql.exe" -X -h localhost -p 5432 -U $dbUser -W -d $db -f database/migrate.psql
if ($LASTEXITCODE -ne 0) { throw 'Migration that bai.' }
```

Nếu tên đã tồn tại, lệnh tạo sẽ báo lỗi. Chọn database thử riêng hoặc xác nhận đích trước khi áp dụng migration. `migrate.psql` dùng lệnh riêng của psql để đọc các tệp SQL và ghi phiên bản vào `retail_migration.schema_version`. Khóa giao dịch tuần tự hóa hai lượt chạy đồng thời trên cùng database. Lỗi hoàn tác cả lượt. Các phiên bản đã ghi được bỏ qua khi chạy lại. Các migration kế tiếp dùng số mới thay vì sửa phiên bản đã áp dụng.

Sau khi chạy, làm mới kết nối tương ứng trong DBeaver. Schema `public` chứa các bảng nghiệp vụ. Schema `retail_migration` chứa sổ phiên bản.

## Thứ tự và phạm vi

| Tệp | Tác dụng |
| --- | --- |
| `migrations/001_create_tables.sql` | Tạo bảng, PK, UNIQUE, DEFAULT và CHECK cùng dòng. |
| `migrations/002_add_foreign_keys.sql` | Thêm FK sau khi các khóa đích tồn tại, bao gồm cặp dòng chuyển–lần đếm. Chính sách xóa và cập nhật là RESTRICT. |
| `migrations/003_add_conditional_uniqueness.sql` | Chặn trùng lần thanh toán thành công, phiếu trả hoàn tất, nghĩa vụ đối soát, hiệu ứng tồn và điểm bằng chỉ mục UNIQUE có điều kiện. |
| `migrations/004_add_reporting_objects.psql` | Cài ba View báo cáo và hai Function chỉ đọc trong cùng giao dịch, ghi phiên bản 4 vào sổ migration. |
| `migrations/005_add_inventory_procedures.psql` | Cài P01–P03 để xác nhận nhập, xuất và xuất chuyển kho. |
| `migrations/006_add_transfer_receipt.psql` | Cài procedure kiểm đếm, xác nhận nhận chuyển và xử lý chênh lệch. Xem cách gọi và kiểm thử trong [README procedure](procedures/README.md#20c-03b--nhận-chuyển-kho). |
| `migrations/007_add_sales_payment_reconciliation.psql` | Cài procedure khởi tạo lượt thu và ghi bằng chứng đối soát tiền bán. Xem [quy trình commit và kiểm thử](procedures/README.md#20c-04a--đối-soát-tiền-bán-hàng). |
| `migrations/008_add_sales_completion.psql` | Cài [hoàn tất bán hàng, bảo vệ nội dung hóa đơn và trigger tích điểm](procedures/README.md#20c-04b--hoàn-tất-bán-hàng-và-tích-điểm). Cập nhật procedure ghi bằng chứng sai số tiền. |
| `migrations/009_add_return_intake.psql` | Cài [tiếp nhận và kiểm tra trả toàn bộ hóa đơn](procedures/README.md#20c-05a--tiếp-nhận-trả-hàng), ghi dự kiến tiền, điểm và lượng nhập lại. |
| `migrations/010_add_return_completion.psql` | Cài [đối soát hoàn tiền và hoàn tất trả hàng](procedures/README.md#20c-05b--hoàn-tiền-và-hoàn-tất-trả-hàng), nhập lại tồn, cập nhật điểm và bảo vệ chứng từ. |
| `migrations/011_add_sale_compensation.psql` | Cài [hoàn tiền bù trừ giao dịch bán thất bại](procedures/README.md#20c-05c--hoàn-tiền-bù-trừ-giao-dịch-bán-thất-bại), giữ bằng chứng độc lập và chặn thu hoặc bán khi nghĩa vụ đang mở hoặc đã hoàn. |
| `checks/smoke.sql` | Kiểm tra cơ bản trên database thử riêng, hoàn tác dữ liệu giả lập sau kiểm tra. |

Cách mã hóa kỹ thuật trong migration dùng `HOAN_TAT` cho mốc xác nhận nhập/xuất, hoàn tất bán và trả. Kết quả thanh toán dùng `THANH_CONG`, `THAT_BAI` hoặc `CHO_DOI_SOAT`. Các miền khác đã dùng trong CHECK nằm ngay cạnh cột. MaVach vẫn tùy chọn và chưa áp UNIQUE. PK kỹ thuật bigint đơn dùng identity, mã nghiệp vụ còn lại do bên gọi cung cấp. FK ghép của lần đếm chốt và ba FK ghép giảm tồn dùng MATCH SIMPLE vì cùng sử dụng một cột bắt buộc và một cột tùy chọn.

## Ràng buộc tiếp theo

| Căn cứ | Phần còn cần triển khai |
| --- | --- |
| BR-02, DR-03, BR-10, RV-26–27, RV-32 | Tạo chi nhánh và kho cùng giao dịch, chặn chiều thiếu kho. Dùng kiểm tra xuyên dòng cho chu trình danh mục và kiểm hạn sử dụng theo loại hàng. |
| BR-06–24, DEC-49/50/53, RV-04/07/09–18/31/37 | Xác nhận phải có chi tiết hợp lệ, nguồn lần nhận phải cùng kho/hàng/lô và đã xác nhận. Khóa và chọn FEFO/FIFO, ghi phân bổ, tồn và biến động nguyên tử. Kiểm pha chuyển, lô thực gửi bất biến, chênh lệch theo dòng, và ngưỡng tồn có thể bán. |
| BR-24–28/30–35, DEC-41/52, RV-01–05/08/20–23/33–37 | Kiểm cùng hóa đơn và số tiền giữa thanh toán và đối soát, xác minh giao nhận thực, giữ bằng chứng qua giao dịch độc lập, tái sử dụng UUID và tra kết quả sau mất phản hồi. Cập nhật điểm và lịch sử trong cùng giao dịch, dùng trigger tích điểm. |
| BR-36–40, DEC-49/51/52, RV-06/08/11/19/23/30/39/40 | Kiểm phân bổ bán gốc suy từ chi tiết trả và bảo vệ đích khỏi sửa/xóa. Kiểm trả toàn bộ, đúng chi nhánh, hạn 72 giờ, điểm đủ, hoàn/thu hồi đúng và chỉ nhập lại lượng được bán. Xử lý trong transaction hoặc trigger theo bất biến. |
| PER-02/14/15, NFR-04–07, RV-24/25/28/29/42 | Kiểm quyền Backend, quyền vai trò PostgreSQL, hash và bảo vệ audit. Điều kiện chi nhánh ACT-01/02 và quyền xác minh/giám sát đối soát vẫn chờ thống nhất PER. Migration chưa cấp các quyền này. |

Kiểm thử cơ bản sau khi áp dụng migration trên một database thử **riêng**:

```powershell
& "$pg/psql.exe" -X -h localhost -p 5432 -U $dbUser -W -d multi_branch_retail_test_20a -v ON_ERROR_STOP=1 -f database/checks/smoke.sql
```

Các ca đồng thời, xử lý tiền thực, phân quyền và nghiệm thu nghiệp vụ thuộc [kế hoạch kiểm tra](../docs/design/04-database-validation-plan.md).
## Dữ liệu mẫu cơ bản (20B)

Dữ liệu mẫu được lưu tại:

- `database/seeds/001_master_data.sql`
- `database/checks/seed_validation.sql`

### Lưu ý môi trường Windows

Trước khi chạy script SQL chứa tiếng Việt bằng psql, thiết lập mã hóa UTF-8:

```powershell
$env:PGCLIENTENCODING = "UTF8"
chcp 65001
```

Script dữ liệu mẫu sử dụng tham số psql `demo_password` để truyền mật khẩu tài khoản thử nghiệm. Không sử dụng mật khẩu demo trong môi trường triển khai thực tế.

### Kết quả kiểm thử

- Hệ quản trị: PostgreSQL 17.
- Database kiểm thử: `multi_branch_retail_seed_test`.
- Migration: thành công.
- Tổng dữ liệu mẫu: 1.470 bản ghi thuộc 10 bảng.
- Kiểm tra số lượng: 10/10 đạt.
- Kiểm tra tính nhất quán: 7/7 không phát hiện lỗi.
- Mật khẩu bcrypt: 30/30 hợp lệ, 30 chuỗi hash khác nhau.
- Lô hàng: 270 lô có hạn sử dụng và 30 lô không có hạn sử dụng.
- Định mức tồn kho: 100 sản phẩm tại mỗi chi nhánh.

### Kiểm thử chạy lại seed

Sinh viên trực tiếp chạy lại seed và validation trên PostgreSQL 17, tại database kiểm thử `multi_branch_retail_seed_test`.

- `BEGIN` và `COMMIT` thành công. Extension `pgcrypto` đã tồn tại và không phát sinh lỗi.
- Cả 11 câu `INSERT` trả về `INSERT 0 0`. Tổng số bản ghi vẫn là 1.470.
- Cả 10 kiểm tra số lượng đều `PASS`. Số lượng theo bảng gồm `CHI_NHANH` 5, `KHO_HANG` 5, `DANH_MUC` 10, `HANG_HOA` 100, `NHA_CUNG_CAP` 15, `LO_HANG` 300, `VAI_TRO` 5, `TAI_KHOAN` 30, `KHACH_HANG` 500 và `DINH_MUC_TON_KHO` 500.
- Cả 7 kiểm tra tính nhất quán đều có `SoLoi = 0`.
- `TongTaiKhoan = 30`, `SoHashKhacNhau = 30` và `SoMatKhauHopLe = 30`.
- Có 270 lô có hạn sử dụng và 30 lô không có hạn sử dụng.

Chưa so sánh dấu vân tay (fingerprint) dữ liệu trước và sau lần chạy lại. Chuỗi tên chi nhánh hiển thị sai dấu trong Terminal có thể do sai lệch mã hóa khi nhập hoặc hiển thị. Giá trị tiếng Việt đang lưu trong PostgreSQL chưa được đối chiếu trực tiếp.

Database kiểm thử được tạo riêng, không thay đổi dữ liệu trong database chính.

Dữ liệu giao dịch lớn và kiểm thử hiệu năng sẽ được thực hiện ở giai đoạn tiếp theo.

## View và Function (20C-02)

| Mã và đối tượng trong `public` | Đầu vào và kết quả |
| --- | --- |
| V01 `v_mat_hang_dang_kinh_doanh` | Danh sách hàng đang kinh doanh gồm mã, tên, danh mục trực tiếp và danh mục cha nếu có, đơn vị tính, giá bán và trạng thái. |
| V02 `v_tong_hop_ton_kho` | Từng cặp chi nhánh–mặt hàng có tồn hoặc định mức. Trả tồn vật lý, tồn có thể bán, ngưỡng và cờ dưới ngưỡng, theo Q06. |
| V03 `v_doanh_thu_chi_nhanh` | Từng chi nhánh–tháng có giao dịch hợp lệ. Trả số hóa đơn, số phiếu trả, thực thu, tiền hoàn và doanh thu thuần, theo Q11. |
| F01 `fn_ton_co_the_ban(text, text)` | Nhận mã chi nhánh và mã hàng, trả `bigint` từ V02. Cặp mã hợp lệ chưa có tồn trả 0. Mã thiếu, quá 32 ký tự hoặc không tồn tại báo `22023`. |
| F02 `fn_tinh_diem_thuong(numeric)` | Nhận tiền thực trả sau giảm điểm, trả điểm nguyên dưới dạng `numeric`. Thương nguyên của tiền không âm chia 10.000 bằng `floor(tiền / 10000)`. NULL, số âm và giá trị không hữu hạn báo `22023`. Hàm chỉ tính điểm. |

V02 loại hàng đã hết hạn và hàng ngừng kinh doanh khỏi tồn có thể bán. Kho nhận chỉ có hàng sau khi nhập lần nhận vào `TON_KHO`. V03 dùng giờ Việt Nam, ghi khoản thu vào tháng hoàn tất hóa đơn và khoản hoàn vào tháng hoàn tất phiếu trả như [quy ước Q11](queries/README.md). Cách quy kỳ là lựa chọn triển khai báo cáo.

Các View dùng `security_invoker = true`, các Function dùng `SECURITY INVOKER` và `search_path = pg_catalog, pg_temp`. Tên quan hệ nghiệp vụ được ghi kèm schema. Migration thu hồi quyền của `PUBLIC` trên cả năm đối tượng. Vai trò sử dụng cần được cấp quyền theo phạm vi nghiệp vụ, bao gồm quyền đọc các bảng nền của View theo mô hình invoker. F01 cũng đọc bảng chi nhánh và hàng hóa để kiểm tra mã. Việc phân quyền theo chi nhánh vẫn phụ thuộc chính sách truy cập đã chốt. [CREATE VIEW](https://www.postgresql.org/docs/17/sql-createview.html) · [CREATE FUNCTION](https://www.postgresql.org/docs/17/sql-createfunction.html)

### Cài đặt và kiểm thử

Chạy từ thư mục gốc repo bằng `psql`. Dùng database thử riêng và tài khoản có quyền chạy migration. Nếu đang ở phiên bản 3, trình chạy chỉ áp dụng phiên bản 4. Lần chạy sau kiểm tra sổ phiên bản và bỏ qua phần đã áp dụng. Sau khi cài, nạp [seed cơ bản](seeds/001_master_data.sql) nếu database thử chưa có seed.

```powershell
$env:PGCLIENTENCODING = 'UTF8'
$dbUser = Read-Host 'Tài khoản PostgreSQL'
$db = 'multi_branch_retail_reporting_test'
psql -X -h localhost -p 5432 -U $dbUser -W -d $db -f database/migrate.psql
if ($LASTEXITCODE -ne 0) { throw 'Migration thất bại.' }
psql -X -h localhost -p 5432 -U $dbUser -W -d $db -f database/checks/view_function_validation.sql
if ($LASTEXITCODE -ne 0) { throw 'Kiểm thử View và Function thất bại.' }
```

[view_function_validation.sql](checks/view_function_validation.sql) kiểm tra quyền đối tượng, kết quả trên seed và ca giao dịch có dữ liệu. Script nạp trực tiếp Q06 và Q11 để so sánh từng dòng với V02 và V03 theo cả hai chiều. Dữ liệu giả lập được hoàn tác cuối lượt.

### Kết quả kiểm thử thực tế

- Trên cụm PostgreSQL 17.12 thử riêng, migration tạo đủ ba View và hai Function. Lượt chạy lại trình migration bỏ qua phiên bản 004 đã ghi. Chạy lại riêng định nghĩa 004 trong một giao dịch cũng thành công.
- Seed tạo 1.470 bản ghi, đạt 10/10 kiểm tra số lượng và 7/7 kiểm tra nhất quán. Bộ kiểm thử View và Function chạy hai lần liên tiếp, mỗi lượt đạt **16/16 điều kiện** và xác nhận hoàn tác. Bộ kiểm thử Q01–Q20 chạy lại đạt **32/32 điều kiện**.
- Ca tồn cho kết quả 12 đơn vị vật lý và 10 có thể bán vì 2 đơn vị hết hạn. Hàng ngừng kinh doanh có tồn vật lý 4 và tồn có thể bán 0. Kho đích chưa nhận hàng và cặp chưa có định mức hoặc tồn đều trả 0 từ F01.
- Ca doanh thu phân đúng 25.000 đồng thực thu vào kỳ bán và 25.000 đồng hoàn vào kỳ sau. Các lần thất bại và nhiều dòng hàng không làm tăng doanh thu. V02 và V03 khớp Q06 và Q11 trên dữ liệu có giao dịch.
- F02 trả lần lượt 0, 0, 1 và 2 cho đầu vào 0, 9.999, 10.000 và 25.999 đồng. Các đầu vào âm, NULL và không hữu hạn bị từ chối. Ca tiền lẻ ngay dưới ngưỡng 10.000 vẫn trả 0.
- Vai trò thử bị từ chối khi đọc V01 nếu thiếu quyền đọc bảng nền và khi gọi F02 nếu thiếu `EXECUTE`. Hai thao tác thành công sau khi cấp đúng quyền trên cụm thử. Vai trò và các quyền cấp trong ca này được hoàn tác.

Chưa đo hiệu năng với dữ liệu giao dịch lớn hoặc kiểm tra chính sách truy cập theo từng chi nhánh trên môi trường ứng dụng.

## Migration 012 - Audit triggers

- Six audit triggers cover CHI_NHANH, HANG_HOA, TAI_KHOAN,
  VAI_TRO, QUYEN_HAN and VAI_TRO_QUYEN.
- INSERT, UPDATE and DELETE changes are recorded automatically.
- No-op updates are ignored.
- MatKhauHash is excluded from audit snapshots.
- Composite keys are encoded as JSON arrays.
- MaDoiTuong is extended from varchar(64) to varchar(256).
- Audit records participate in the same transaction as business changes.

### Validation results

Test database: multi_branch_retail_audit_final_test.

- Fresh migration 001-012: PASS.
- Master data seed: PASS.
- Automatic audit records: 140.
- Audit snapshots containing MatKhauHash: 0.
- Operation tests: 6/6 PASS.
- Composite key tests: 4/4 PASS.
- Maximum key tests: 4/4 PASS.
- Tested composite key length: 72 characters.
- Total assertion checks: 14/14 PASS.

### Remaining limitations

- Generic audit triggers do not identify authenticated application users.
- Audit protection against unauthorized modification is pending security setup.
- Inventory threshold changes are not covered by these six triggers.
- Extreme JSON escaping cases have not been tested.
- Full database regression testing is pending final acceptance.

## 20D-01 - Du lieu giao dich lon va benchmark

Dataset benchmark duoc tao boi `seeds/002_large_sales_dataset.sql` tren database thu rieng da chay migration va seed master 20B.

- 10.000 hoa don co tien to `PERF20D-HD-`.
- 100.000 dong `CHI_TIET_HOA_DON`, moi hoa don co dung 10 dong.
- Du lieu dung 5 chi nhanh, nhan vien ban hang VT05, khach hang va 100 mat hang tu master seed.
- Hoa don duoc giu o trang thai `DA_LAP`; khong gia lap thanh toan, phan bo ton, doanh thu da hoan tat hoac tich diem. Dataset phuc vu benchmark JOIN, GROUP BY va window function, khong duoc xem la 10.000 giao dich ban da hoan tat.
- Script chay lai an toan, chi bo sung dong con cho hoa don chua co chi tiet.

### Chay tren database thu rieng

Tu thu muc goc repo, sau khi chay migration va master seed:

```powershell
$pg = 'C:/Program Files/PostgreSQL/17/bin'
$db = 'multi_branch_retail_perf_test'
& "$pg/psql.exe" -X -h localhost -p 5432 -U postgres -W -d $db -v ON_ERROR_STOP=1 -f database/seeds/002_large_sales_dataset.sql
if ($LASTEXITCODE -ne 0) { throw 'Large dataset seed failed.' }
& "$pg/psql.exe" -X -h localhost -p 5432 -U postgres -W -d $db -v ON_ERROR_STOP=1 -f database/checks/large_sales_dataset_validation.sql
if ($LASTEXITCODE -ne 0) { throw 'Dataset validation failed.' }
& "$pg/psql.exe" -X -h localhost -p 5432 -U postgres -W -d $db -v ON_ERROR_STOP=1 -f database/performance/20d_01_sales_queries.sql
if ($LASTEXITCODE -ne 0) { throw 'Performance queries failed.' }
```

Neu database da co master seed thi khong chay lai master seed. Doi ten database trong lenh neu dang dung database thu khac. Khong commit mat khau demo vao repo.

### Gioi han nghiep vu

`HOA_DON` la bang giao dich chinh (10.000 ban ghi), `CHI_TIET_HOA_DON` la bang chi tiet giao dich (100.000 ban ghi). Hoa don o `DA_LAP` de bao toan quy tac: procedure hoan tat ban yeu cau ton kho da nhan hop le va bang chung doi soat tien da commit. Khong duoc sua truc tiep trang thai thanh `HOAN_TAT` de lam dep so lieu. Muon benchmark doanh thu da ghi nhan, can fixture rieng tao ton kho hop le va hoan tat ban qua procedure nghiep vu.

### Benchmark

`performance/20d_01_sales_queries.sql` chay ba mau truy van co `EXPLAIN (ANALYZE, BUFFERS, VERBOSE)`: tong hop theo chi nhanh/thang, top mat hang va xep hang hoa don bang window function. Luu output truoc va sau khi them index; khong them index tuy tien truoc khi do baseline.

### Tổng kết benchmark QP01–QP03

Ba báo cáo ghi thời gian thực thi trên PostgreSQL 17 với bộ dữ liệu PERF20D gồm 10.000 hóa đơn và 100.000 dòng chi tiết. Mức cải thiện và speedup dưới đây giữ nguyên cách làm tròn trong từng báo cáo.

| Truy vấn | Trước tối ưu | Sau tối ưu | Cải thiện | Speedup | Kết quả tương đương | Phương pháp tối ưu |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| [QP01 · Tổng hợp theo chi nhánh và tháng](performance/20d_01_qp01_results.md) | 373.019 ms | 52.262 ms | 85.99% | 7.14× | PASS, 65 dòng ở cả hai bản | Tổng hợp trước theo hóa đơn để giảm số dòng đưa vào bước gom nhóm cuối. |
| [QP02 · Top mặt hàng](performance/20d_02_qp02_results.md) | 86.975 ms | 60.254 ms | 30.72% | 1.44× | PASS, cùng kết quả Top 20 | Tổng hợp trước theo mặt hàng rồi mới JOIN bảng `HANG_HOA`. Báo cáo ghi nhận không cần thêm chỉ mục. |
| [QP03 · Xếp hạng hóa đơn](performance/20d_03_qp03_results.md) | 99.431 ms | 80.122 ms | 19.42% | 1.24× | PASS, cùng kết quả xếp hạng với 10.000 dòng | Tổng hợp chi tiết theo hóa đơn trước khi JOIN thông tin hóa đơn và tính xếp hạng. |

QP01 cải thiện nhiều nhất trong ba phép so sánh đã ghi. Bộ nhớ sắp xếp của QP01 giảm từ 9.323 KB xuống 775 KB. Số lần truy cập trúng bộ đệm dùng chung giữ nguyên giữa hai bản của từng truy vấn. Với QP03, bộ nhớ `HashAggregate` giữ ở 4.497 KB dù thời gian thực thi giảm.

Các kết quả đo thao tác JOIN, GROUP BY và xếp hạng trên hóa đơn giả lập ở trạng thái `DA_LAP`. Phạm vi đo là khối lượng xử lý truy vấn trên bộ dữ liệu thử, còn doanh thu đã ghi nhận nằm ngoài phạm vi. Các báo cáo cung cấp số đo trước và sau nhưng chưa ghi số lượt chạy hoặc độ biến thiên giữa các lượt. QP01 ghi `work_mem = 32MB`. Kết quả chỉ phản ánh phép đo đã lưu trên bộ dữ liệu và cấu hình được mô tả.

## Migration 013 — Phân quyền PostgreSQL

| Vai trò nhóm `NOLOGIN` | Phạm vi |
| --- | --- |
| `db_admin` | Quản trị đối tượng nghiệp vụ, sổ migration và ánh xạ tài khoản. Dùng tài khoản quản trị riêng và `SET ROLE db_admin` khi vận hành. |
| `db_app` | Gọi thủ tục và hàm được cấp trong `retail_api`. Mỗi điểm vào kiểm tra tài khoản và vai trò nghiệp vụ. |
| `db_readonly` | Gọi các hàm đọc được cấp trong `retail_api`. Áp dụng cùng quy tắc kiểm tra vai trò và phạm vi dữ liệu. |

Các điểm vào `SECURITY DEFINER` thuộc hai role nội bộ `NOLOGIN` với quyền đọc và ghi cấp theo dependency. Giữ các role nội bộ tách khỏi tài khoản đăng nhập. Role ứng dụng và báo cáo truy cập qua API, với quyền thao tác bảng gốc, sequence, thủ tục nội bộ và DDL bị thu hồi. Các trigger audit hiện có tiếp tục chạy trong giao dịch nghiệp vụ. Quy tắc gán người thực hiện trong nhật ký vẫn phụ thuộc vào từng trigger hoặc procedure hiện hành.

### Áp dụng và cấp tài khoản

1. Trên PostgreSQL 17, xác nhận tên database và `system_identifier` của cluster đích bằng kết nối quản trị đã được xác minh. Migration yêu cầu tài khoản bootstrap superuser, các migration 001–012 và các tên role/schema riêng của 013 chưa tồn tại. Role thuộc phạm vi cluster. Thiết kế hiện tại áp dụng một database 013 trên mỗi cluster.
2. Chạy `psql -X -v ON_ERROR_STOP=1 -v "retail_security_db=$db" -v "retail_security_cluster=$clusterId" -f database/migrate.psql` cùng các tham số kết nối đã được xác minh. Migration kiểm tra đích ngay trong giao dịch. Lần chạy lại dùng sổ phiên bản để bỏ qua 013 đã áp dụng.
3. DBA cấp LOGIN riêng với xác thực PostgreSQL và đúng một role nhóm ứng dụng hoặc báo cáo. Thực hiện cấp quyền quản trị bằng danh tính riêng. Dùng LOGIN mới với quyền tối thiểu và kiểm tra cả các quyền do role thành viên khác cấp. Từ phiên quản trị, ánh xạ LOGIN đến nhân viên đã tồn tại trong `TAI_KHOAN` sau khi xác minh cả hai danh tính.

   ```sql
   SET ROLE db_admin;
   INSERT INTO retail_security.login_binding (login_name, login_oid, ma_nhan_vien)
   SELECT rolname, oid, 'NV018'
   FROM pg_catalog.pg_roles
   WHERE rolname = 'retail_example_seller' AND rolcanlogin;
   RESET ROLE;
   ```

   Đây là ví dụ với mã nhân viên giả lập. Câu lệnh lưu tên và OID của LOGIN đã được cấp. Khi thu hồi, gỡ ánh xạ, thu hồi tư cách thành viên hoặc vô hiệu hóa LOGIN, rồi đóng các phiên của LOGIN đó. Sau phục hồi hoặc tạo lại role, xác minh và cấp lại ánh xạ với OID trên cluster đích.

4. Pool kết nối phải giữ danh tính PostgreSQL riêng cho từng LOGIN. Dùng pool tách theo LOGIN và xác thực backend dưới chính LOGIN đó. Kiểu dùng một tài khoản backend chung cho nhiều nhân viên chưa được hỗ trợ. `SET ROLE` và biến phiên không thay đổi danh tính `session_user` dùng để phân quyền API.

Các thao tác CRUD chưa có điểm vào API, ví dụ tạo nháp hóa đơn và sửa danh mục, cần hợp đồng API riêng trước khi tích hợp ứng dụng. Các lệnh truy vấn nghiệp vụ trực tiếp hiện hữu chạy qua tài khoản quản trị phù hợp khi hồi quy. Tài khoản báo cáo sử dụng các hàm đã cấp.

### Kiểm thử quyền trên cluster riêng

`checks/security_permissions_validation.py` gọi `psql` bằng các LOGIN giả lập riêng và kiểm tra cả SQL được phép lẫn SQL bị từ chối. Chạy trên database mới tên `multi_branch_retail_security_test` có migration 013 và seed cơ bản, trong cluster biệt lập chỉ lắng nghe loopback. Thêm PostgreSQL 17 vào `PATH` và chạy `python database/checks/security_permissions_validation.py --port <cổng-thử> --cluster-id <system_identifier>`. Script có ghi fixture và kiểm tra tên database, cổng, định danh cluster trước khi thực thi. Dùng cluster thử mới cho lần chạy tiếp theo để tránh trùng LOGIN và dữ liệu fixture.
