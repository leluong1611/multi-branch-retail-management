# DT02 · checkpoint 19/12/2026

Nhánh simplify/core-system, nền e21b47f. Xem [ma trận và hồ sơ](docs/report/k75/README.md).

- PASS mới. Q04 tách đúng 15 và 30, Perf đủ 5 chi nhánh. SQL Server 2022 RetailCore_K75_510e7da318 chạy 18 script đến 020. Phiên 71 thành công, phiên 81 nhận 51005, tồn 0, đúng một xuất. Database thử được giữ lại.
- PASS đối chiếu. Kiểm 147 cột, 18 mã, 24 plan XML và trung vị 3 query, 6 luồng EF. Dùng lại Testcontainers 28/28, smoke 20, Docker, rollback, quyền, Temporal và restore đã đạt. Không chạy lại phần không đổi.
- Đã xuất 8 chương, PDF 38 trang, PPTX 12 slide, video 160 giây, vấn đáp và bằng chứng. Script sinh tài liệu và log cục bộ ở src/Retail.Web/.retail-local/k75, không đưa vào ZIP.
- Tiếp tục từ phần sinh viên trong ma trận. Chưa xác nhận ERD gốc, 3NF, phê duyệt SRS, review, tag hoặc bảo vệ. Không commit/push. Ba file release-readiness thay đổi từ trước không thuộc lần sửa này.

## Bổ sung cuối

- Đã đọc ZIP nền 426 mục, kiểm tra PDF 38 trang, 12 slide cùng ghi chú và 16 cảnh. Đã sửa cảnh 2, 6, 14 và thêm 32 đoạn phụ đề cho 160 giây. Không chạy lại bộ test đã PASS.
- Repo cục bộ có 7 bản .erd dựng từ metadata, không thấy bản gốc riêng trong workspace6 hoặc ZIP cũ. Khớp schema 020 đọc từ database thử ngày 19/12. Xem [ERD](docs/report/k75/ERD-020.md).
- Báo cáo và phiếu tự làm dùng HANG_HOA, TON_KHO, CHI_TIET_HOA_DON. Đã bổ sung khai báo AI, thông tin trống, đối chiếu, lời đọc và 26 đáp án. Cần sinh viên tự chứng minh, xác nhận ERD và thông tin cá nhân, hoàn thiện bản tự làm, duyệt phạm vi và review độc lập.
- [Kế hoạch commit và tag](docs/report/k75/Ke-hoach-final.md) đang chờ duyệt. Không stage hoặc đẩy nhánh. ZIP tại src/Retail.Web/Retail-Core-DT02-K75.zip và SHA-256 cạnh tệp. Bản ZIP gồm tài liệu release-readiness cục bộ có trước.
