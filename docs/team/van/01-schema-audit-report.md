# Báo cáo kiểm tra độc lập schema · Retail Core 021

**Phạm vi:** Issue #4 (`khvanng206` – Khánh Vân). Đối chiếu độc lập **5 nguồn**:
1. Catalog thực tế SQL Server triển khai đủ 19 migration (`001`–`010`, `013`–`021` + `WebComposeMigration`) trên CSDL cô lập `RetailCore021_VanTest` (`.\SQLEXPRESS01`, **SQL Server 2019 Express 15.0.2000.5**).
2. Migration SQL (`database/sqlserver/migrations/001_foundation.sql`, `src/Retail.Web/Data/Sql/021_loyalty_normalization.sql`, `ComposeDatabaseProvisioner.cs`).
3. EF Core (`src/Retail.Web/Data/RetailDbContext.cs` và `src/Retail.Web/Models/Entities/*.cs`).
4. Từ điển và tài liệu (`docs/report/k75/04-data-dictionary.csv`, `01-current-schema.md`, `Luoc-do-quan-he-021.md`, `ERD-021.md`, `AGENTS.md`).
5. Sơ đồ kỹ thuật (`docs/report/k75/DBeaver-021/00-Tong-the-021.erd`, `docs/report/k75/00-Tong-the-021.svg`).

> Không sửa migration đã phát hành, code ứng dụng, DB demo hay file của thành viên khác. Mọi sai lệch dưới đây được ghi nhận kèm bằng chứng để nhóm rà soát.

---

## 1. Kiểm kê số lượng tổng thể (PASS)

Bằng chứng: [evidence/01_schema_metadata_audit.txt](evidence/01_schema_metadata_audit.txt).

| Chỉ tiêu | Kỳ vọng 021 | Thực tế (`RetailCore021_VanTest`) | Kết luận |
|---|---:|---:|---|
| Bảng (`is_ms_shipped = 0`) | 24 | 24 | PASS (21 nghiệp vụ + 1 audit + 1 temporal history + 1 `WebComposeMigration`) |
| Cột (tổng 24 bảng) | 146 | 146 | PASS (ERD chứa 144 cột; bỏ `WebComposeMigration` 2 cột) |
| Primary Key (`sys.key_constraints`, `PK`) | 23 | 23 | PASS (`HANG_HOA_HISTORY` không có PK; ERD có 22 PK) |
| Foreign Key (`sys.foreign_keys`) | 39 | 39 | PASS (40 cột FK; duy nhất `FK_BDK_TONKHO` ghép 2 cột) |
| Unique Constraint (`UQ`) | 10 | 10 | PASS |
| Filtered Unique Index (`UX`) | 4 | 4 | PASS (`UX_BDK_BAN/CHUYEN/NHAP/XUAT`) |
| `CHECK` constraint | 37 | 37 | PASS (đã bỏ `CK_LSD_LOAI` ở 021) |
| `DEFAULT` constraint | 22 | 22 | PASS (đã bỏ DEFAULT cột `LoaiBienDong` ở 021) |
| Trigger DML | 2 | 2 | PASS (`trg_HoaDon_TichDiem`, `trg_HangHoa_Audit`) |
| Migration trong `WebComposeMigration` | 19 | 19 | PASS (`001`–`010`, `013`–`021`) |
| Cột `LICH_SU_DIEM.LoaiBienDong` | 0 | 0 | PASS (bỏ ở 021; `column_id` còn `1, 2, 3, 5, 6`) |
| FK / CHECK / Trigger / UX bị disabled hoặc untrusted | 0 | 0 | PASS |
| Hành động FK DELETE / UPDATE | `NO_ACTION` / `NO_ACTION` | 39/39 `NO_ACTION` | PASS |
| Collation trên toàn bộ 90 cột chuỗi | Thống nhất | `SQL_Latin1_General_CP1_CI_AS` (90/90) | PASS |

Đối chiếu **146 chữ ký cột** (`Kiểu`, `NULL`, `DEFAULT`, `IDENTITY`/`GENERATED`) giữa `04-data-dictionary.csv` và catalog thực tế: **0 sai lệch kiểu, độ dài, precision, scale, NULL, DEFAULT hoặc thuộc tính sinh tự động**. Đối chiếu **39 FK** (tên, bảng nguồn/đích, cột nguồn/đích): **0 sai lệch**.

---

## 2. Danh sách phát hiện và sai lệch thực tế (có bằng chứng)

