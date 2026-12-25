# 20 câu hỏi vấn đáp, giải thích SQL & phản biện · Issue #4 (Khánh Vân)

> Bộ 20 câu hỏi này tập trung vào **phần kiểm tra độc lập, 4 script SQL mới, phân tích sai lệch, ERD và chuẩn hóa** của Khánh Vân — **không lặp lại** 26 câu cơ bản trong `docs/report/k75/Hoi-dap.md`.

---

## Phần A. 20 câu hỏi vấn đáp và đáp án chuẩn

### Nhóm 1 – Đối chiếu độc lập schema (Q1–Q5)

**Q1. Em đã đối chiếu những nguồn nào để kiểm tra độc lập Retail Core 021?**  
5 nguồn độc lập: (1) catalog thực tế trên DB cô lập `RetailCore021_VanTest` (19 migration + `WebComposeMigration`), (2) mã DDL/migration (`001`–`021`, `ComposeDatabaseProvisioner.cs`), (3) EF Core (`RetailDbContext.cs`, `Models/Entities/*.cs`), (4) từ điển & báo cáo (`04-data-dictionary.csv`, `01-current-schema.md`, `Luoc-do-quan-he-021.md`), (5) sơ đồ kỹ thuật (`00-Tong-the-021.erd`, `00-Tong-the-021.svg`).

**Q2. Vì sao tên PK của `WebComposeMigration` khác nhau giữa CSV, `01-current-schema.md` và DB thử em mới tạo?**  
Vì trong `ComposeDatabaseProvisioner.cs` L86 chỉ viết `PRIMARY KEY` mà không đặt tên `CONSTRAINT PK_...`. SQL Server tự sinh tên kèm hậu tố hex ngẫu nhiên mỗi lần tạo DB (`3C15843A` ở CSV, `A89DC7A7` ở `01-current-schema.md`, `091BF754` trên `RetailCore021_VanTest`). Tương tự, cả 22 `DEFAULT` đều `is_system_named = 1`.

**Q3. Em phát hiện sai lệch nào trong `04-data-dictionary.csv` sau khi lên bản 021?**  
Hai điểm rõ nhất: (1) Dòng `BIEN_DONG_KHO.LoaiBienDong` vẫn ghi `"Loại hiệu ứng kho hoặc điểm theo bảng"` — dư âm từ 020 trước khi `LICH_SU_DIEM` bỏ cột này (`F-02`); (2) Cả `KHO_HANG.MaKho` và `KHACH_HANG.MaKhachHang` đều lấy ví dụ `KH01`, trong khi seed dùng `KH01` cho kho và `KH0001` cho khách (`F-03`). Còn lại 146 chữ ký kiểu/NULL/DEFAULT khớp 100%.

**Q4. So sánh `RetailDbContext.cs` với SQL 021 có những chênh lệch nào?**  
Thiếu `.HasDefaultValue(...)` cho 3 cột có `DEFAULT ((0))`: `CHENH_LECH_CHUYEN_KHO.SoLuongThatThoat`, `KHACH_HANG.SoDiemHienCo`, `TON_KHO.SoLuongTon` (`F-04`). Không khai báo `HasCheckConstraint` cho 37 CHECK; `HANG_HOA.SysStartTime`/`SysEndTime` là shadow properties qua `IsTemporal`; `HANG_HOA_HISTORY` và `WebComposeMigration` không có entity C# (`F-05`).

**Q5. Vì sao `LICH_SU_DIEM` có `column_id` là `1, 2, 3, 5, 6` (thiếu số 4)?**  
Khi `021_loyalty_normalization.sql` chạy `ALTER TABLE dbo.LICH_SU_DIEM DROP COLUMN LoaiBienDong`, SQL Server chỉ đánh dấu xóa metadata ở vị trí số 4 mà không đánh số lại `column_id` của các cột phía sau. Điều này hoàn toàn bình thường và là dấu vết xác nhận DB đã nâng cấp qua 021.

### Nhóm 2 – Kiểm tra ràng buộc, mồ côi & chu trình (Q6–Q10)

**Q6. Sự khác nhau giữa script mới của em và `src/Retail.Web/scripts/demo/validate.sql` là gì?**  
`validate.sql` bị khóa chỉ chạy trên tên DB `RetailCore_WebSmoke_DemoDT02*` và kiểm tra đối soát nghiệp vụ demo. Bộ script `tests/van/` chạy được trên mọi DB 021, bổ sung đối chiếu metadata 146 cột/23 PK/39 FK, quét động mồ côi trên 39 FK, chu trình đa cấp `DANH_MUC`, vòng lặp chuyển kho, nhất quán Temporal, và fault-injection 9 ca biên.

