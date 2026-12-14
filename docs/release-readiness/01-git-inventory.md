# Kiểm kê Git ngày 15/12/2026

PASS · git ls-remote origin xác nhận nhánh simplify/core-system trùng HEAD a614c50c0b49a4de1630f8d0004ee097d1176eba. main tại 5f8e5985fde5de1ca7004481f713b302f0cca03d cũng là merge-base. git rev-list --left-right --count origin/main...HEAD trả 0 và 106. Hiện không có commit riêng ở main để gây xung đột ba chiều. Kiểm tra lại trước PR.

Origin là [multi-branch-retail-management](https://github.com/leluong1611/multi-branch-retail-management). Remote backup là multi-branch-retail-management-full, không sử dụng. Diff đầu kỳ có 31 dòng thêm và 31 dòng bỏ tại 002_seed_master_data.sql. Đợt đồng bộ bổ sung README gốc và AGENTS.md. Web và 013 chưa được theo dõi trên nhánh này. git diff riêng lẻ không hiển thị các tệp mới.

| Mốc | Tracked | Untracked | Ignored |
|---|---:|---:|---:|
| Trước chuẩn hóa |146|544|4029|
| Sau chuẩn hóa, trước build |146|204|4379|

Đối chiếu từ gốc bằng git ls-files -c, git ls-files -o --exclude-standard và git ls-files -oi --exclude-standard. Danh sách từng tệp lưu riêng dưới src/Retail.Web/.retail-local/release/ với tiền tố initial-, new- và final-. Số ignored biến động theo log. manifest.sha256 ghi từng đường dẫn và mã băm của 350 tệp. [Kế hoạch](04-commit-plan.md) liệt kê phần chênh với origin.

Bộ nguồn giữ cả nền SQL Server, stored procedure, function, view, trigger, security, migration web, dữ liệu mẫu và demo, benchmark 009/011, đồng thời 012, Testcontainers, Docker, thiết kế và nghiệp vụ. Tài liệu PostgreSQL cũ được giữ nguyên. Kết quả nghiệm thu tóm tắt trong 03 và docs/demo của web. Hồ sơ final-review cũ gồm 08-git-readiness.md đã được đối chiếu tại máy và lưu riêng cùng ảnh, log, ZIP và backup.
