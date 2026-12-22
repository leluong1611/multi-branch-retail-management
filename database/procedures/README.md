# 20C-03A · Xác nhận nhập, xuất và xuất chuyển kho

Migration 005 cài [ba Procedure](001_inventory_procedures.sql) theo sổ phiên bản trong [migrate.psql](../migrate.psql). Bộ cài giữ nguyên migration 001–004 và 35 bảng nghiệp vụ.

| Procedure trong `public` | Tham số và kết quả |
|---|---|
| P01 `sp_xac_nhan_nhap_hang(text, text)` | Mã phiếu nhập, mã nhân viên xác nhận. Hoàn tất phiếu, tạo lần nhận tại kho và bút toán tăng cho từng dòng. Mã hàng–lô phải tồn tại trước khi xác nhận. |
| P02 `sp_xac_nhan_xuat_kho(text, text, text)` | Mã phiếu xuất, mã nhân viên xác nhận, mục đích `HUY_HET_HAN`, `HUY_HANG_HONG` hoặc `XUAT_KHAC`. Ghi phân bổ, giảm tồn, bút toán giảm và hoàn tất phiếu. Mã mục đích được thêm trước lý do đã lưu để truy vết. |
| P03 `sp_xac_nhan_xuat_chuyen(text, text, jsonb)` | Mã phiếu chuyển, mã nhân viên kho gửi và object tùy chọn theo dạng `{"<mã dòng>":"<mã lô mới>"}`. Ghi lịch sử đổi lô, thực gửi, phân bổ, biến động và trạng thái `DANG_VAN_CHUYEN`. Kho đích chưa nhận tồn. |

Procedure dùng `DA_LAP` cho trạng thái đã lập, `HOAN_TAT` cho nhập/xuất kho đã xác nhận và các mã trạng thái chuyển theo [thiết kế DEC-50](../../docs/design/12-transfer-discrepancy-design-review.md). Khóa nghiệp vụ chống xác nhận trùng là mã phiếu và pha. Gọi lại sau commit với cùng nội dung được hỗ trợ sẽ trả thông báo và giữ nguyên tồn. P03 từ chối yêu cầu đổi người xuất hoặc đổi lô đã gửi. P02 từ chối gọi lại với mục đích khác mục đích đã lưu. Chưa lưu UUID yêu cầu cho nghiệp vụ kho.

### Điều kiện chọn lô

- P01 kiểm tra khóa ghép hàng–lô và chế độ hạn dùng. UC-15 chưa quy định cấm nhập lô đã hết hạn. Lần nhận như vậy đi vào tồn vật lý, còn báo cáo và xuất chuyển loại lô đó khỏi phần có thể bán hoặc chuyển.
- P02 chỉ xử lý xuất kho thủ công theo lô được chọn. Kho, mặt hàng và lô của nguồn phân bổ phải khớp dòng xuất. `HUY_HET_HAN` yêu cầu hạn dùng từ hôm nay trở về trước. Các mục đích thủ công khác dùng tồn vật lý của lô hợp lệ. Bán hàng và chuyển kho dùng luồng riêng theo BR-17. FIFO trong lô dựa vào thời điểm nhận tại kho và mã lần nhận. Khi tồn tham chiếu một dòng chuyển, phải có pha nhận đã hoàn tất tại đúng kho.
- P03 xác nhận toàn bộ số lượng trên các dòng đã lập. Procedure khóa và lấy phần đầu của tồn nguồn đủ điều kiện cho tổng nhu cầu từng hàng. Thứ tự là hạn gần nhất còn hiệu lực, giờ nhận tại kho hiện tại, rồi mã lần nhận. Hàng không hạn dùng hai tiêu chí cuối. Những lần nhận được chọn được phân bổ vào các dòng cùng lô. Nếu nhu cầu phải lấy qua nhiều lô, phiếu phải có các dòng riêng theo cơ cấu lô FEFO. Procedure không tự gửi thiếu, tách dòng hoặc đổi lô ngoài object đã cung cấp. Mốc đánh giá hạn là ngày Việt Nam tại thời điểm xác nhận sau khi lấy khóa.

### Ranh giới giao dịch, khóa và quyền

Mỗi xác nhận chạy trong giao dịch `READ COMMITTED` của bên gọi. Procedure để lỗi truyền ra ngoài và dùng chung một giao dịch cho trạng thái, số dư, phân bổ, biến động và nhật ký. Xác nhận nên được gọi trong một giao dịch ngắn, một chứng từ mỗi lượt. Ứng dụng có thể đọc lại trạng thái phiếu và phân bổ khi mất phản hồi sau commit. Sequence có thể bỏ qua số đã cấp khi giao dịch hoàn tác.

| Pha | Bảng đọc và khóa | Bảng ghi |
|---|---|---|
| P01 | `PHIEU_NHAP`, `KHO_HANG`, `TAI_KHOAN`, `CHI_TIET_PHIEU_NHAP`, `HANG_HOA`, `LO_HANG` | `TON_KHO`, `BIEN_DONG_KHO`, `PHIEU_NHAP`, `NHAT_KY_HE_THONG` |
| P02 | `PHIEU_XUAT`, `KHO_HANG`, `TAI_KHOAN`, `CHI_TIET_PHIEU_XUAT`, `HANG_HOA`, `LO_HANG`, `TON_KHO`; đọc `PHAN_BO_XUAT_KHO` và chứng từ nguồn chuyển nếu có | `TON_KHO`, `PHAN_BO_XUAT_KHO`, `BIEN_DONG_KHO`, `PHIEU_XUAT`, `NHAT_KY_HE_THONG` |
| P03 | `PHIEU_CHUYEN_KHO`, hai hàng `KHO_HANG`, `TAI_KHOAN`, `CHI_TIET_CHUYEN_KHO`, `HANG_HOA`, `LO_HANG`, `TON_KHO`; đọc `PHAN_BO_CHUYEN_KHO` và chứng từ nguồn chuyển nếu có | `LICH_SU_DOI_LO_CHUYEN_KHO`, `PHAN_BO_CHUYEN_KHO`, `TON_KHO` nguồn, `BIEN_DONG_KHO`, `CHI_TIET_CHUYEN_KHO`, `PHIEU_CHUYEN_KHO`, `NHAT_KY_HE_THONG` |