**Q7. Tại sao phải quét dữ liệu mồ côi bằng `NOT EXISTS` khi đã có 39 FK?**  
Vì FK có thể bị tắt (`is_disabled = 1`) hoặc tạo/bật lại với `WITH NOCHECK` (`is_not_trusted = 1`), khiến dữ liệu cũ không còn hợp lệ mà vẫn nằm trong bảng. Quét trực tiếp dữ liệu bằng `NOT EXISTS` kết hợp kiểm tra `sys.foreign_keys` (như `EC-03`) bắt được cả lỗi cấu hình lẫn dữ liệu mồ côi.

**Q8. `CK_DANHMUC_CHA` đã có rồi, tại sao vẫn kiểm tra chu trình đa cấp?**  
`CHECK ([MaDanhMucCha] <> [MaDanhMuc])` chỉ so sánh **trong 1 dòng**, nên chỉ chặn tự trỏ cấp 1 (`EC-02` = lỗi 547). Chu trình 2 cấp `CYC1 → CYC2 → CYC1` vẫn lọt qua DDL (`EC-01`). Hiện hệ thống chặn trong `sp_WebLuuDanhSach`, nhưng mọi DML trực tiếp bỏ qua SP vẫn tạo được chu trình.

**Q9. Trong CTE `DM_MULTI_CYCLE`, vì sao em khởi phát từ MỌI nút thay vì chỉ nút gốc `MaDanhMucCha IS NULL`?**  
Một chu trình tách rời (như `CYC1 ↔ CYC2`) **không có nút gốc NULL**! Nếu chỉ bắt đầu từ `WHERE MaDanhMucCha IS NULL`, truy vấn sẽ bỏ sót hoàn toàn chu trình đó. Vì vậy phải đi ngược từ mọi nút lên `ParentId` và dừng ngay khi `CHARINDEX('/' + p.MaDanhMuc + '/', w.PathIds) > 0`.

**Q10. Tại sao `EC-07` (`THANH_TOAN = 0`, `PhuongThuc = NULL`) lại `PASS`? Có mâu thuẫn với tài liệu không?**  
Có sai khác wording! `17-core-business-rules-proposal.md` (`CBR-18`) viết *"tổng tiền dương"*, nhưng `CK_TT_PHUONGTHUC` và `BR-26` (`DEC-41`) lại cho phép hóa đơn thực trả `0` đồng với phương thức `NULL` (`F-10`). `EC-07` chứng minh hành vi thật của DDL để nhóm đồng bộ lời văn tài liệu.

### Nhóm 3 – Temporal Table & Chuẩn hóa (Q11–Q15)

**Q11. Bằng chứng nào chứng minh không được gán `(MaHangHoa, SysStartTime)` làm PK cho `HANG_HOA_HISTORY`?**  
Thực nghiệm `EC-09`: cập nhật `GiaBan` của cùng mặt hàng `HH_TEMP_EC09` **2 lần trong 1 transaction** sinh ra 2 bản lịch sử (`hist = 2`), trong đó **1 bản có `SysStartTime = SysEndTime`** (`zeroLen = 1`) vì SQL Server lấy mốc thời gian bắt đầu giao dịch. Nếu có 3 lần sửa liên tiếp trong cùng giao dịch còn có thể trùng cả cặp `(SysStartTime, SysEndTime)`.

**Q12. Vì sao không thể nói "toàn bộ 24 bảng của Core 021 đạt 3NF"?**  
Có 2 lý do rõ ràng: (1) Nếu xét cả cột vật lý `PERIOD` trên `HANG_HOA`, mọi dòng hiện hành đều có hằng `SysEndTime = 9999-12-31 23:59:59.9999999`, tạo FD vế trái rỗng $\emptyset \to \text{SysEndTime}$; (2) `HANG_HOA_HISTORY` không có khóa ứng viên khai báo xác định. Ngoài ra phải chứng minh FD ngữ nghĩa trên từng bảng chứ không suy từ PK.

**Q13. Tại sao `CHI_TIET_HOA_DON` phải kiểm tra 2NF trên cả `{MaHoaDon, MaHangHoa}` khi PK chỉ là `MaChiTietHoaDon`?**  
Vì định nghĩa 2NF xét trên **MỌI khóa ứng viên**, không chỉ PK. `UQ_CTHD_HANGHOA` (`NOT NULL` cả hai cột) tạo khóa ứng viên ghép thứ hai $K_2 = \{\text{MaHoaDon}, \text{MaHangHoa}\}$. Đồng thời `MaHoaDon` và `MaHangHoa` trở thành **thuộc tính nguyên tố**, chỉ còn `SoLuongBan` và `DonGiaBan` là thuộc tính không khóa.

