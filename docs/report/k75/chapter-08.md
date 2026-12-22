# Chương 08

## Kết luận và việc cần hoàn thành

<p>Bộ dữ liệu đạt hai ngưỡng định lượng của K75. Ba truy vấn giảm đọc logic. Ca cạnh tranh xuất bán bảo toàn một đơn vị hàng. Giá lịch sử và giá chứng từ được phân biệt bằng hai mốc thực.</p><p>Giới hạn còn lại gồm phê duyệt phần giản lược SRS, chứng minh chuẩn hóa và việc trình diễn trực tiếp. Không suy rộng từ một thử nghiệm tranh hàng sang mọi lịch giao dịch, hoặc từ một lần đo Perf sang tải thực tế.</p><h2>Tài liệu tham khảo</h2><ul><li>[1] UTT, Đồ án Cơ sở dữ liệu K75, trang in 10–13 và 16–20, tệp trình chiếu do sinh viên lưu.</li><li>[2] Retail Core, docs/requirements/SRS-v1.0.md và tài liệu 16–19, mốc e21b47f.</li><li>[3] Retail Core, docs/design, ERD DBeaver 020, Tổng hợp Use Case và sơ đồ kỹ thuật docs/report/k75/ERD-021.md, e21b47f.</li><li>[4] Hồ sơ docs/academic-review, mục 01, 02, 04 và 08, metadata SQL Server 020 và đối chiếu 021 trong hồ sơ K75.</li><li>[5] src/Retail.Web/docs/report-evidence, mục 04–16, dữ liệu Perf và lab. Q04 cập nhật trong hồ sơ K75.</li><li>[6] docs/release-readiness/03-clean-environment-test.md và 5121.txt, clone 12348b8.</li></ul>

## Hướng mở rộng

Sau khi duyệt phạm vi, xem xét theo dõi lô và hạn dùng trước khi phân bổ FEFO. Cần đối soát tổng lượng theo lô với số dư kho và kiểm tra hai quầy tranh lô cuối. Đây là đề xuất.
