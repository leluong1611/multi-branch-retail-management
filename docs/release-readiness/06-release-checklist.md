# Checklist phát hành

| Hạng mục | Kết quả | Đối chiếu |
|---|---|---|
| Git và xung đột hiện tại | PASS | 01, main là merge-base |
| Cấu hình mẫu, ignore và bí mật | PASS | 02, chỉ tập dự kiến commit |
| README, SQL, Docker, script demo và bộ test | PASS | Có trong tập 350 tệp |
| Cài mới, seed nền, kết nối, đăng nhập và smoke | PASS | 03 |
| Testcontainers | PASS | 28 đạt, 0 lỗi, 0 bỏ qua, cả clean.trx của bản local và Docker5121.trx của clone |
| Seed lại demo, phục hồi, benchmark lớn và chạy lại nghiệm thu cũ | NOT RUN | Ngoài đợt này |
| Duyệt đồng bộ nhánh | PASS | Sáu nhóm và PR nháp có điều kiện |
| Clone 12348b8, Docker Compose và HTTP | PASS | 18 migration, 20 mục HTTP trên 5121 |
| Khôi phục 5114 và 5116 | PASS | SQL và web healthy, 5/5 chỉ số demo khớp |
| PR #9 | PASS | Đã cập nhật kết quả và giữ trạng thái nháp |
| Merge và tag | NOT RUN | Chưa phê duyệt |

Trước khi chốt, kiểm tra git status, diff staged, các nhánh trên origin và kết quả quét lần cuối. Không đưa log, thông tin đăng nhập, backup hay volume vào hồ sơ Git.
