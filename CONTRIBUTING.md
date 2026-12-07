# Quy định làm việc nhóm

- Đọc SRS v1.0 trước khi làm. Nhận việc trên Project board, cập nhật trạng thái khi bắt đầu và hoàn thành.
- Mỗi thành viên tạo nhánh riêng từ main sau khi tài liệu được review; đặt tên docs/, feature/, fix/ kèm nội dung công việc.
- Commit nhỏ, ghi rõ nội dung. Không đẩy mật khẩu, .env, dữ liệu cá nhân thật hoặc file sinh tự động không cần thiết.
- Mở Pull Request, ghi việc đã làm, cách kiểm tra và issue liên quan. Ít nhất một thành viên khác review trước khi merge. Không tự merge PR #8.
- Nếu cần đổi nghiệp vụ, ghi đề xuất và cập nhật nhật ký quyết định cùng các tài liệu liên quan sau khi nhóm thống nhất.
- ERD và chứng minh chuẩn hóa do nhóm tự làm. Ghi rõ phần sử dụng AI trong phụ lục báo cáo.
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
