# Checklist phát hành

| Hạng mục | Kết quả | Đối chiếu |
|---|---|---|
| Git và xung đột hiện tại | PASS | 01, main là merge-base |
| Cấu hình mẫu, ignore và bí mật | PASS | 02, chỉ tập dự kiến commit |
| README, SQL, Docker, script demo và bộ test | PASS | Có trong tập 350 tệp |
| Cài mới, seed nền, kết nối, đăng nhập và smoke | PASS | 03 |
| Testcontainers | PASS | 28 đạt, 0 lỗi, 0 bỏ qua, 13 giây thực thi theo clean.trx và dotnet test, gồm bán đồng thời |
| Seed lại demo, phục hồi, benchmark lớn và chạy lại nghiệm thu cũ | NOT RUN | Ngoài đợt này |
| Duyệt đồng bộ nhánh | PASS | Sáu nhóm và PR nháp có điều kiện |
| Clone GitHub đúng SHA, merge và tag | NOT RUN | Sau phê duyệt tương ứng |

Trước khi chốt, kiểm tra git status, diff staged, các nhánh trên origin và kết quả quét lần cuối. Không đưa log, thông tin đăng nhập, backup hay volume vào hồ sơ Git.
