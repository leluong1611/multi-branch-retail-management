# Báo cáo kiểm thử SQL độc lập · Retail Core 021

**Người thực hiện:** Khánh Vân (`khvanng206`) – Issue #4.  
**Môi trường thực tế:** `DESKTOP-Q8PACFL\SQLEXPRESS01` — **Microsoft SQL Server 2019 (RTM) - 15.0.2000.5 Express Edition (64-bit)**.  
**CSDL thử nghiệm cô lập:** `RetailCore021_VanTest` (tạo mới hoàn toàn từ 19 migration `001`–`010`, `013`–`021` + `WebComposeMigration`; không đụng bất kỳ DB demo nào).

> **Lưu ý trung thực môi trường:** Máy cục bộ chỉ cài SQL Server 2019 Express (`MajorVersion = 15`), **không phải** SQL Server 2022 Developer (`MajorVersion = 16`). Mọi script đã dùng đều tương thích cả hai phiên bản. Không gán kết quả này cho SQL Server 2022.

---

## 1. Tổng hợp kết quả chạy thực tế

| Script | Mục tiêu | Kết quả | Minh chứng |
|---|---|---|---|
| `01_schema_metadata_audit.sql` | Đối chiếu KPI, 24 bảng, 146 cột, 23 PK, 39 FK (1 ghép), 10 UQ, 4 UX lọc, 37 CHECK, 22 DEFAULT, 19 migration, `column_id` gap, disabled/untrusted, ràng buộc tự sinh, collation | **PASS** (13/13 KPI, 24/24 bảng, 0 disabled/untrusted; 1 `WARN` đúng thiết kế: `MajorVersion = 15`) | [evidence/01_schema_metadata_audit.txt](evidence/01_schema_metadata_audit.txt) |
| `02_integrity_orphan_duplicates.sql` | Quét động dữ liệu mồ côi trên **39 FK**, trùng lặp **15 khóa/UX**, **10 kiểm tra ngữ nghĩa liên bảng**, chuỗi rỗng, quan sát `MaVach`/`CTPN`/`TenChiNhanh` | **PASS** (0 `ERROR`, 0 `WARN`; 1 `INFO` đáng chú ý: `INFO_HH_MAVACH_NULL = 100/100`) | [evidence/02_integrity_orphan_duplicates.txt](evidence/02_integrity_orphan_duplicates.txt) |
| `03_hierarchy_cycles_temporal.sql` | Phân cấp & chu trình đa cấp `DANH_MUC`, vòng lặp phiếu chuyển mở, 5 nhóm kiểm tra Temporal `HANG_HOA` / `HANG_HOA_HISTORY` | **PASS** (0 chu trình, 10/10 node đạt độ sâu max 1, `TEMP_CONFIG`/`COL_PARITY`/`HIST_CONSTRAINTS`/`OPEN_END`/`INVALID_RANGE`/`OVERLAP` đều `PASS`) | [evidence/03_hierarchy_cycles_temporal.txt](evidence/03_hierarchy_cycles_temporal.txt) |
| `04_edge_case_harness.sql` | 9 ca kiểm thử trường hợp biên (fault-injection + rollback + xác nhận sạch sau test) | **PASS 9/9** + `POST_CHECK_CLEAN = PASS` | [evidence/04_edge_case_harness.txt](evidence/04_edge_case_harness.txt) |

---

## 2. Chi tiết 9 trường hợp biên (`04_edge_case_harness.sql`)

