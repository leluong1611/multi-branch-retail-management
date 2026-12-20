# Kiểm tra tám chương · Retail Core 021

Nguồn đối chiếu là slide K75 trang in 10–13, 16–17 và 20. Số trang BC tính từ trang đầu [báo cáo chính](Retail-Core-DT02.pdf). UC là [phụ lục riêng](Phu-luc-Use-Case-021.pdf), không cộng vào số trang BC. PASS chỉ xác nhận có nội dung và minh chứng tương ứng. FAIL chỉ phần chưa có căn cứ để công nhận. Không suy ra điểm số hoặc phê duyệt của giảng viên.

| Chương | Yêu cầu | Minh chứng trực tiếp | Trang | Kết quả |
|---|---|---|---|---|
| 1 | Bài toán, phạm vi, lý do chọn công nghệ | Bán đơn vị cuối, giá quá khứ, phân quyền, lựa chọn SQL Server và EF | BC 2–3 | PASS |
| 2 | Tối thiểu 3 tác nhân | 5 vai trò, trách nhiệm và ma trận quyền | BC 3, UC 1–2 | PASS |
| 2 | Sơ đồ tổng thể và phân hệ | Hình 2.1 và bản lớn, 14 sơ đồ phân hệ | BC 3, UC 3–17 | PASS |
| 2 | Tối thiểu 15 Use Case | 18 mã CORE và ánh xạ sang các UC nguồn. Phân biệt mã Core và SRS | BC 4–5, UC 1 | PASS |
| 2 | Đặc tả và truy vết theo yêu cầu bổ sung | Mỗi ca có tác nhân, điều kiện, luồng chính, ngoại lệ, kết quả, controller và minh chứng của ca hoặc nhóm ca | BC 4–5, UC 18–23 và 24–41 | PASS |
| 2 | Tối thiểu 10 quy tắc đánh mã | 24 CBR dự thảo (DRAFT) có căn cứ BR hoặc FR. Đối chiếu [BR nguồn](../../requirements/10-business-rules.md) | BC 6–8, UC 24–41 | PASS |
| 3 | Lược đồ, lực lượng, phương án loại và lý do lưu số dư | 23 bảng ERD, 24 bảng vật lý, bốn dạng quan hệ, đối chiếu FD và đánh đổi | BC 9–23 | PASS |
| 3 | ERD do sinh viên tự thiết kế | Có sơ đồ kỹ thuật dựng từ metadata. Chưa xác nhận bản gốc cá nhân | BC 9, 23, 50 | FAIL |
| 3 | Mọi bảng đạt 3NF, tự chứng minh FD tối thiểu 3 bảng | Có ma trận rà soát và phiếu tự làm. Thiếu lập luận cá nhân và kết luận toàn bộ | BC 12–23 | FAIL |
| 4 | Ràng buộc, view, thủ tục, hàm, trigger, quyền | Cơ chế toàn vẹn, 3 view, 21 SP, 20 hàm, 2 trigger, 3 role SQL | BC 24–25 | PASS |
| 5 | Truy vấn, chỉ mục, kế hoạch trước và sau | Q01–20, 5 chỉ mục, 3 phép đo, 24 plan trong thư mục evidence | BC 26–29 | PASS |
| 6 | Tái hiện lỗi, nguyên nhân, cách sửa, kết quả | Mô phỏng ghi đè, hai giao dịch xuất thực, rollback và phục hồi | BC 30–31 | PASS |
| 7 | Kiến trúc, ORM, ứng dụng và kiểm thử | Luồng MVC–EF–SQL, 6 nghiệp vụ, Swagger, HTTP 20/20 và Testcontainers 28/28 | BC 32–33 | PASS |
| 7 | Yêu cầu riêng DT02 | Xuất đơn vị cuối và tra giá AS OF. Dẫn chiếu hai tình huống ở chương 6 | BC 30–31, 33 | PASS |
| 8 | Kết quả, hạn chế, hướng mở rộng | Kết luận có giới hạn và phương án theo dõi lô, FEFO chưa triển khai | BC 34 | PASS |
| Chung | 30–50 trang, phụ lục từ điển và phân công | 50 trang A4. Từ điển 146 cột, bảng phân công một người, khai báo AI dự thảo | BC 35–50 | PASS |
| Chung | Thông tin cá nhân và xác nhận học thuật | Trường thông tin còn trống, chưa có xác nhận của sinh viên và giảng viên | BC 1, 50 | FAIL |

## Thay đổi sau khi đọc PDF

Bản trước đã có 5 tác nhân, danh mục 18 CORE và 24 CBR. Thiếu hình tổng thể trong thân bài và bảng nối đủ 18 ca tới chức năng. Tài liệu [Use Case nguồn](../../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf) tự ghi là đặc tả tóm tắt ở trang 18–23. Phụ lục tái sử dụng toàn bộ 23 trang và thêm 18 trang đối chiếu phiên bản 021, mỗi CORE số n ở trang 23 + n. Đây là tài liệu diễn giải theo bản thực hiện, chưa phải thay đổi SRS được phê duyệt.

Đặt hai PDF cùng thư mục. Nếu trình đọc chặn liên kết tệp cục bộ, mở phụ lục theo số trang in ở BC 4–5. Minh chứng trong [nhật ký 021](evidence/integration-021.txt) bao gồm một số luồng gộp, không xác nhận mọi ngoại lệ. Video, ZIP và các mốc Git trước đó chưa được cập nhật trong đợt rà soát PDF này.
