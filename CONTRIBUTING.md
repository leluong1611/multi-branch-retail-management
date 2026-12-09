# Quy định làm việc của dự án

- Đọc SRS v1.0 trước khi làm. Nhận việc trên Project board, cập nhật trạng thái khi bắt đầu và hoàn thành.
- Sinh viên tạo nhánh từ `main` sau khi tài liệu được review. Đặt tên `docs/`, `feature/`, `fix/` kèm nội dung công việc.
- Commit nhỏ, ghi rõ nội dung. Không đẩy mật khẩu, .env, dữ liệu cá nhân thật hoặc file sinh tự động không cần thiết.
- Mở Pull Request, ghi việc đã làm, cách kiểm tra và issue liên quan. Cần ít nhất một người khác review trước khi merge theo yêu cầu của giảng viên. Hiện một sinh viên thực hiện toàn bộ năm nhóm công việc và chưa có người review. Để trạng thái review ở mức chưa hoàn thành. Không tự merge PR #8.
- Nếu cần đổi nghiệp vụ, ghi đề xuất và cập nhật nhật ký quyết định cùng các tài liệu liên quan sau khi thay đổi được thống nhất.
- ERD và chứng minh chuẩn hóa do sinh viên tự làm. Ghi rõ phần sử dụng AI trong phụ lục báo cáo.
- Không ghi kiểm thử đạt nếu chưa chạy; lưu bằng chứng thực tế. Dữ liệu mẫu phải giả lập.

## Lệnh Git cơ bản

```bash
git switch main
git pull
git switch -c feature/ten-cong-viec
git add .
git commit -m "feat: mo ta cong viec"
git push -u origin feature/ten-cong-viec
```

Kiểm tra git status trước khi commit. Không dùng force push lên nhánh chung.
