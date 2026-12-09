# 20D-03 — Sao lưu, phục hồi và diễn tập xóa nhầm

Quy trình đáp ứng [NFR-11](../../docs/requirements/07-non-functional-requirements.md#74-sao-lưu-và-phục-hồi) và [TC-06/TN-11](../../docs/requirements/14-acceptance-criteria.md). Các script dành cho Windows PowerShell, PostgreSQL 17, dữ liệu giả lập và hai cluster riêng. Cổng cố định là 55440 cho nguồn và 55441 cho đích. Hai cluster chỉ lắng nghe loopback. Script yêu cầu đúng tên database thử và định danh cluster do người vận hành xác nhận.

## Chạy trên máy khác

1. Cài công cụ PostgreSQL 17. Chuẩn bị cluster nguồn với database thử `multi_branch_retail_security_test`, migration 001–013 và fixture có dữ liệu để kiểm tra. Chuẩn bị riêng cluster đích mới, có `pgcrypto` sẵn trong bộ cài PostgreSQL, người dùng bootstrap khác nguồn và chưa có các role nghiệp vụ. Bản phục hồi dùng UTF-8 và locale C giống fixture của lượt này. Xác nhận encoding/locale trước khi dùng lại quy trình với archive khác.
2. Lấy `system_identifier` qua `pg_controldata` và kiểm tra lại bằng SQL `SELECT system_identifier FROM pg_control_system()` trên từng cổng. Khởi động nguồn với `default_transaction_read_only=on`, đích dùng SCRAM và `listen_addresses='127.0.0.1'`. Dừng các ứng dụng kết nối trong khi sao lưu. Trên cluster mới, dùng `initdb --auth=scram-sha-256 -W` để thiết lập thông tin xác thực tương tác. Nhập mật khẩu theo lời nhắc của PostgreSQL hoặc dùng cơ chế cấp bí mật của môi trường chạy.
3. Từ thư mục gốc repository, chạy hai lệnh sau với đường dẫn và biến đã xác minh. Dùng bộ checksum được ghi nhận khi tạo backup. Giữ backup và globals ngoài repository. File dump có dữ liệu bảng, gồm cả hash tài khoản ứng dụng, nên cần lưu trong thư mục hạn chế truy cập.

   ```powershell
   $pg = 'C:/Program Files/PostgreSQL/17/bin'
   & database/backup/backup.ps1 -PgBin $pg -BackupRoot $backupRoot -ClusterId $sourceId
   & database/backup/restore.ps1 -PgBin $pg -Bundle $bundle -ClusterId $targetId `
     -DumpSha256 $dumpSha -GlobalsSha256 $globalsSha -TocSha256 $tocSha
   ```

4. Script restore chỉ chấp nhận database đích chưa tồn tại, giữ owner và ACL của đối tượng, nạp trong một giao dịch và gắn lại OID của LOGIN. Script dùng tên chủ sở hữu nguồn `retail_test_bootstrap` dưới dạng `NOLOGIN` và để quản trị viên đích cấp lại membership. Nếu archive có bootstrap nguồn khác hoặc globals có quyền đặc biệt, DBA cần rà soát quy tắc phục hồi trước khi chạy. Dùng `-RolesPrepared` cho các database diễn tập tiếp theo trên cùng cluster sau khi đã phục hồi role thành công.
5. Dùng `psql -X -h 127.0.0.1 -p 55441 -U retail_restore_bootstrap -d multi_branch_retail_restore_test -f database/backup/inventory.sql` để kiểm kê. Với archive của lượt này, chạy thêm `validate_restored.sql` qua cùng kết nối. Dùng bản sao database riêng cho các validation có fixture ghi. Kiểm tra API bằng LOGIN thử có ánh xạ và LOGIN thử thiếu ánh xạ.

## Diễn tập xóa nhầm

1. Phục hồi cùng archive vào `multi_branch_retail_restore_drill` với `-RolesPrepared`. Đối chiếu đầu ra `inventory.sql` giữa bản chính và bản diễn tập.
2. Trên cổng **55441**, chạy `COMMENT ON DATABASE multi_branch_retail_restore_drill IS '<system_identifier của cluster đích>';` với bootstrap. Sau đó chạy `delete_drill.sql` bằng `psql -X -h 127.0.0.1 -p 55441 -U retail_restore_bootstrap -d multi_branch_retail_restore_drill -f database/backup/delete_drill.sql`. Script kiểm tra marker, tên database và cổng trước khi xóa một dòng audit và commit.
3. Phục hồi lại archive vào **database mới** `multi_branch_retail_restore_replay` với `-RolesPrepared`. Kiểm tra mã audit đã xóa xuất hiện lại và so sánh đầu ra `inventory.sql` với bản chính. Giữ bản bị xóa để đối chiếu. Dừng hai cluster an toàn sau khi hoàn tất.

## Kết quả thực tế ngày 2026-12-09

- PostgreSQL 17.12. Nguồn 55440 có ID `7717259076993190928`. Đích 55441 có ID `7717262694115868860`. Giai đoạn restore chỉ kết nối đích.
- Backup đã tạo trước đó tại `D:\PostgreSQL-Lab\20D-03\backup-20261209T112311Z-357fa354`. Archive custom 364.431 byte, globals 4.122 byte, mục lục 41.796 byte. Ba checksum khớp. Backup database mất 0,268 giây, globals 0,402 giây, kiểm tra mục lục 0,106 giây. Mục lục có 514 mục.
- Phục hồi bản chính mất khoảng 0,449 giây. Đối chiếu trực tiếp các khối dữ liệu trong archive với số dòng đích khớp **37/37 bảng, 1.686 dòng**. Kiểm kê đích có 35 bảng nghiệp vụ, 3 view, 14 sequence identity, 56 index, 183 constraint, 29 procedure, 28 function dự án và 16 trigger do dự án định nghĩa.
- Khôi phục 13 membership và gắn lại 11 ánh xạ LOGIN. LOGIN bán hàng và báo cáo thực hiện được truy vấn trong quyền. LOGIN thiếu ánh xạ bị từ chối với SQLSTATE `42501`. Kiểm tra ACL trực tiếp xác nhận quyền ghi hạn chế.
- `smoke.sql`, `audit_validation.sql` và `validate_restored.sql` đã chạy thành công. `view_function_validation.sql` dừng ở giả định tồn kho ban đầu bằng 0, trong khi archive chứa tồn kho đã phát sinh. Kiểm tra báo cáo trên dữ liệu thực tế dùng `validate_restored.sql`. Bộ `query_validation.sql` chưa chạy trong lượt restore.
- Diễn tập đã commit xóa audit ID **1**. Số dòng audit là **152 → 151 → 152** sau khi nạp lại archive, mất khoảng **0,407 giây**. ID **1** vắng mặt trên bản bị xóa và xuất hiện trên bản phục hồi lại. Kiểm kê hai bản phục hồi khớp, gồm số dòng, hash nội dung từng bảng, định nghĩa đối tượng và trạng thái sequence.
- Đã chạy các lệnh backup ở lượt trước, trước khi đóng gói thành `backup.ps1`. Lượt restore chạy trực tiếp `restore.ps1` trên cluster đích. Archive, globals và thông tin xác thực không được đưa vào Git.
