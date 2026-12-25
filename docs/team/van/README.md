# Hồ sơ Issue #4 – Khánh Vân (`khvanng206`)

Phạm vi làm việc: `docs/team/van/` và `database/sqlserver/tests/van/`.  
Phiên bản đối chiếu: **Retail Core 021** (nền nhánh `simplify/core-system`, không sử dụng nhánh cũ `issue-4-database-design`).

## Danh mục tài liệu & script

| Tệp | Nội dung | Trạng thái |
|---|---|---|
| [01-schema-audit-report.md](01-schema-audit-report.md) | Kiểm tra độc lập 5 nguồn (Live SQL, migration, EF Core, CSV/MD, ERD) — ghi nhận 13 phát hiện `F-01`..`F-13` | PASS |
| [02-normalization-review-and-guide.md](02-normalization-review-and-guide.md) | Rà soát chuẩn hóa, rủi ro dư thừa, phân tích `HANG_HOA`/`TON_KHO`/`CHI_TIET_HOA_DON` & phiếu tự chứng minh 3NF | PARTIAL (chờ bài tự làm SV) |
| [03-erd-audit-and-conceptual-guide.md](03-erd-audit-and-conceptual-guide.md) | Đánh giá ERD kỹ thuật 021, phân tích lực lượng & hướng dẫn tự vẽ ERD khái niệm ≥ 10 thực thể | PARTIAL (chờ SV tự vẽ `.drawio`) |
| [04-test-report.md](04-test-report.md) | Báo cáo kiểm thử SQL trên DB cô lập `RetailCore021_VanTest` (SQL Server 2019 Express `15.0.2000.5`) | PASS |
| [05-interview-qa-and-sql-guide.md](05-interview-qa-and-sql-guide.md) | 20 câu hỏi vấn đáp mới, giải thích từng khối SQL mới, 5 câu hỏi phản biện | PASS |
| `evidence/*.txt` | Đầu ra thực tế nguyên văn của 4 script SQL | PASS |
| `../../../database/sqlserver/tests/van/01_schema_metadata_audit.sql` | Kiểm tra metadata 24 bảng, 146 cột, 23 PK, 39 FK, khóa ghép, disabled/untrusted, collation | PASS |
| `../../../database/sqlserver/tests/van/02_integrity_orphan_duplicates.sql` | Quét mồ côi 39 FK, trùng lặp 15 khóa/UX, chuỗi rỗng, 10 kiểm tra ngữ nghĩa liên bảng | PASS |
| `../../../database/sqlserver/tests/van/03_hierarchy_cycles_temporal.sql` | Phân cấp & chu trình đa cấp `DANH_MUC`, vòng lặp chuyển kho, 5 nhóm kiểm tra Temporal | PASS |
| `../../../database/sqlserver/tests/van/04_edge_case_harness.sql` | 9 ca kiểm thử trường hợp biên (fault-injection + rollback + `POST_CHECK_CLEAN`) | PASS 9/9 |

## Quy trình Git & Pull Request

Nhánh làm việc: `feature/van-database-design` (tạo từ `origin/simplify/core-system`, **không** sử dụng nhánh cũ `issue-4-database-design`). Danh tính commit: `khvanng206 <khvanng206@gmail.com>`.

```powershell
# 1. Cài đặt (đã thực hiện bằng winget: Git 2.56.1, gh 2.108.0)
# 2. Xác thực GitHub CLI
gh auth login --hostname github.com --git-protocol https --web

# 3. Các lệnh push & mở PR (sau khi kiểm tra git diff và secrets)
git clone https://github.com/leluong1611/multi-branch-retail-management.git
cd multi-branch-retail-management
git fetch origin
git switch -c feature/van-database-design origin/simplify/core-system

# 4. Sao chép deliverables vào đúng 2 thư mục phạm vi
Copy-Item -Recurse -Force "C:\Users\LAPTOP\van-issue4-deliverables\docs\team\van" "docs\team\"
Copy-Item -Recurse -Force "C:\Users\LAPTOP\van-issue4-deliverables\database\sqlserver\tests\van" "database\sqlserver\tests\"

# 5. Commit tách riêng từng nhiệm vụ có giá trị thực tế
git add docs/team/van/01-schema-audit-report.md docs/team/van/README.md
git commit -m "docs(van): add independent Core 021 schema audit report"

git add database/sqlserver/tests/van/
git commit -m "test(van): add read-only schema, orphan, cycle, temporal SQL checks and edge-case harness"

git add docs/team/van/04-test-report.md docs/team/van/evidence/
git commit -m "test(van): record isolated SQL Server 2019 verification evidence"

git add docs/team/van/02-normalization-review-and-guide.md
git commit -m "docs(van): add normalization review and 3NF self-proof guide"

git add docs/team/van/03-erd-audit-and-conceptual-guide.md
git commit -m "docs(van): add ERD technical audit and conceptual ERD guide"

git add docs/team/van/05-interview-qa-and-sql-guide.md
git commit -m "docs(van): add 20 interview Q&A, SQL walkthrough and counter-questions"

# 6. Kiểm tra diff và secrets trước khi push
git diff --stat origin/simplify/core-system
git push -u origin feature/van-database-design

# 7. Mở Pull Request vào simplify/core-system (không tự merge, không đóng Issue)
gh pr create --base simplify/core-system --head feature/van-database-design `
  --title "Van: Independent Core 021 schema audit, SQL checks & guides (Refs #4)" `
  --body "Refs #4. Bo sung kiem tra doc lap 5 nguon (F-01..F-13), 4 script SQL (01-04), minh chung test tren DB co lap RetailCore021_VanTest (SQL Server 2019 Express 15.0.2000.5), huong dan 3NF/ERD va 20 cau van dap. Khong sua migration, code ung dung, DB demo hoac file thanh vien khac."
```
