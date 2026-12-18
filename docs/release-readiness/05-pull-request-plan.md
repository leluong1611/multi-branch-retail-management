# Kế hoạch PR và gắn phiên bản

> Tài liệu Core hiện hành · [ERD Retail Core](../design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

NOT RUN · Chưa tạo PR, merge hay tag. Đề xuất tiêu đề “Retail Core SQL Server 020 · ứng dụng, kiểm thử và hướng dẫn tái tạo”, từ simplify/core-system vào main trên origin.

1. Xác nhận phạm vi với sinh viên. Đối chiếu docs/requirements/SRS-v1.0.md, [Use Case SRS v1.0](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/08-use-case-list.md) và 16-core-scope-proposal.md về UC-05/06 (audit và phục hồi), UC-13/14/25/27 (đề xuất bỏ), lô và hạn dùng. AGENTS.md đã cập nhật SQL Server 2022 và giữ lịch sử PostgreSQL. Giữ nguyên đặc tả đã chốt.
2. Kế hoạch 04 đã được duyệt cho sáu commit và push nhánh. Sau khi được phép, kiểm tra từng diff staged, quét bí mật, tạo commit theo tác giả thực tế. Kiểm tra lại hai SHA trên origin và merge-base. Nếu nhánh thay đổi, dừng để rà diff và thống nhất cách xử lý, không force push hoặc viết lại lịch sử.
3. Chỉ push nhánh và mở PR khi được phép. Ghi rõ 106 commit có sẵn, thay đổi 002 cho cài mới, rủi ro database cũ đã ghi lịch sử 002, và kết quả 03. Không tự chạy lại 002 trên dữ liệu đang dùng.
4. Reviewer kiểm tra quyền theo chi nhánh, thay đổi SQL 013–020, script demo, ignore và cấu hình. Clone đúng SHA đã push vào thư mục khác trên máy sạch, dùng cổng và project trống. Chạy lại quy trình README, đối chiếu kết quả và kiểm tra backup/restore riêng trước khi duyệt.
5. Chờ duyệt merge. Đề xuất merge commit để bảo toàn đóng góp. Kiểm tra lại main và chờ duyệt tag chú thích dt02-v1.0.0 tại SHA đã nghiệm thu. Nếu có lỗi, giữ nguyên volume, chuyển lại phiên bản tương thích và lập PR sửa hoặc revert được duyệt. Không hạ schema trực tiếp trên dữ liệu demo.
