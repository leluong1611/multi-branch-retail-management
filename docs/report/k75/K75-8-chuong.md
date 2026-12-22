# Đối chiếu tám chương với K75 · Retail Core 021

Nguồn là slide hướng dẫn K75, trang in 10–13, 16–17 và 20. Các số bên dưới tính từ bìa [PDF chính](Retail-Core-DT02.pdf), cùng phân trang với [DOCX](Retail-Core-DT02.docx). PASS xác nhận nội dung và minh chứng đã kiểm tra, không thay thế việc chấm điểm.

| Chương | Yêu cầu | Minh chứng | Trang | Kết quả |
|---|---|---|---|---|
| 1 | Bài toán, phạm vi, công nghệ | Bán đơn vị cuối, giá quá khứ, phạm vi chi nhánh và lý do chọn SQL Server | 3 | PASS |
| 2 | Tối thiểu 3 tác nhân, 15 UC | Bảng 2.1 ghi 5 vai trò. Hình 2.1 thể hiện hệ thống. Sơ đồ từng nhóm ở [tài liệu bổ trợ](Phu-luc-Use-Case-021.pdf) trang 4–17 | 4–5 | PASS |
| 2 | Đặc tả | Hình 2.2–2.19 gồm 18 ảnh riêng cho 18 CORE, mỗi ca có điều kiện, luồng, ngoại lệ, kết quả, điểm đối chiếu và mã UC nguồn | 6–14 | PASS |
| 2 | Tối thiểu 10 quy tắc | Bảng 2.2–2.4 ghi 24 CBR, giữ DRAFT theo [đề xuất](../../requirements/17-core-business-rules-proposal.md) | 15–17 | PASS |
| 3 | ERD, lực lượng, lược đồ vật lý và phương án loại | Hình 3.1, quan hệ kho–hàng, phiên bản, lý do giữ số dư. 23 bảng ERD và 1 bảng kỹ thuật | 18–19, 24–25, 40–49 | PASS |
| 3 | ERD tự thiết kế | Có ERD kỹ thuật từ metadata với AI hỗ trợ, chưa xác nhận bản gốc cá nhân | 18, 50 | PARTIAL |
| 3 | 3NF toàn bộ và tự chứng minh ít nhất 3 bảng | Có FD, khóa, phản ví dụ và câu hỏi cho HANG_HOA, TON_KHO, CHI_TIET_HOA_DON. Thiếu chứng minh cá nhân | 20–25 | PARTIAL |
| 4 | Ràng buộc, view, thủ tục, hàm, trigger, quyền | Bảng 4.1–4.2, lỗi 229, phân biệt vai trò SQL và web | 26–27 | PASS |
| 5 | Truy vấn, chỉ mục và kế hoạch trước/sau | Q01–20, SQL Q03–04, 3 cặp Scan/Seek, số đọc, CPU và thời gian | 28–32 | PASS |
| 6 | Lỗi, nguyên nhân, giải pháp và kết quả | Hai phiên bán đơn vị cuối, lỗi 51205, rollback 547, AS OF và phục hồi | 33–34 | PASS |
| 7 | Kiến trúc, ORM và API | MVC, sáu đường gọi EF Core dùng SQL có tham số, Swagger và hai hình giao diện | 35–37 | PASS |
| 7 | DT02, triển khai và kiểm thử | Giá lịch sử, tranh tồn, chuyển thiếu, Compose 5122, [nhật ký tích hợp](evidence/integration-021.txt) | 33–34, 36–38 | PASS |
| 8 | Kết quả, hạn chế và hướng phát triển | Giới hạn phép đo và đề xuất kiểm tra chi phí ghi, phục hồi | 39 | PASS |
| Chung | 30–50 trang, tài liệu tham khảo, từ điển và phân công | 50 trang gồm 11 trang phụ lục. 146 cột đối chiếu [CSV](04-data-dictionary.csv) | 2, 39–50 | PASS |
| Chung | Thông tin và xác nhận | Chờ sinh viên điền thông tin, kiểm tra khai báo AI và xin xác nhận giảng viên | 1, 50 | PARTIAL |

Các số liệu kiểm thử lấy từ hồ sơ đã lưu. Smoke gộp một số luồng và chưa xác nhận mọi ngoại lệ. Chưa xác nhận yêu cầu nếu giảng viên đòi sáu nghiệp vụ thuần LINQ và SaveChanges.

[DBeaver 021 và lực lượng 39 FK](Kiem-tra-ERD-021.md) · [Rà soát FD của 24 bảng](Ra-soat-FD-021.md) · [Phiếu 3NF](Tu-chung-minh-3NF.md) · [Hồ sơ học thuật](Thanh-vien-AI.md)