| Mã | Kịch bản kiểm thử | Kỳ vọng | Thực tế | Trạng thái |
|---|---|---|---|---|
| `EC-01` | Chèn chu trình 2 cấp `CYC1 → CYC2 → CYC1` trực tiếp qua DML | `Cycles >= 2` | `Cycles = 2` | PASS |
| `EC-02` | Chèn `DANH_MUC` tự trỏ `SELF1 → SELF1` | `Error 547` | `Error 547` | PASS |
| `EC-03` | `NOCHECK CONSTRAINT FK_KHO_CHINHANH` + chèn kho mồ côi | `untrusted=1, orph=1` | `untrusted=1, orph=1` | PASS |
| `EC-04` | Chèn `CHI_NHANH` không có `KHO_HANG` | `noKho = 1` | `noKho = 1` | PASS |
| `EC-05` | Chèn `TAI_KHOAN` vai trò `VT05` có `MaChiNhanh IS NULL` | `badRole = 1` | `badRole = 1` | PASS |
| `EC-06` | Chèn `TenChiNhanh = '   '`, `SoDienThoai = '   '` | `blankCnt = 1` | `blankCnt = 1` | PASS |
| `EC-07` | Chèn `THANH_TOAN` `SoTienThanhToan = 0`, `PhuongThuc = NULL` | `zeroPay = 1` | `zeroPay = 1` | PASS |
| `EC-08` | Chèn 2 dòng `CHI_TIET_PHIEU_NHAP` trùng `(MaPhieuNhap, MaHangHoa)` khác giá | `dupLines = 2` | `dupLines = 2` | PASS |
| `EC-09` | 2 lệnh `UPDATE` giá `HANG_HOA` trong **cùng 1 transaction** | `hist>=2, zeroLen>=1` | `hist=2, zeroLen=1` | PASS |
| `POST` | Xác nhận không còn dữ liệu thử & không có FK disabled/untrusted | `PASS` (`10`, `100`, `0`) | `PASS` (`10`, `100`, `0`) | PASS |

---

## 3. Lỗi gặp phải ở lần chạy đầu & cách khắc phục

1. **`01_schema_metadata_audit.sql` — `Msg 451` (lỗi collation conflict):** Khi `UNION ALL` cột `definition` (`sys.check_constraints`) với literal chuỗi trong `sys.foreign_keys`, hai cột khác collation (`SQL_Latin1_General_CP1_CI_AS` vs `Latin1_General_CI_AS_KS_WS`).  
   → *Khắc phục:* Ép `CONVERT(nvarchar(max), ...) COLLATE DATABASE_DEFAULT` ở cả 4 nhánh `UNION ALL`, chạy lại PASS.
2. **`04_edge_case_harness.sql` — `Msg 13560` (compile-time check Temporal):** Câu `DELETE FROM dbo.HANG_HOA_HISTORY` nằm cùng batch với `ALTER TABLE ... SET (SYSTEM_VERSIONING = OFF)` nên SQL Server từ chối lúc biên dịch.  
   → *Khắc phục:* Tách lệnh xóa qua `EXEC sys.sp_executesql` (tự biên dịch sau khi đã tắt versioning), rồi bật lại với `DATA_CONSISTENCY_CHECK = ON`, chạy lại PASS 9/9.

---

## 4. Các kiểm thử `NOT RUN` (tránh chạy lại vô ích hoặc thiếu môi trường)

| Hạng mục | Trạng thái | Lý do |
|---|---|---|
| `http-smoke.ps1` (20/20 HTTP) | **NOT RUN (dùng lại minh chứng)** | Đã PASS trên Core 021 cổng 5122 tại `docs/report/k75/evidence/integration-021.txt` |
| `Retail.SqlTests` Testcontainers (28/28) | **NOT RUN (dùng lại minh chứng)** | Đã PASS trên Core 021 (`DT021.trx`) tại `docs/report/k75/evidence/integration-021.txt` |
| Benchmark Q04 / Index / Concurrency `012` | **NOT RUN** | Thuộc phạm vi Issue #5/#6, đã có minh chứng trong `docs/report/k75/evidence/` |
| Chạy lại trên SQL Server 2022 Developer | **NOT RUN** | Máy cục bộ không có SQL Server 2022 hay Docker đang cấu hình |
| Kiểm tra schema trên DB demo | **NOT RUN (theo ràng buộc)** | Ràng buộc nghiêm ngặt: không chạm DB demo |