**Q14. Em bác bỏ phụ thuộc bộ phận `MaHangHoa → DonGiaBan` trong `CHI_TIET_HOA_DON` như thế nào?**  
Lấy 2 hóa đơn hợp lệ khác thời điểm (trước và sau khi `HANG_HOA.GiaBan` đổi giá): `HD1` mua `H1` giá `4500`, `HD2` mua `H1` giá `5500`. Cùng `MaHangHoa = H1` nhưng `DonGiaBan` khác nhau vì `BR-25` yêu cầu chụp giá lúc bán. Phản ví dụ hoàn toàn hợp lệ với mọi ràng buộc.

**Q15. `HANG_HOA.MaVach` có thể dùng làm khóa ứng viên không?**  
Không. Cột `MaVach` không có `UNIQUE`, cho phép `NULL`, và trong dữ liệu seed hiện tại có **100/100 dòng `NULL`** (`INFO_HH_MAVACH_NULL`). BR-03 cũng chỉ quy định `MaHangHoa` duy nhất.

### Nhóm 4 – ERD, Công cụ SQL & Trung thực học thuật (Q16–Q20)

**Q16. Những thông tin quan trọng nào chưa thể hiện rõ trên SVG ERD kỹ thuật 021?**  
(1) Không có ký hiệu `1..N` tối thiểu (nằm ở SP); (2) `CHI_NHANH–KHO_HANG` là `0..1` thay vì `1..1` (`CBR-02`); (3) Chưa có ký hiệu đường nối Temporal `HANG_HOA ↔ HANG_HOA_HISTORY`; (4) Chưa hiển thị `CHECK` (`CK_BDK_NGUON` XOR, `CK_PCK_KHO`), `NO ACTION`, và cơ chế phối hợp `UX_BDK_CHUYEN` + `CK_BDK_CHIEU` đằng sau nhãn `02`; (5) Tên FK không nằm trực tiếp trên SVG.

**Q17. `CHI_TIET_PHIEU_NHAP` khác gì `CHI_TIET_PHIEU_XUAT` và `CHI_TIET_HOA_DON` về khóa?**  
`CHI_TIET_PHIEU_NHAP` **không có** `UNIQUE (MaPhieuNhap, MaHangHoa)` (`EC-08`), để cho phép cùng một phiếu nhập ghi 2 dòng cùng mã hàng nhưng khác giá nhập. Vì vậy nó chỉ có 1 khóa ứng viên `PK (MaChiTietNhap)`.

**Q18. Tại sao khi test trên máy em lại báo `WARN (MajorVersion = 15)`?**  
Vì máy cục bộ cài **SQL Server 2019 Express (`15.0.2000.5`)**, không phải SQL Server 2022 (`MajorVersion = 16`). Em giữ nguyên cảnh báo để báo cáo trung thực môi trường kiểm thử, không bịa kết quả SQL Server 2022.

**Q19. Khi viết script `01` và `04`, em gặp lỗi SQL Server thực tế nào và sửa ra sao?**  
Ở `01`: lỗi `Msg 451` xung đột collation trong `UNION ALL` khi gộp `sys.check_constraints.definition` với literal → sửa bằng `COLLATE DATABASE_DEFAULT`. Ở `04`: lỗi `Msg 13560` compile-time khi `DELETE` từ `HANG_HOA_HISTORY` cùng batch với `SYSTEM_VERSIONING = OFF` → sửa bằng `EXEC sys.sp_executesql`.

**Q20. Phần nào trong Issue #4 em phải tự hoàn thành trước khi bảo vệ?**  
(1) Tự vẽ **ERD khái niệm độc lập** (≥ 10 thực thể, lưu `.drawio` và ảnh xuất), (2) Tự điền **phiếu chứng minh 3NF** cho `HANG_HOA`, `TON_KHO`, `CHI_TIET_HOA_DON` (lập $F$, tính bao đóng, kết luận), (3) Hoàn tất xác thực GitHub `khvanng206` để commit/push/mở PR vào `simplify/core-system` (và sửa mô tả khai báo AI nếu có).

---

## Phần B. Giải thích từng khối SQL mới (và tại sao dùng từng câu lệnh)