| Mã | Mức | Nguồn sai lệch | Bằng chứng cụ thể | Tác động & Đề xuất cho nhóm |
|---|---|---|---|---|
| **F-01** | WARN | `04-data-dictionary.csv` vs `01-current-schema.md` / `Luoc-do-quan-he-021.md` vs Live DB | Tên PK của `WebComposeMigration` khác nhau ở 3 nơi: CSV ghi `PK__WebCompo__737584F73C15843A`, `01-current-schema.md` & `Luoc-do-quan-he-021.md` ghi `PK__WebCompo__737584F7A89DC7A7`, DB cô lập mới tạo `PK__WebCompo__737584F7091BF754`. Tương tự, **22/22 DEFAULT constraint** đều `is_system_named = 1` (`DF__*`). | Do DDL không đặt tên ràng buộc tường minh (`ComposeDatabaseProvisioner.cs` L86 và `001_foundation.sql`). Đề xuất ghi chú "(tên tự sinh theo DB)" trong CSV/báo cáo; không cần sửa migration đã phát hành. |
| **F-02** | WARN | `04-data-dictionary.csv` (mô tả cũ từ 020) | Dòng `BIEN_DONG_KHO.LoaiBienDong` vẫn ghi ý nghĩa: `"Loại hiệu ứng kho hoặc điểm theo bảng"`. Ở 021, bảng điểm `LICH_SU_DIEM` đã bỏ cột này. | Gây hiểu nhầm khi vấn đáp. Đề xuất nhóm cập nhật mô tả thành `"Loại biến động kho (NHAP_KHO, XUAT_KHO, XUAT_CHUYEN, NHAP_CHUYEN, XUAT_BAN)"`. |
| **F-03** | INFO | `04-data-dictionary.csv` (ví dụ gây nhầm) | Cả `KHO_HANG.MaKho` và `KHACH_HANG.MaKhachHang` đều dùng ví dụ `KH01`, trong khi seed thực tế `002_seed_master_data.sql` dùng `KH01`–`KH05` cho `KHO_HANG` và `KH0001`–`KH0500` cho `KHACH_HANG`. | Dễ nhầm tiền tố khi đọc từ điển. Đề xuất sửa ví dụ `KHACH_HANG.MaKhachHang` thành `KH0001`. |
| **F-04** | WARN | `RetailDbContext.cs` vs Live SQL 021 (`DEFAULT`) | EF Core **thiếu `.HasDefaultValue(...)`** cho **3/21** cột có DEFAULT trong phạm vi EF: `CHENH_LECH_CHUYEN_KHO.SoLuongThatThoat` (`((0))`), `KHACH_HANG.SoDiemHienCo` (`((0))`), `TON_KHO.SoLuongTon` (`((0))`). (Cộng thêm `WebComposeMigration.AppliedAt` nằm ngoài EF.) | Khi dùng `SaveChanges` thuần mà không qua thủ tục SQL, EF gửi `0` tường minh thay vì dựa vào DB default (thực tế app chủ yếu gọi SP nên rủi ro thấp, nhưng mô hình EF chưa phản ánh đầy đủ SQL). |
| **F-05** | INFO | `RetailDbContext.cs` vs Live SQL 021 (`CHECK`, Temporal, `DeleteBehavior`) | `RetailDbContext.cs` không khai báo `HasCheckConstraint` nào (**0/37 CHECK**); `HANG_HOA.SysStartTime`/`SysEndTime` là shadow properties (không có trên `HANG_HOA.cs`); `HANG_HOA_HISTORY` và `WebComposeMigration` không có entity class; một số FK dùng `DeleteBehavior.ClientSetNull` trong EF so với `NO ACTION` ở SQL. | Đặc trưng bình thường của DB-first scaffold + SP, nhưng cần lưu ý không thể suy diễn toàn bộ ràng buộc nghiệp vụ chỉ từ file C#. |
| **F-06** | WARN | `DBeaver-021/00-Tong-the-021.erd` vs Compose | File XML ghi `fq-name="MultiBranchRetailCore.dbo.*"` và `time="20261216100000"` (mốc 020), còn `ComposeDatabaseProvisioner.cs` tạo DB tên `MultiBranchRetailCore_Test`. | Phải ánh xạ lại `data-source id` và tên catalog khi mở bằng DBeaver (đã ghi chú trong `Kiem-tra-ERD-021.md`). |
| **F-07** | WARN | `AGENTS.md` (lệch phiên bản tài liệu) | `AGENTS.md` dòng 15 vẫn ghi `"Retail Core 020 hiện dùng SQL Server 2022 Developer"` dù nhánh `simplify/core-system` đã nâng lên **021**. | Tài liệu hướng dẫn chưa đồng bộ; đề xuất nhóm cập nhật (ngoài phạm vi `docs/team/van/`). |
| **F-08** | WARN | DDL `DANH_MUC` (`CK_DANHMUC_CHA`) | `CK_DANHMUC_CHA` chỉ chặn tự tham chiếu cấp 1 (`MaDanhMucCha <> MaDanhMuc`, kiểm chứng `EC-02` = lỗi 547). **Chu trình ≥ 2 cấp (`CYC1 -> CYC2 -> CYC1`) lọt qua DDL** nếu DML trực tiếp không đi qua `sp_WebLuuDanhSach` (kiểm chứng `EC-01`: CTE phát hiện 2 đường chu trình). | Chấp nhận được nếu mọi ghi dữ liệu đều đi qua `sp_WebLuuDanhSach` + `sp_getapplock`. Cần ghi rõ ranh giới DDL vs SP và kiểm tra định kỳ bằng script `03`. |
| **F-09** | WARN | DDL `TAI_KHOAN`, `CHI_NHANH`, chuỗi rỗng | Kiểm chứng thực tế (`04_edge_case_harness.sql`): `EC-04` cho phép `CHI_NHANH` không có `KHO_HANG` (1–0..1, khác lời văn `CBR-02` 1–1); `EC-05` cho phép `VT05` có `MaChiNhanh IS NULL`; `EC-06` cho phép `TenChiNhanh = '   '` và `SoDienThoai = '   '` (chỉ `LyDoXuat` và `LyDoChenhLech` có `LEN(TRIM(...)) > 0`). | Các quy tắc này hiện phụ thuộc tầng thủ tục/ứng dụng. Cần đề xuất nếu nhóm muốn siết CHECK ở phiên bản sau (không tự sửa 021). |
| **F-10** | WARN | Đề xuất `CBR-18` vs `CK_TT_PHUONGTHUC` | `CBR-18` diễn đạt `"tổng tiền dương"`, nhưng `CK_TT_PHUONGTHUC` và `BR-26` (DEC-41) cho phép `SoTienThanhToan = 0 AND PhuongThucThanhToan IS NULL` (kiểm chứng `EC-07`). | Sai khác diễn đạt giữa bản đề xuất `17-core-business-rules-proposal.md` và DDL. Đề xuất nhóm đồng bộ wording `CBR-18` với `DEC-41`. |
| **F-11** | INFO | Bất đối xứng `UNIQUE` ở `CHI_TIET_PHIEU_NHAP` | `CHI_TIET_HOA_DON`, `CHI_TIET_PHIEU_XUAT`, `CHI_TIET_CHUYEN_KHO` đều có `UQ` ghép `(MaPhieu*, MaHangHoa)`. Riêng `CHI_TIET_PHIEU_NHAP` không có `UQ` này (kiểm chứng `EC-08`: chèn 2 dòng cùng hàng khác giá nhập thành công). | Hợp lý về nghiệp vụ (một phiếu nhập có thể gồm nhiều lô giá vốn khác nhau), nhưng cần lưu ý khi phân tích khóa thay thế. |
| **F-12** | INFO | `HANG_HOA.MaVach` trong seed | Script `02_integrity_orphan_duplicates.sql` phát hiện **100/100 mặt hàng** trong `002_seed_master_data.sql` đều có `MaVach IS NULL`. | Không thể dùng dữ liệu mẫu để kiểm chứng tra cứu mã vạch hay giả định `MaVach` là khóa ứng viên. |
| **F-13** | INFO | Ràng buộc ngữ nghĩa liên bảng ở `BIEN_DONG_KHO`, `LICH_SU_DIEM`, `CHENH_LECH_CHUYEN_KHO` | `FK_BDK_TONKHO` chỉ đảm bảo `(MaKho, MaHangHoa)` có trong `TON_KHO`, không kiểm chéo khớp với kho/hàng của chứng từ nguồn; `UQ_LICH_SU_DIEM_MaHoaDon` không chặn sai `MaKhachHang` so với `HOA_DON`; `CHENH_LECH_CHUYEN_KHO` không có CHECK liên bảng với `SoLuongThucGui`. | Đã bổ sung truy vấn kiểm tra liên bảng trong `02_integrity_orphan_duplicates.sql` (`SEM_BDK_*`, `SEM_LSD_KH_MISM`, `SEM_CLCK_MATH`). |