Thứ tự khóa là đầu phiếu, kho theo mã (`COLLATE "C"`), tài khoản người xác nhận, dòng phiếu theo khóa chính, mặt hàng, lô theo khóa ghép và lần nhận theo `MaLanNhan`. Khóa `FOR NO KEY UPDATE` trên hàng `KHO_HANG` làm điểm tuần tự hóa ngay cả khi chưa có lần nhận. P01 phải lấy khóa kho trước khi tạo tồn. P02 và P03 phải lấy khóa cùng kho trước khi đọc và giảm tồn. Sau khi chờ, các lệnh đọc dưới `READ COMMITTED` thấy hiệu ứng đã commit. Khóa trọn kho đánh đổi khả năng song song của các mặt hàng trong cùng kho, nhưng dùng được với lược đồ hiện tại và giữ tập ứng viên ổn định giữa ba đường thực thi đã triển khai. Khóa dòng tồn và điều kiện `SoLuongTon >= số giảm` bảo vệ từng lần nhận. [Khóa PostgreSQL 17](https://www.postgresql.org/docs/17/explicit-locking.html) · [Mức cô lập PostgreSQL 17](https://www.postgresql.org/docs/17/transaction-iso.html)

Ba Procedure dùng `SECURITY INVOKER`, cố định `search_path` và thu hồi quyền `PUBLIC`. Mã nhân viên do bên gọi truyền vào phải là tài khoản đang hoạt động của vai trò nhân viên kho (`VT04` theo seed) tại chi nhánh nguồn. Ứng dụng phải xác thực danh tính và truyền mã từ phiên đã xác thực. Không cấp quyền ghi bảng cho người dùng cuối chỉ để họ gọi Procedure. Các đường tạo hoặc tiêu thụ lần nhận tiếp theo, gồm nhận chuyển, bán và nhập lại hàng trả, phải dùng cùng khóa kho trước khi truy cập tồn. Ghi trực tiếp có thể phá giao thức, vòng đời chứng từ và tính bất biến của lịch sử. Phân quyền ghi trực tiếp và xử lý đường ghi ngoài Procedure còn phải triển khai.

### Chạy kiểm thử

Từ thư mục gốc repo, dùng `psql` trên database thử riêng đã nạp seed cơ bản. `-W` cho phép nhập mật khẩu kết nối trực tiếp.

```powershell
$env:PGCLIENTENCODING = 'UTF8'
$dbUser = Read-Host 'Tài khoản PostgreSQL'
$db = 'multi_branch_retail_inventory_test'
psql -X -h localhost -p 5432 -U $dbUser -W -d $db -f database/migrate.psql
if ($LASTEXITCODE -ne 0) { throw 'Migration thất bại.' }
psql -X -h localhost -p 5432 -U $dbUser -W -d $db -f database/checks/inventory_procedure_validation.sql
if ($LASTEXITCODE -ne 0) { throw 'Kiểm thử kho thất bại.' }
```

[Script kiểm thử](../checks/inventory_procedure_validation.sql) kiểm tra nghiệp vụ và hoàn tác dữ liệu giả lập ở chế độ mặc định. Nếu nhận lỗi, `psql` dừng và trả mã lỗi. Không dùng database chính cho các lệnh kiểm thử.

### Hai phiên tranh chấp

Dùng database thử riêng đã migration và nạp seed, tên `multi_branch_retail_inventory_race_test` hoặc có hậu tố như `_v2`. Chế độ `inventory_race_setup` commit fixture để hai phiên cùng nhìn thấy, nên chỉ chạy một lần cho mỗi database thử mới.

```powershell
$raceDb = 'multi_branch_retail_inventory_race_test'
psql -X -h localhost -p 5432 -U $dbUser -W -d $raceDb `
    -v inventory_race_setup=1 -f database/checks/inventory_procedure_validation.sql
```

1. Ca tranh chấp tồn. Phiên A mở `BEGIN`, gọi `CALL public.sp_xac_nhan_xuat_kho('IP-RACE-OUT','NV008','XUAT_KHAC');` rồi giữ giao dịch. Phiên B gọi `CALL public.sp_xac_nhan_xuat_chuyen('IP-RACE-TRANSFER','NV008');`. Khi B đang chờ, commit A. B phải báo thiếu tồn vì A đã xuất 4 trong 5 đơn vị.
2. Ca xuất hiện lô ưu tiên mới. Phiên A mở `BEGIN`, gọi `CALL public.sp_xac_nhan_nhap_hang('IP-RACE-PHANTOM','NV008');` rồi giữ giao dịch. Phiên B gọi `CALL public.sp_xac_nhan_xuat_chuyen('IP-RACE-FEFO','NV008');`. Khi B đang chờ, commit A. B phải từ chối lô hạn xa vì lô hạn gần vừa được ghi nhận. Gọi lại bằng `CALL public.sp_xac_nhan_xuat_chuyen('IP-RACE-FEFO','NV008','{"9852":"IP-RACE-NEAR"}');`.
3. Chạy xác nhận cuối trên cùng database bằng `-v inventory_race_verify=1 -f database/checks/inventory_procedure_validation.sql`. Script kiểm tra trạng thái phiếu, lượng tồn, lịch sử đổi lô, tồn đích và tổng biến động.

Có thể dùng `SELECT pg_blocking_pids(<pid phiên B>);` từ phiên quan sát để xác nhận B bị A chặn trước lúc commit. Phiên B không cần mở giao dịch bao ngoài cho hai lệnh dự kiến thất bại.

### Kết quả kiểm thử thực tế

Trên PostgreSQL 17.12 thử riêng, migration 005 áp dụng trên database đã có phiên bản 004. Lượt chạy lại trình migration nhận phiên bản 005 từ sổ. Chạy lại riêng phần định nghĩa ba Procedure cũng thành công. Bộ kiểm thử mặc định chạy hai lượt trên bản cuối, mỗi lượt đạt **12/12 điều kiện** và xác nhận hoàn tác. Kiểm thử hồi quy View/Function và Q01–Q20 lần lượt đạt **16/16** và **32/32**.

| Ca | Kết quả quan sát |
|---|---|
| P01 · Nhập và gọi lại | 8 dòng từ hai phiếu tạo đúng 8 lần nhận, tổng 27 đơn vị. Gửi lại phiếu không tăng lần nhận hoặc nhật ký. Lô đến hạn ngày xác nhận đi vào tồn vật lý. |
| P01 · Dữ liệu sai và rollback | Từ chối phiếu trống, thiếu hạn của hàng có quản lý hạn và nhân viên khác chi nhánh. FK từ chối mã lô thuộc hàng khác. Lỗi mốc thời gian ở bước cập nhật đầu phiếu hoàn tác cả lần nhận và biến động đã ghi trong lệnh gọi. |
| P02 · Xuất và hủy | Xuất 2 đơn vị đúng lô và hủy 2 đơn vị đã đến hạn. Từ chối hủy với lý do hết hạn khi lô còn hạn, xuất từ tồn 0, mục đích bán và lần nhận chuyển bị ghi quá sớm. Gọi lại giữ nguyên lượng đã trừ. |
| P02 · Thiếu tồn ở dòng sau | Dòng đầu đã được xử lý trong Procedure, nhưng dòng sau thiếu tồn làm hoàn tác phân bổ, biến động và số dư dòng đầu. Phiếu vẫn đã lập. |
| P03 · Chọn lô và phân bổ | Lô hạn gần được xuất trước. Hai lần nhận cùng hạn và cùng thời điểm được phân bổ theo mã lần nhận (3 rồi 1). Hàng không hạn dùng FIFO. Đã thử phiếu có nhiều lô, chọn sai lô ưu tiên, đổi lô hợp lệ và gọi lại sau xuất. |
| P03 · Thực gửi và đối chiếu | Hai phiếu chuyển ghi tổng 14 đơn vị thực gửi, giữ tồn đích bằng 0. Đổi lô sai và gọi lại với lô khác không sửa thực gửi hoặc lịch sử. Số dư từng lần nhận khớp tổng biến động có dấu. |
| Hai phiên · P02 và P03 | Quan sát B chờ A bằng `pg_blocking_pids`. A xuất 4 trong 5. Sau commit, B yêu cầu 3 và bị từ chối. Tồn nguồn còn 1, kho đích chưa tăng và phiếu của B không có phân bổ. |
| Hai phiên · P01 và P03 | Quan sát B chờ A. Khi lần nhập lô hạn gần của A commit, B đọc lại và từ chối lô hạn xa. Gọi lại với lô gần xuất đúng 2, ghi đúng một lần đổi lô. Nguồn còn 3 ở lô gần và 4 ở lô xa, khớp sổ biến động. |

Chưa đo tải lớn hoặc thời gian chờ theo mức tranh chấp nhiều kho. Bán, trả và phân quyền từ ứng dụng thuộc các bước tiếp theo.

Căn cứ nghiệp vụ. [SRS](../../docs/requirements/SRS-v1.0.md) · [Business Rules](../../docs/requirements/10-business-rules.md) · [DEC-49 và DEC-50](../../docs/requirements/00-decisions.md) · [Từ điển dữ liệu](../../docs/design/14-data-dictionary.md) · [Thiết kế đồng thời](../../docs/design/10-transaction-concurrency-design-review.md) · [Truy vết tồn kho](../../docs/design/11-inventory-traceability-design-review.md)

## 20C-03B · Nhận chuyển kho

Migration 006 cài [`public.sp_nhan_chuyen_kho`](002_transfer_receipt.sql) theo UC-20–21, BR-18–23 và DEC-49–50.

| Tham số | Giá trị |
|---|---|
| `p_ma_phieu text`, `p_ma_nhan_vien text` | Mã phiếu đã xuất và mã tài khoản đã xác thực tại chi nhánh đích. |
| `p_thao_tac text` | `KIEM_DEM` do nhân viên kho đích (`VT04`) thực hiện. `XAC_NHAN` do nhân viên kho đích thực hiện nếu phiếu chưa có chênh lệch, hoặc quản lý chi nhánh đích (`VT03`) nếu phiếu đang chờ xử lý. |
| `p_theo_dong jsonb` | Object bao phủ mọi dòng. Khi kiểm đếm, giá trị là số lượng quan sát. Khi xác nhận, giá trị là mã lần kiểm đếm mới nhất của dòng. |
| `p_hao_hut jsonb` | Mặc định `{}`. Khi quản lý xác nhận, cung cấp `{"<mã dòng>":{"that_thoat":2,"ly_do":"Thiếu sau đối chiếu"}}` cho từng dòng thiếu. |

```sql
CALL public.sp_nhan_chuyen_kho('PC01', 'NV010', 'KIEM_DEM', '{"301":5,"302":0}');
-- Sau khi đọc mã lần đếm mới nhất của từng dòng, quản lý xác nhận.
CALL public.sp_nhan_chuyen_kho(
    'PC01', 'NV004', 'XAC_NHAN', '{"301":801,"302":802}',
    '{"302":{"that_thoat":2,"ly_do":"Thiếu toàn bộ dòng sau đối chiếu"}}'
);
```

Ví dụ giả lập có dòng 301 gửi 5 và dòng 302 gửi 2. Mỗi lượt kiểm đếm lưu một bản ghi mới cho từng dòng. Bên gọi có thể đọc kết quả theo `ThoiGianKiemDem DESC, MaLanKiemDem DESC`. Phiếu từng phát sinh chênh lệch giữ trạng thái chờ cho đến khi quản lý xác nhận. Dòng từng đếm thừa phải có lần đếm mới nhất khớp thực gửi. Khi chốt, lần đếm được tham chiếu từ dòng chuyển, còn hồ sơ chênh lệch lưu người xử lý, thời điểm, số thất thoát và lý do khi có hao hụt. Dòng thực nhận 0 được chốt trên chứng từ. Mỗi dòng thực nhận dương tạo một lần nhận và biến động `NHAN_CHUYEN` cùng mốc FIFO của phiếu. Có thể lần theo dòng chuyển về toàn bộ các lần nhận nguồn đã phân bổ.

Procedure dùng `READ COMMITTED`, `SECURITY INVOKER` và thu hồi quyền `PUBLIC`. Khóa đầu phiếu, hai kho theo mã, tài khoản, dòng, hàng và lô theo thứ tự P03. Khóa kho tuần tự hóa việc tạo tồn đích với P01–P03. Mã lần kiểm đếm giúp từ chối xác nhận theo dữ liệu cũ. Gọi xác nhận sau khi phiếu đã hoàn tất bị từ chối. Kiểm đếm lặp khi phiếu còn mở là một lượt kiểm đếm mới. Khi mất phản hồi, bên gọi có thể tra phiếu và lịch sử trước khi gửi lại. Quyền PostgreSQL và việc gắn danh tính phiên người dùng do lớp ứng dụng quản lý.

### Kiểm thử nhận chuyển

Chạy [script kiểm thử nhận chuyển](../checks/transfer_receipt_validation.sql) từ gốc repo trên database thử riêng `multi_branch_retail_receipt_test` hoặc tên có hậu tố như `_race`, đã chạy migration và nạp seed. Chế độ mặc định hoàn tác fixture.

```powershell
psql -X -d multi_branch_retail_receipt_test -f database/checks/transfer_receipt_validation.sql
```

Ca hai phiên dùng database thử mới với `-v receipt_race_setup=1` để commit fixture. Tra mã lần đếm trên dòng `20606` trong `KIEM_DEM_CHUYEN_KHO`, rồi gọi `XAC_NHAN` phiếu `RC-RACE` bằng `NV010` với mã lần đếm đó trong cả hai phiên. Phiên A mở giao dịch và giữ sau khi gọi. Phiên B gọi cùng lệnh và chờ. Kiểm tra `pg_blocking_pids` rồi commit A. B phải báo phiếu đã nhận. Chạy lại script với `-v receipt_race_verify=1` để đối chiếu lần nhận, biến động và nhật ký xác nhận duy nhất.

Trên PostgreSQL 17.12 biệt lập, migration chạy được từ database mới và khi nâng từ 005. Lượt chạy lại bỏ qua 006 theo sổ phiên bản. Script nhận chuyển đạt 10/10 điều kiện đối chiếu cùng các ca lỗi dự kiến. Quan sát `pg_blocking_pids` xác nhận phiên B chờ phiên A. Sau commit, B bị từ chối và script xác minh đúng một lần nhận 2 đơn vị, một hiệu ứng tăng tồn và một nhật ký xác nhận. Hồi quy P01–P03 đạt 12/12, View/Function đạt 16/16 và Q01–Q20 đạt 32/32.

## 20C-04A · Đối soát tiền bán hàng

Migration 007 cài [hai procedure](003_sales_payment_reconciliation.sql) theo UC-23, BR-26–28, BR-32, BR-34 và DEC-52. Hóa đơn đã commit ở trạng thái `DA_LAP` là đầu vào của lượt thu. Số phải trả là tổng số lượng nhân đơn giá đã lưu trên từng dòng, trừ 100 đồng cho mỗi điểm đã chọn. Lúc khởi tạo, procedure kiểm tra số dư điểm nếu có dùng điểm.

| Procedure | Tham số theo thứ tự |
|---|---|
| `sp_khoi_tao_thu_tien_ban` | Mã hóa đơn `text`, mã nhân viên `text`, mã yêu cầu `uuid`, số tiền phải trả `numeric`, phương thức `text` (`TIEN_MAT` hoặc `CHUYEN_KHOAN`). Truyền hai đối số `NULL` cuối cho hai tham số `OUT` là kết quả khởi tạo và trạng thái tiền. |
| `sp_ghi_nhan_thu_tien_ban` | Mã hóa đơn `text`, mã yêu cầu `uuid`, mã người ghi `text`, trạng thái tiền `text`, số tiền thực nhận `numeric`, thời điểm giao nhận `timestamptz` và bằng chứng `jsonb`. |

`KHOI_TAO_MOI` đánh dấu lượt vừa được tạo. Cùng UUID và nội dung trả `DA_TON_TAI` kèm trạng thái đã lưu để tra cứu. Cùng UUID với nội dung khác bị từ chối. Procedure tự sinh `KhoaNghiaVu = MaHoaDon || ':NHAN'`. Khóa đầu hóa đơn và chỉ mục duy nhất có điều kiện chặn cả hai yêu cầu dùng UUID khác nhau. Hóa đơn 0 đồng gọi với số tiền 0 và phương thức `NULL`, có thể bỏ UUID bằng cách truyền `NULL`. Kết quả `KHONG_THU` đi kèm trạng thái tiền `NULL` và không tạo hồ sơ.

| Trạng thái tiền | Cách ghi và ý nghĩa |
|---|---|
| `CHUA_THUC_HIEN` | Nhân viên bán hàng (`VT05`) đúng chi nhánh đã khởi tạo lượt thu. Nghĩa vụ giữ chỗ trong lúc chờ kết quả. |
| `DA_THUC_HIEN` | Đã xác nhận đủ số tiền khởi tạo, có giờ giao nhận và JSON bằng chứng dạng object có nội dung. Nhân viên lập lượt ghi kết quả trực tiếp. Sau khi đã báo chưa xác định, quản lý chi nhánh xác minh kết quả. Trạng thái nghiệp vụ của **hồ sơ đối soát** là `CHO_DOI_SOAT`. |
| `CHUA_XAC_DINH` | Khi chưa biết kết quả giao nhận, truyền số tiền thực nhận và thời điểm `NULL`. Từ migration 008 có thể ghi số tiền dương và thời điểm thực nhận nếu có bằng chứng, ví dụ thực nhận khác số phải trả. Nghĩa vụ vẫn khóa đường thu mới. |
| `THAT_BAI` | Quản lý (`VT03`) đang hoạt động tại chi nhánh hóa đơn xác minh không nhận tiền. Truyền số tiền 0, thời điểm giao nhận `NULL` và JSON bằng chứng có nội dung. Hồ sơ lưu người, giờ xác minh và kết luận `XAC_MINH_KHONG_NHAN_TIEN`. Lượt thu mới dùng UUID mới. |

Các procedure ghi vào `DOI_SOAT_GIAO_DICH`. Chúng đọc `HOA_DON`, `CHI_TIET_HOA_DON`, `TAI_KHOAN`, `KHACH_HANG` khi dùng điểm và `THANH_TOAN` để phát hiện kết quả nghiệp vụ đã có. Bằng chứng mới được nối thành sự kiện có người ghi, thời điểm và nội dung trong `BangChungDoiSoat`. Gửi lại cùng sự kiện cuối giữ nguyên bằng chứng và kết quả. Kết quả cuối có hiệu lực một lần. Hồ sơ cũ có kết quả không rõ hoặc thiếu xác minh hợp lệ giữ chặn, cần rà soát trước khi xử lý tiếp.

### Commit độc lập và phục hồi

1. Commit hóa đơn nháp. Khởi tạo lượt thu và commit riêng với `READ COMMITTED` và `synchronous_commit = on`. Chỉ giao nhận tiền sau khi bên gọi đã nhận kết quả `KHOI_TAO_MOI` và xác nhận chính giao dịch đó đã commit. `DA_TON_TAI` chỉ dùng để tra cứu, kể cả khi trạng thái vẫn là `CHUA_THUC_HIEN`.
2. Sau khi có kết quả thực tế, ghi bằng chứng và commit trong giao dịch đối soát riêng trước khi bắt đầu giao dịch hoàn tất bán. Procedure dùng giao dịch của bên gọi. Nếu đặt các lệnh trong cùng một giao dịch thì rollback sẽ hoàn tác cả bằng chứng.
3. Khi mất phản hồi, tra lại theo UUID và nghĩa vụ trước khi xử lý. Khi mất kết nối hoàn toàn, ngừng lượt thu mới và giữ bằng chứng ngoài PostgreSQL gắn với UUID, hóa đơn, chi nhánh, phương thức, giờ và người thực hiện. Sau phục hồi, đối chiếu hồ sơ đã commit và chứng từ thực tế. Giữ trạng thái chưa xác định nếu chưa đủ căn cứ. Chỉ xác minh không nhận tiền sau khi đã đối chiếu cả thao tác đang dở tại quầy để loại trừ việc lượt cũ tiếp tục giao nhận.

Thứ tự khóa là đầu hóa đơn, tài khoản, dòng hóa đơn và khách dùng điểm khi khởi tạo. Khi ghi kết quả, khóa đầu hóa đơn, tài khoản rồi hồ sơ đối soát. Các thao tác sửa nháp và hoàn tất bán về sau phải dùng cùng khóa đầu hóa đơn và đối chiếu lại số tiền, tồn và điểm. Các procedure dùng `SECURITY INVOKER`, cố định `search_path`, thu hồi quyền `PUBLIC`. Lớp ứng dụng chịu trách nhiệm xác thực danh tính bên gọi và quản lý quyền ghi trực tiếp. Bước 20C-04A dừng ở bằng chứng thu tiền. `THANH_TOAN` nghiệp vụ, tồn, điểm và xử lý hoàn tiền thuộc các bước sau. Cơ chế lưu chứng từ ngoài CSDL khi ngừng dịch vụ cần được triển khai ở lớp vận hành.

### Kiểm thử đối soát

Dùng PostgreSQL 17 trên database thử riêng `multi_branch_retail_payment_test` hoặc tên có hậu tố như `_race`, đã migration và nạp seed. [Script kiểm thử](../checks/sales_payment_reconciliation_validation.sql) dùng fixture giả lập và rollback ở chế độ mặc định.

```powershell
psql -X -d multi_branch_retail_payment_test -f database/checks/sales_payment_reconciliation_validation.sql
```

Trên database thử mới, chạy cùng script với `-v payment_setup=1` để commit fixture và bằng chứng của `PAY-PERSIST`, rồi mô phỏng rollback giao dịch nghiệp vụ. Với hóa đơn `PAY-RACE`, phiên A mở `BEGIN` và gọi lệnh dưới đây rồi giữ giao dịch. Phiên B gọi cùng lệnh với UUID cuối `011` thay cho `010`. Quan sát B chờ bằng `pg_blocking_pids`, rồi commit A. B phải bị từ chối với SQLSTATE `55000`. Chạy script với `-v payment_verify=1` để xác nhận chỉ một lượt thu cho `PAY-RACE` và bằng chứng của `PAY-PERSIST` vẫn còn.

```sql
CALL public.sp_khoi_tao_thu_tien_ban(
    'PAY-RACE', 'NV018', '04000000-0000-0000-0000-000000000010',
    15000, 'TIEN_MAT', NULL, NULL
);
```

Trên PostgreSQL 17.12 biệt lập, migration 007 áp dụng được từ phiên bản 006 và được bỏ qua khi chạy lại. Script đối soát đạt 7/7 điều kiện và các ca lỗi dự kiến. Phiên B chờ khóa, sau đó bị từ chối với SQLSTATE `55000`. Giao dịch mô phỏng hoàn tất bán rollback cả cập nhật hóa đơn và bản ghi `THANH_TOAN`, còn hồ sơ tiền đã nhận và tham chiếu bằng chứng vẫn đọc được. Hồi quy P01–P03 đạt 12/12, nhận chuyển đạt 10/10, View/Function đạt 16/16 và Q01–Q20 đạt 32/32.

## 20C-04B · Hoàn tất bán hàng và tích điểm

[Migration 008](../migrations/008_add_sales_completion.psql) cài [`sp_hoan_tat_ban_hang(text, text, uuid)`](004_sales_completion.sql). Tham số lần lượt là mã hóa đơn, nhân viên bán hàng đang hoạt động tại chi nhánh hóa đơn và UUID đã dùng để xác nhận đủ tiền. Với hóa đơn 0 đồng, bỏ UUID hoặc truyền `NULL`. Procedure sử dụng đơn giá lịch sử của dòng, tính lại số phải trả sau giảm điểm và kiểm tra số dư điểm cùng tồn sau khi lấy khóa. Hóa đơn trả tiền phải có hồ sơ nhận đủ tiền khớp UUID, hóa đơn, chi nhánh và nghĩa vụ. Hóa đơn 0 đồng có bản ghi `THANH_TOAN` thành công với phương thức và mã đối soát `NULL`.

Procedure lấy tồn đúng kho và mặt hàng. Hàng có hạn được xét từ lô còn hạn gần nhất, rồi theo giờ nhận và mã lần nhận. Hàng không hạn xét theo giờ nhận và mã lần nhận. Lần nhận từ nguồn chuyển phải thuộc phiếu đã hoàn tất nhận. Phân bổ, giảm tồn, biến động `XUAT_BAN`, bản ghi thanh toán, trừ điểm, hoàn tất hóa đơn, cập nhật hồ sơ đối soát và nhật ký cùng một giao dịch.

[Các trigger](../triggers/001_sales_triggers.sql) chặn tạo hóa đơn ở trạng thái `HOAN_TAT` và cố định đầu hóa đơn, chi tiết khi đã khởi tạo lượt thu hoặc có thanh toán thành công. Nội dung vẫn được giữ nguyên khi lượt thu đã được xác minh không nhận tiền. Khi chuyển sang `HOAN_TAT`, trigger kiểm tra số phải trả và bằng chứng nhận tiền, phân bổ đủ theo dòng, đúng kho và mặt hàng, biến động xuất bán cùng mốc hoàn tất, số dư tồn khớp sổ và lịch sử sử dụng điểm đúng khách, đúng lượng. Trigger tích điểm chạy sau các kiểm tra này, dùng F02 trên số thực trả và chỉ ghi khi khách là thành viên có điểm thưởng dương. Ràng buộc duy nhất theo hóa đơn và loại lịch sử bảo vệ việc ghi điểm một lần. Tài khoản có quyền ghi nhiều bảng vẫn cần được giới hạn ở lớp phân quyền để bảo vệ dữ liệu nguồn.

Thứ tự khóa là đầu hóa đơn → kho (`FOR NO KEY UPDATE`) → tài khoản → dòng hóa đơn → hàng → lô → lần nhận theo mã → khách hàng → hồ sơ đối soát. Kho là điểm tuần tự hóa chung với P01–P03 và nhận chuyển. Khách hàng được khóa cả khi hóa đơn không dùng điểm để tuần tự hóa cập nhật điểm giữa nhiều kho. Khi sửa chi tiết trực tiếp, trigger lấy khóa đầu hóa đơn theo mã và dùng `NOWAIT` để tránh chờ ngược với luồng hoàn tất. Nếu gặp SQLSTATE `55P03`, bên gọi cần đọc lại hóa đơn trước khi thử chỉnh sửa. Procedure và hàm trigger chạy với `SECURITY INVOKER`, cố định `search_path`, thu hồi quyền `PUBLIC`. Các thao tác nghiệp vụ dùng `READ COMMITTED` và danh tính đã xác thực từ bên gọi.

### Sai số tiền, rollback và mất phản hồi

[Bản thay thế procedure ghi tiền](005_sales_payment_amount_evidence.sql) giữ giao diện 007. Nếu thực nhận sai số tiền, ghi `CHUA_XAC_DINH` cùng số dương thực nhận, thời điểm và JSON bằng chứng. Số phải trả giữ ở `SoTienGiaoDich`, số thực nhận và thời điểm nằm trong sự kiện JSON. Hồ sơ này giữ chặn lượt thu mới, chặn hoàn tất bán và chặn xác minh không nhận tiền khi lịch sử đã có bằng chứng thực nhận dương. Việc xử lý tiếp cần đối chiếu thực tế. Bước này không tự thu thêm hoặc hoàn tiền.

Commit hồ sơ tiền trước khi mở giao dịch hoàn tất bán. Nếu bán lỗi, giao dịch bán rollback và hồ sơ tiền đã commit vẫn tồn tại để đối soát. Khi mất phản hồi sau hoàn tất, tra theo hóa đơn và UUID. Gọi lại đúng UUID trên hóa đơn đã hoàn tất chỉ trả thông báo và giữ nguyên hiệu ứng. Với hóa đơn 0 đồng, gọi lại với UUID `NULL`. Khi mất phản hồi sau **khởi tạo** thu tiền, `DA_TON_TAI` và trạng thái `CHUA_THUC_HIEN` chỉ phản ánh hồ sơ, không cấp quyền thu thêm. Xác minh tình trạng thực tế trước khi quyết định tiếp tục. Hoàn tiền bù trừ thuộc 20C-05.

### Kiểm thử bán hàng

Chạy [script kiểm thử](../checks/sales_completion_validation.sql) trên database thử riêng `multi_branch_retail_sale_test` hoặc tên có hậu tố như `_race`, đã migration và nạp seed. Chế độ mặc định hoàn tác fixture. Trên database thử mới, `-v sale_setup=1` commit hóa đơn và bằng chứng thu để chuẩn bị hai ca tranh chấp và hai ca lỗi sau thu tiền.

| Ca hai phiên | Phiên A, giữ giao dịch sau `CALL` | Phiên B, gọi khi A đang giữ khóa |
|---|---|---|
| Cùng kho, cùng tồn | `SB-ST-A`, `NV018`, UUID có hậu tố `000000000008` | `SB-ST-B`, `NV018`, hậu tố `000000000009` |
| Khác kho, cùng thành viên | `SB-PT-A`, `NV018`, hậu tố `000000000010` | `SB-PT-B`, `NV019`, hậu tố `000000000011` |

Các UUID dùng tiền tố `08000000-0000-0000-0000-`. Quan sát B chờ bằng `pg_blocking_pids`, commit A và xác nhận B báo thiếu tồn ở ca đầu, thiếu điểm ở ca sau. Chạy lại script với `-v sale_verify=1` để đối chiếu số dư, hóa đơn, thanh toán và bằng chứng tiền còn giữ sau rollback.

Trên PostgreSQL 17.12 biệt lập, migration 008 cài được từ 007, cài được trên database mới và được bỏ qua khi chạy lại. Trong lượt kiểm thử ban đầu, cả hai phiên B ở hai ca tranh chấp đều chờ khóa và đọc lại số dư sau khi A commit. Ca lỗi thiếu tồn ở dòng sau và ca lỗi tràn số dư tại trigger đều hoàn tác nghiệp vụ bán, đồng thời giữ hồ sơ tiền đã commit. Hồi quy P01–P03 đạt 12/12 và nhận chuyển đạt 10/10.

Lượt FIX01 đạt 8/8 điều kiện bán hàng, gồm chặn ghi trực tiếp thiếu hoặc sai dữ liệu, cùng 7/7 điều kiện đối soát và smoke. Fixture đối soát chạy procedure thực rồi rollback để kiểm bằng chứng. Các fixture báo cáo lịch sử cố ý nạp ảnh chụp cũ với trigger bảo vệ tạm tắt chỉ quanh lệnh nạp đầu hóa đơn trong giao dịch thử, rồi bật lại trước khi chạy kiểm tra báo cáo.

## 20C-05A · Tiếp nhận trả hàng

[Migration 009](../migrations/009_add_return_intake.psql) cài [`public.sp_tiep_nhan_tra_hang(text, text, text, text, jsonb)`](006_return_intake.sql). Tham số lần lượt là mã phiếu trả mới, mã hóa đơn gốc, mã nhân viên bán hàng (`VT05`) đang hoạt động tại chi nhánh bán, lý do, và mảng JSON phân loại. Mỗi phần tử ghi `dong_ban`, `lan_nhan_goc`, `so_luong` và `tinh_trang`. Nhân viên kiểm hàng và ghi `NGUYEN_VEN` cho hàng nguyên vẹn chưa mở hoặc `LOI_XAC_NHAN` cho hàng có lỗi đã xác nhận.

```sql
CALL public.sp_tiep_nhan_tra_hang('PT01', 'HD01', 'NV018', 'Đã kiểm hàng và xác nhận lỗi',
    '[{"dong_ban":301,"lan_nhan_goc":801,"so_luong":2,"tinh_trang":"NGUYEN_VEN"},
      {"dong_ban":301,"lan_nhan_goc":801,"so_luong":1,"tinh_trang":"LOI_XAC_NHAN"}]');
```

Ví dụ áp dụng cho hóa đơn có một dòng bán 3 đơn vị lấy từ lần nhận 801. Với hóa đơn nhiều dòng hoặc nhiều lần nhận, tổng từng dòng và từng cặp dòng–lần nhận phải khớp phân bổ bán gốc. Procedure tách chi tiết theo tình trạng và ghi lượng dự kiến nhập lại ở từng phân bổ. Chỉ phần nguyên vẹn của hàng đang kinh doanh và lô đủ điều kiện hạn dùng tại lúc tiếp nhận có lượng nhập lại dương.

Procedure tính dự kiến hoàn tiền từ `THANH_TOAN` thành công, hoàn điểm và thu hồi từ `LICH_SU_DIEM`. `DA_TIEP_NHAN` là yêu cầu đủ điều kiện tại lúc kiểm tra. `CHO_QUAN_LY` là yêu cầu hợp lệ nhưng số dư điểm cộng điểm được hoàn chưa đủ thu hồi. Cả hai để trống mốc hoàn tất và người duyệt. PostgreSQL lấy `ThoiGianTiepNhan` bằng `clock_timestamp()` sau khi kiểm tra, tối đa 72 giờ từ mốc hoàn tất hóa đơn. 20C-05B sử dụng lại mốc đã lưu theo DEC-51 và kiểm tra lại số dư điểm, điều kiện hoàn tất và điều kiện nhập lại.

Khóa theo thứ tự hóa đơn gốc → kho → tài khoản → dòng và phân bổ bán → hàng → lô → lần nhận → khách hàng → thanh toán và lịch sử điểm. Khóa đầu hóa đơn tuần tự hóa các lượt tiếp nhận. Hóa đơn đã có phiếu trả sẽ bị từ chối tạo mới, kể cả phiếu đang chờ. Khi mất phản hồi, tra cứu theo mã phiếu hoặc hóa đơn gốc. Procedure dùng `READ COMMITTED`, `SECURITY INVOKER`, cố định `search_path` và thu hồi quyền `PUBLIC`. Giao dịch chỉ tạo đầu phiếu, chi tiết, phân bổ trả và nhật ký tiếp nhận. Hoàn tiền theo DEC-52, thay đổi tồn và điểm thuộc 20C-05B.

### Kiểm thử tiếp nhận

Chạy [script kiểm thử](../checks/return_intake_validation.sql) trên database thử riêng `multi_branch_retail_return_test` hoặc tên có hậu tố như `_race`, đã migration và nạp seed. Chế độ mặc định hoàn tác fixture. Chạy `-v return_setup=1` trên database thử mới để commit fixture hai phiên. Cả hai phiên tiếp nhận hóa đơn `RT-RACE` bằng `NV018` và phân bổ gốc của dòng 20908, dùng mã phiếu `RT-RACE-A` và `RT-RACE-B`. Phiên A giữ giao dịch sau khi gọi. Quan sát B chờ qua `pg_blocking_pids`, commit A rồi kiểm tra B báo đã có phiếu. Chạy `-v return_verify=1` để xác nhận một phiếu và một nhật ký tiếp nhận.

Trên PostgreSQL 17.12 biệt lập, migration 009 cài được trên database mới, nâng từ 008 và bỏ qua đúng phiên bản khi chạy lại. Kiểm thử đạt 8/8 điều kiện và các ca từ chối dự kiến. Hóa đơn ở giờ 71 thiếu điểm được lưu chờ quản lý, còn yêu cầu mới ở giờ 73 bị từ chối. Phiên B chờ rồi bị từ chối sau commit của A, để lại một phiếu và một nhật ký. Hồi quy P01–P03 đạt 12/12, nhận chuyển 10/10, đối soát 7/7, bán hàng 8/8, View/Function 16/16, Q01–Q20 32/32 và smoke đạt.

## 20C-05B · Hoàn tiền và hoàn tất trả hàng

[Migration 010](../migrations/010_add_return_completion.psql) cài [ba procedure](007_return_completion.sql) cho phiếu đã tiếp nhận ở 20C-05A.

| Procedure | Tham số theo thứ tự |
|---|---|
| `sp_khoi_tao_hoan_tien_tra_hang` | Mã phiếu trả, mã nhân viên, UUID lượt hoàn và hai đối số `NULL` cho kết quả và trạng thái tiền. Số tiền và phương thức lấy từ thanh toán thành công của hóa đơn gốc. Với 0 đồng, truyền UUID `NULL`; procedure trả `KHONG_HOAN`. |
| `sp_ghi_nhan_hoan_tien_tra_hang` | Mã phiếu trả, UUID lượt hoàn, mã người ghi, trạng thái tiền, số tiền thực hoàn, giờ giao nhận và JSON bằng chứng. Khi chưa rõ kết quả, truyền `CHUA_XAC_DINH`, số tiền và giờ `NULL`. Nếu có chứng từ thực hoàn sai số tiền, có thể lưu số dương và giờ dưới trạng thái này để đối soát. |
| `sp_hoan_tat_tra_hang` | Mã phiếu trả, mã nhân viên, UUID đã xác nhận hoàn đủ tiền. Bỏ UUID hoặc truyền `NULL` khi số tiền hoàn bằng 0. |

Nhân viên bán hàng đang hoạt động tại chi nhánh bán xử lý `DA_TIEP_NHAN`. Quản lý cùng chi nhánh xử lý `CHO_QUAN_LY` khi đã đủ điểm và được ghi trên phiếu lúc hoàn tất. Procedure kiểm lại tổng trả, từng phân bổ bán gốc, thanh toán và lịch sử điểm. Giới hạn 72 giờ áp dụng cho mốc **đã tiếp nhận**, theo DEC-51.

### Giao dịch và phục hồi

1. Khởi tạo, rồi commit trước khi thực hiện hoàn tiền ngoài PostgreSQL. Chỉ `KHOI_TAO_MOI` đã được xác nhận commit mới mở một lượt giao nhận. Cùng UUID trả `DA_TON_TAI` để tra cứu. Khóa `<mã phiếu>:HOAN_TRA` chặn cả UUID khác khi lượt trước đang mở, chưa xác định hoặc đã hoàn. Lượt mới chỉ được mở sau khi quản lý đã xác minh không hoàn tiền (`THAT_BAI`) có bằng chứng.
2. Ghi bằng chứng trong giao dịch riêng và commit trước khi mở giao dịch hoàn tất. `DA_THUC_HIEN` kèm số thực hoàn, giờ và bằng chứng xác nhận tiền đã ra. Hồ sơ vẫn `CHO_DOI_SOAT` cho tới khi hoàn tất nghiệp vụ. Khi mất phản hồi, tra UUID và nghĩa vụ trước khi xử lý tiếp. Nếu PostgreSQL mất kết nối, giữ chứng từ ngoài theo DEC-52 và xác minh lại trước khi tiếp tục.
3. Hoàn tất cập nhật toàn bộ hiệu ứng trong một giao dịch. Hàng lỗi, hết hạn hoặc ngừng kinh doanh có lượng nhập lại 0. Mỗi phân bổ còn lượng dương tạo lần nhận theo cặp mã chi tiết trả–lần nhận gốc và biến động `NHAP_LAI_TRA_HANG`, cùng giờ hoàn tất dùng cho FIFO. Điểm được ghi theo hai loại `HOAN_DIEM` và `THU_HOI_DIEM`. Gọi lại với đúng thông tin của phiếu đã hoàn tất chỉ trả thông báo.

Schema hiện tại lưu số dư điểm và lịch sử, chưa có cấu trúc giữ chỗ điểm qua lúc giao nhận tiền. Khoá khách hàng giải phóng sau commit khởi tạo. Nếu giao dịch khác sử dụng điểm, lần hoàn tất sẽ khóa và kiểm tra lại số dư. Khi thiếu điểm, hồ sơ tiền đã commit vẫn chờ đối soát và khóa nghĩa vụ, kể cả khi nghiệp vụ trả rollback. Khi đủ điểm có thể tiếp tục bằng **chính UUID đã xác nhận hoàn**.

Thứ tự khóa là hóa đơn → phiếu trả → kho → tài khoản → dòng và phân bổ bán/trả → hàng → lô → lần nhận → khách hàng → thanh toán và lịch sử điểm → đối soát. Các procedure dùng `READ COMMITTED`, `SECURITY INVOKER`, cố định `search_path` và thu hồi quyền `PUBLIC`. [Trigger bảo vệ](../triggers/002_return_protection.sql) cố định nội dung đã tiếp nhận, chỉ cho giảm lượng nhập lại khi hàng mất điều kiện bán, kiểm tra hiệu ứng trước khi đổi trạng thái hoàn tất và giữ bằng chứng theo thứ tự nối thêm. Trigger kiểm tính nhất quán của dữ liệu. Quyền ghi trực tiếp nhiều bảng và quyền xác thực danh tính thuộc 20E. Hoàn tiền bù trừ cho bán chưa hoàn tất thuộc 20C-05C.

### Kiểm thử hoàn tất

Chạy [script kiểm thử](../checks/return_completion_validation.sql) trên database thử **mới** `multi_branch_retail_return_test_completion` hoặc có hậu tố, đã migration và nạp seed. Fixture được commit để kiểm tra bằng chứng độc lập. Trên database thử khác, chế độ `-v completion_setup=1` chuẩn bị ba ca hai phiên. Mỗi ca giữ giao dịch A sau khi gọi và quan sát B chờ bằng `pg_blocking_pids` trước khi commit A.

| Ca | Phiên A | Phiên B sau khi A commit |
|---|---|---|
| Khởi tạo cùng nghĩa vụ | `CB-GUEST`, `NV018`, UUID hậu tố `000000000001` | Cùng phiếu với hậu tố `000000000011` bị từ chối. |
| Hoàn tất cùng phiếu | Sau khi ghi và commit bằng chứng hoàn 20.000 đồng cho UUID A, gọi hoàn tất `CB-GUEST` | Gọi cùng UUID, nhận thông báo đã hoàn tất. |
| Tranh chấp điểm khác chi nhánh | Gọi `sp_hoan_tat_ban_hang('CB-POINT-SPEND','NV019')` | Hoàn tất `CB-LOW` bằng `NV003`, UUID hậu tố `000000000003`, bị từ chối vì thiếu điểm. |

UUID dùng tiền tố `10000000-0000-0000-0000-`. Chạy `-v completion_verify=1` để xác minh chỉ một lần hoàn tất và bằng chứng của phiếu thiếu điểm vẫn chờ đối soát.

Trên PostgreSQL 17.12 biệt lập, migration 010 cài mới, nâng từ 009 và chạy lại thành công. Bộ hoàn tất đạt 8/8 điều kiện và các ca lỗi dự kiến, gồm tràn số dư, sai số tiền, sai UUID, ghi trực tiếp thiếu hiệu ứng và rollback do lỗi nhật ký cuối giao dịch. Cả ba ca hai phiên đều quan sát được chờ khóa. Khởi tạo trùng bị từ chối, gọi hoàn tất trùng trả kết quả đã hoàn tất, còn tranh chấp điểm khác chi nhánh giữ bằng chứng chờ đối soát và tiếp tục được bằng UUID cũ khi đủ điểm. Hồi quy P01–P03 đạt 12/12, nhận chuyển 10/10, đối soát bán 7/7, bán hàng 8/8, tiếp nhận trả 8/8, View/Function 16/16, Q01–Q20 32/32 và smoke đạt.

## 20C-05C · Hoàn tiền bù trừ giao dịch bán thất bại

[Migration 011](../migrations/011_add_sale_compensation.psql) cài [ba procedure](008_sale_compensation.sql) cho quản lý đang hoạt động tại chi nhánh hóa đơn (`VT03`).

| Procedure | Tham số theo thứ tự |
|---|---|
| `sp_khoi_tao_hoan_tien_bu_tru` | Mã hóa đơn, mã quản lý, UUID nhận gốc, UUID hoàn, số thực nhận được xác minh, lý do bán thất bại, JSON bằng chứng xác minh, sau đó hai đối số `NULL` cho kết quả và trạng thái tiền. |
| `sp_ghi_nhan_hoan_tien_bu_tru` | Mã hóa đơn, UUID hoàn, mã quản lý, trạng thái tiền, số thực hoàn, giờ giao nhận và JSON bằng chứng. |
| `sp_hoan_tat_hoan_tien_bu_tru` | Mã hóa đơn, UUID hoàn và mã quản lý. |

Quản lý xác minh hóa đơn chưa hoàn tất và lý do bán không thể hoàn tất. Số được duyệt phải khớp sự kiện thực nhận đã lưu. Với hồ sơ 008 có số thực nhận lệch, procedure lấy số thực nhận dương từ sự kiện `CHUA_XAC_DINH` có bằng chứng và giờ nhận. Hồ sơ gốc giữ nguyên số dự kiến, trạng thái tiền và bằng chứng. Nghĩa vụ `<mã hóa đơn>:HOAN_KHAC_PHUC` lưu số thực nhận cần hoàn, phương thức gốc và liên kết `MaDoiSoatGoc`.

1. Khởi tạo và commit trước khi giao nhận tiền ngoài PostgreSQL. Chỉ tiếp tục giao nhận khi chính lượt trả `KHOI_TAO_MOI` đã được xác nhận commit. Cùng UUID và nội dung trả `DA_TON_TAI` để tra cứu.
2. Sau giao nhận, ghi bằng chứng trong giao dịch khác. `DA_THUC_HIEN` cần số thực hoàn đúng nghĩa vụ. Khi chưa xác định được kết quả, ghi `CHUA_XAC_DINH` với số tiền và giờ `NULL`. Có thể ghi kèm số dương và giờ nếu đã có chứng từ thực hoàn lệch. Lượt mới chỉ mở sau khi quản lý xác minh `THAT_BAI` với bằng chứng chưa hoàn tiền. Nếu đã ghi thực hoàn dương thì tiếp tục đối soát lượt cũ.
3. Commit bằng chứng trước khi mở giao dịch chốt đối soát. Procedure chuyển hồ sơ gốc và hồ sơ hoàn sang `DA_GIAI_QUYET`, ghi kết quả `DA_HOAN_TIEN_KHAC_PHUC` và nhật ký. Khi rollback, bằng chứng đã commit vẫn ở `CHO_DOI_SOAT`. Khi mất phản hồi, tra UUID và nghĩa vụ trước khi xử lý lại. Nếu PostgreSQL mất kết nối hoàn toàn, giữ chứng từ ngoài CSDL và xác minh theo DEC-52.

[Trigger bảo vệ](../triggers/003_sale_compensation_protection.sql) chặn ghi lượt thu mới, thanh toán bán thành công và chuyển hóa đơn sang hoàn tất khi lượt hoàn còn mở hoặc tiền đã hoàn. Nếu tất cả lượt hoàn đều đã được quản lý xác minh chưa hoàn tiền, điều kiện bán và thu tiền trở lại theo các procedure cũ. Bằng chứng của từng lượt vẫn được giữ. Luồng bù trừ chỉ ghi `DOI_SOAT_GIAO_DICH` và nhật ký. Chứng từ bán, tồn, điểm và doanh thu giữ nguyên.

Thứ tự khóa là hóa đơn → tài khoản → hồ sơ tiền nhận gốc → hồ sơ hoàn. Bán hàng dùng chung khóa hóa đơn trước khi khóa kho. Các procedure dùng `READ COMMITTED`, `SECURITY INVOKER`, cố định `search_path` và thu hồi quyền `PUBLIC`. Phân quyền ghi trực tiếp nhiều bảng thuộc 20E. Thao tác tiền thực tế và lưu chứng từ ngoài PostgreSQL do bên vận hành thực hiện.

### Kiểm thử hoàn bù trừ

Chạy [script kiểm thử](../checks/sale_compensation_validation.sql) trên database thử mới `multi_branch_retail_compensation_test` hoặc có hậu tố, đã migration và nạp seed. Fixture commit riêng để kiểm tra rollback vẫn giữ bằng chứng. Chế độ `-v compensation_setup=1` chuẩn bị ba ca hai phiên. Trong mỗi ca giữ giao dịch A sau khi gọi, quan sát B qua `pg_blocking_pids` rồi commit A.

| Ca | Phiên A | Phiên B |
|---|---|---|
| Trùng nghĩa vụ | Mở hoàn cho `CP-BLOCK` với UUID nhận hậu tố `000000000004`, UUID hoàn hậu tố `000000000014`. | Mở cùng hóa đơn với UUID hoàn hậu tố `000000000024`. |
| Hoàn bù trừ thắng | Mở hoàn `CP-HOLD` với UUID nhận hậu tố `000000000006`, UUID hoàn hậu tố `000000000016`. | Hoàn tất bán `CP-HOLD`. |
| Bán thắng | Hoàn tất bán `CP-SELL` với UUID nhận hậu tố `000000000005`. | Mở hoàn `CP-SELL` với UUID hoàn hậu tố `000000000015`. |

UUID dùng tiền tố `11000000-0000-0000-0000-`. Nhân viên bán giả lập là `NV018`, quản lý là `NV003`. Chạy `-v compensation_verify=1` để đối chiếu kết quả sau ba ca.

Trên PostgreSQL 17.12 biệt lập, migration 011 cài mới, nâng từ 010 và chạy lại thành công. Bộ hoàn bù trừ đạt 7/7 điều kiện và các ca lỗi dự kiến. Ca thực nhận 12.000 đồng trên nghĩa vụ bán 20.000 đồng hoàn đúng 12.000 đồng. Lỗi nhật ký khi chốt đối soát giữ nguyên bằng chứng đã commit. Cả ba ca hai phiên đều quan sát được chờ khóa. Lượt mở trùng bị từ chối, và bên lấy được khóa hóa đơn trước quyết định kết quả giữa bán và hoàn bù trừ. Hồi quy đối soát bán 7/7, hoàn tất bán 8/8, tiếp nhận trả 8/8 và hoàn tất trả 8/8 đều đạt.