### 1. `01_schema_metadata_audit.sql`
- **Khối 0 (`SERVERPROPERTY`, `@@SERVERNAME`):** Nhận diện phiên bản thật để tránh báo cáo nhầm SQL 2019 thành 2022.
- **Khối 1 (`@Kpi` + `sys.tables`, `sys.columns`, `sys.key_constraints`, `sys.foreign_keys`, `sys.foreign_key_columns`, `sys.indexes`, `sys.check_constraints`, `sys.default_constraints`, `sys.triggers`):** Dùng **system catalog** vì đây là nguồn chân lý vật lý, không phụ thuộc `INFORMATION_SCHEMA` (vốn thiếu filtered index, temporal, `is_not_trusted`, `column_id`). Đếm `sys.foreign_keys` (39 ràng buộc) tách riêng với `sys.foreign_key_columns` (40 cột).
- **Khối 2 (`FULL OUTER JOIN` với `@ExpectedTables`):** Dùng `FULL OUTER JOIN` (thay vì `INNER JOIN`) để bắt được **cả hai chiều sai lệch**: bảng thiếu và bảng lạ phát sinh ngoài chuẩn 021.
- **Khối 3 (`LAG(c.column_id)`):** Cho thấy bước nhảy `3 → 5` của `LICH_SU_DIEM` sau khi bỏ cột số 4.
- **Khối 4 (`STRING_AGG ... WITHIN GROUP (ORDER BY ...)`):** Ghép tên cột đúng thứ tự định nghĩa khóa ghép (`key_ordinal` / `constraint_column_id`). Dùng `HAVING COUNT(*) > 1` để lọc riêng khóa ghép.
- **Khối 5 (`is_disabled = 1 OR is_not_trusted = 1`, `COLLATE DATABASE_DEFAULT`):** Phát hiện ràng buộc bị vô hiệu hóa hoặc thêm `WITH NOCHECK` (Optimizer không tin dùng cho kế hoạch truy vấn) và phát hiện FK khác `NO_ACTION`.
- **Khối 6 (`is_system_named = 1`):** Liệt kê mọi PK/DEFAULT tự sinh tên để chứng minh nguyên nhân khác mã hex giữa các DB.
- **Khối 7 (`collation_name`):** Kiểm tra tính đồng nhất collation (`SQL_Latin1_General_CP1_CI_AS`).

### 2. `02_integrity_orphan_duplicates.sql`
- **Khối 1 (`CURSOR` + `sys.sp_executesql` + `@cnt OUTPUT`):** Tự động sinh câu `NOT EXISTS` cho **tất cả 39 FK** (kể cả FK ghép `FK_BDK_TONKHO` nhờ `STRING_AGG(..., ' AND ')`), bắt được dữ liệu mồ côi ngay cả khi FK bị `NOCHECK`. Dùng `QUOTENAME` để tránh SQL injection / lỗi ký tự tên bảng.
- **Khối 2 (`GROUP BY ... HAVING COUNT(*) > 1`):** Kiểm tra trùng lặp vật lý độc lập với index (`TON_KHO`, 3 `UQ` ghép, 7 `UQ` đơn, 4 `UX` lọc `WHERE ... IS NOT NULL`).
- **Khối 3 (`INFO_*`):** Chỉ quan sát thống kê (không báo lỗi đỏ) cho `CHI_TIET_PHIEU_NHAP`, `MaVach`, `TenChiNhanh`.
- **Khối 4 (`SEM_*`):** Kiểm tra các quy tắc **xuyên bảng** mà 1 FK đơn không diễn tả nổi (`BIEN_DONG_KHO` khớp kho/hàng/số lượng chứng từ gốc, `LICH_SU_DIEM` khớp khách & công thức điểm `FLOOR(SoTienThanhToan/10000.0)`, `CHENH_LECH_CHUYEN_KHO` cân đối toán học, `TAI_KHOAN` vai trò–chi nhánh).
- **Khối 5 (`LEN(TRIM(...)) = 0`):** Tìm chuỗi rỗng hoặc toàn khoảng trắng do thiếu `CHECK`.