---

## 3. Khoảng trống trong `scripts/demo/validate.sql` đã được lấp đầy

`src/Retail.Web/scripts/demo/validate.sql` bị khóa chỉ chạy trên `RetailCore_WebSmoke_DemoDT02*` và tập trung đối soát nghiệp vụ demo. Bộ 4 script mới tại `database/sqlserver/tests/van/` bổ sung các mảng còn thiếu:
- `01_schema_metadata_audit.sql`: đối chiếu KPI, 24 bảng, `column_id` gap, 4 loại khóa ghép/lọc, disabled/untrusted, ràng buộc tự sinh, collation.
- `02_integrity_orphan_duplicates.sql`: quét động **mồ côi trên cả 39 FK**, trùng lặp **15 khóa/UX**, chuỗi rỗng, và **10 kiểm tra ngữ nghĩa liên bảng**.
- `03_hierarchy_cycles_temporal.sql`: chu trình đa cấp `DANH_MUC` (khởi phát từ mọi nút), vòng lặp phiếu chuyển đang mở, và **5 nhóm kiểm tra Temporal** (`HANG_HOA` / `HANG_HOA_HISTORY`).
- `04_edge_case_harness.sql`: kiểm thử 9 trường hợp biên (fault-injection + rollback) để chứng minh các detector bắt đúng lỗi.

## 4. Nội dung chưa kiểm tra / Ngoài phạm vi

- Chưa chạy trên **SQL Server 2022 Developer** vì máy cục bộ chỉ có **SQL Server 2019 Express (`15.0.2000.5`)**. Các cú pháp sử dụng đều tương thích cả 2019 và 2022; không tuyên bố kết quả thuộc SQL Server 2022.
- Không chạy lại `http-smoke.ps1` (20/20) hay `Retail.SqlTests` Testcontainers (28/28) do đã có minh chứng hợp lệ tại `docs/report/k75/evidence/integration-021.txt`.
