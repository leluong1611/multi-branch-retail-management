> Mốc trước 021. Xem [nâng cấp](Migration-021.md) và [lược đồ hiện hành](Luoc-do-quan-he-021.md).

# Chờ duyệt phát hành

Nền e21b47f, nhánh simplify/core-system. Chưa stage, commit, push, merge hoặc tạo tag. Chỉ đưa tệp được duyệt vào index. Không đưa ZIP, checksum bên ngoài, .retail-local, credentials, file build, backup hay thư mục cục bộ dư thừa.

1. **fix(sql): separate same-name branches in Q04 revenue totals** — database/sqlserver/migrations/008_business_queries.sql và ba tệp Q04-* trong docs/report/k75. Chỉ sửa truy vấn phân tích độc lập.
2. **test(dt02): document concurrent outbound and audited SQL evidence** — outbound.py, outbound.txt, 5121.txt và evidence/ của hồ sơ K75. Phân biệt log kế thừa và ca mới.
3. **docs(dt02): reconcile Core 020 with K75 and prepare defense** — README.md, PROGRESS.md, docs/report/chapter-01.md, chapter-02.md và các tệp K75 còn lại. Rà riêng các .erd tái dựng trước khi công bố. Không ghi nhận chúng là bản gốc sinh viên.
4. Ba tài liệu 00/03/06 trong docs/release-readiness đã thay đổi từ trước. Rà, duyệt riêng nếu muốn đồng bộ bằng chứng cũ trong ZIP lên GitHub. Thư mục docs/academic-review và docs/design/erd-core nguyên bản không stage toàn bộ.

Sau phê duyệt, đối chiếu remote và Git diff đã stage, rà bí mật, push thường nhánh tính năng. Xác minh đúng PR đang mở trước khi mời ít nhất một người khác review. Giải quyết phản hồi, kiểm tra hồ sơ tự làm, xác nhận bản nộp. Merge và tag cần phê duyệt riêng. Chỉ tạo annotated tag final trên SHA đã duyệt sau khi kiểm tra tag chưa tồn tại cục bộ lẫn remote. Không di chuyển tag cũ. Không tự dùng tài khoản hoặc chữ ký của người khác.