### 3. `03_hierarchy_cycles_temporal.sql`
- **A1–A4 (`DM_SELF_REF`, `DM_ORPHAN_PARENT`, CTE `Walk`):** Quét ngược từ mọi nút `MaDanhMuc` bằng chuỗi `PathIds` ngăn cách `/` để phát hiện **chu trình tách rời**; giới hạn `Depth < 150` + `OPTION (MAXRECURSION 200)` tránh lặp vô hạn.
- **A5 (`Tree`):** Đối chiếu `ReachableNodes` từ các gốc `NULL` với `TotalNodes` — nếu lệch, chắc chắn có nút mồ côi hoặc chu trình.
- **B1–B2 (`PCK_SELF_TRANSFER`, `TransferWalk`):** Phát hiện vòng lặp điều chuyển đang mở (`DANG_CHUYEN`/`CHO_XU_LY`) để cảnh báo bất thường vận hành (`INFO`).
- **C1–C5 (`sys.periods`, `FULL OUTER JOIN`, `FOR SYSTEM_TIME ALL`, `ROW_NUMBER`):** Kiểm tra cấu hình `temporal_type = 2`, đồng bộ 10 cột giữa bảng hiện hành và lịch sử, không có PK/FK/trigger trên bảng lịch sử, mốc `9999-12-31 23:59:59.9999999`, khoảng rỗng (`SysStartTime = SysEndTime`), trùng khóa–mốc, và **chồng lấp khoảng thời gian** (`a.SysStartTime < b.SysEndTime AND b.SysStartTime < a.SysEndTime`).

### 4. `04_edge_case_harness.sql`
- **Guard đầu file:** `IF DB_NAME() NOT LIKE N'RetailCore021[_]VanTest%' THROW 54000` — ngăn tuyệt đối chạy nhầm trên demo/production.
- **9 block `BEGIN TRY ... BEGIN TRAN ... ROLLBACK`:** Fault-injection chứng minh cả ràng buộc **chặn đúng** (`EC-02`) lẫn **lỗ hổng DDL được detector phát hiện** (`EC-01`, `EC-03`–`EC-09`).
- **Dọn dẹp `EC-09`:** Tắt tạm `SYSTEM_VERSIONING`, xóa dòng test trong `HANG_HOA_HISTORY` qua `sp_executesql` (tránh `Msg 13560`), bật lại `SYSTEM_VERSIONING` kèm `DATA_CONSISTENCY_CHECK = ON`.
- **`POST_CHECK_CLEAN`:** Xác nhận sau test không còn dữ liệu rác hay FK bị untrusted.

---

## Phần C. Câu hỏi phản biện khó từ giảng viên (và gợi ý trả lời ngắn gọn)

1. *"Em nói `04_edge_case_harness.sql` dùng `ALTER TABLE NOCHECK` rồi `ROLLBACK` — SQL Server có rollback được DDL không?"*  
   → Có. Trong SQL Server, hầu hết lệnh DDL (`ALTER TABLE`, `CREATE`, `DROP`...) đều transactional (khác Oracle/MySQL). `POST_CHECK_CLEAN` đã kiểm tra lại `is_disabled = 0 AND is_not_trusted = 0` trên cả 39 FK.
2. *"Nếu `EC-09` tạo dòng lịch sử có `SysStartTime = SysEndTime`, làm sao truy vấn `AS OF` thấy được bản trung gian `16000`?"*  
   → **Không thấy** bằng `FOR SYSTEM_TIME AS OF` (vì điều kiện `SysStartTime <= @t AND SysEndTime > @t` không bao giờ thỏa khi hai mốc bằng nhau). Chỉ `FOR SYSTEM_TIME ALL` hoặc truy vấn `HANG_HOA_HISTORY` trực tiếp (hoặc `NHAT_KY_HE_THONG` audit) mới thấy.
3. *"Giả sử có 1.000 danh mục xếp sâu 120 cấp hợp lệ không chu trình, `03_hierarchy_cycles_temporal.sql` báo gì?"*  
   → `A5` báo `WARN (Vuot gioi han do sau sp_WebLuuDanhSach)` vì `sp_WebLuuDanhSach` chặn cứng `@depth >= 100`.
4. *"Tại sao em không thêm `CHECK` chặn `MaChiNhanh IS NULL` cho `VT05` luôn trong nhánh này?"*  
   → Tuân thủ ràng buộc không sửa migration đã phát hành và không tự ý đổi schema 021 khi chưa được nhóm phê duyệt; hơn nữa `MaChiNhanh` phụ thuộc `MaVaiTro` vẫn OK trong 1 bảng bằng CHECK, nhưng phải kiểm thử tác động với toàn bộ test/UI trước khi phát hành migration `022`.
5. *"Script `02_integrity_orphan_duplicates.sql` dùng `CURSOR` — có ảnh hưởng hiệu năng không?"*  
   → `CURSOR` chỉ lặp **39 lần** (số FK), hoàn toàn không lặp theo dòng dữ liệu! Mỗi lần chạy 1 truy vấn `NOT EXISTS` tập hợp (set-based). Với DB kiểm tra offline đây là cách gọn, rõ và không cần hardcode 39 truy vấn lặp lại.
