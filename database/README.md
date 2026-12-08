# Khởi tạo CSDL PostgreSQL 17

Migration tạo 35 bảng nghiệp vụ theo [ERD](../docs/design/erd.drawio) và [từ điển dữ liệu](../docs/design/14-data-dictionary.md). Tên bảng và cột giữ nguyên như thiết kế, nên các truy vấn sử dụng dấu ngoặc kép cho các định danh này.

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
