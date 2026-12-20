# Sổ điểm · nâng cấp 020 → 021

[Migration](../../../src/Retail.Web/Data/Sql/021_loyalty_normalization.sql) · [Kết quả trích từ log](evidence/021.txt) · [Lược đồ](Luoc-do-quan-he-021.md) · [Sơ đồ](ERD-021.md)

## Quyết định

Trong 020, LoaiBienDong của sổ điểm là nhãn TICH_DIEM. NOT NULL loại NULL, CHECK giới hạn giá trị theo collation, DEFAULT cung cấp nhãn cho trigger. Cột hằng làm xuất hiện ∅ → LoaiBienDong trong mô hình nghiệp vụ. Từ 021, loại giao dịch được hiểu từ chính sổ tích điểm. Không tạo loại mới và không áp thay đổi cho BIEN_DONG_KHO.

| Thành phần | Rà soát và tác động |
|---|---|
| SQL và trigger | 007 ghi MaKhachHang, MaHoaDon và SoDiemThayDoi. Thời gian vẫn có DEFAULT. Khóa hóa đơn, CHECK dương và FK được giữ. Q19, 011 và script demo không yêu cầu nhãn. |
| EF Core | Bỏ property và cấu hình mặc định ở LICH_SU_DIEM.cs, RetailDbContext.cs. Các ánh xạ loại biến động kho vẫn còn. |
| API, giao diện, báo cáo | Rà mã controller, DTO và hàm web 014, 015, 017. Không phát hiện hợp đồng nghiệp vụ dùng cột bị bỏ. Báo cáo dùng điểm và hóa đơn. Đợt tích hợp 5122 đã đạt 20/20 mục HTTP. |
| Tương thích | EF cũ có thể truy vấn cột cũ. Phải triển khai bản tương ứng. Rà mọi client ngoài repo dùng SELECT * hoặc ghi theo thứ tự cột trước khi nâng cấp. |
| Temporal | Không thay đổi HANG_HOA, PERIOD, history table hay API AS OF. Đánh giá phần nghiệp vụ trong một snapshot và thuyết minh riêng hai cột thời gian hệ thống. |

## Triển khai có kiểm soát

Compose đọc tuần tự Data/Sql và tự áp dụng migration chưa ghi nhận. Không khởi động bản mới trên volume demo 020 trong đợt này. Trước khi nâng cấp môi trường khác, sao lưu và xác minh khả năng khôi phục. Thực hiện ngoài giờ ghi vì có khóa bảng. Nếu gặp 53122, dừng và rà từng giá trị khác chuẩn, không tự chuyển đổi. Khi nâng cấp song song, tránh để tiến trình EF cũ đọc bảng đã đổi. Nếu lỗi trong giao dịch, bên sở hữu giao dịch chịu trách nhiệm rollback. Sau commit, phục hồi bản sao đã xác minh sang catalog riêng nếu cần quay lại 020. Không khôi phục đè môi trường đang chạy.

## Phạm vi kiểm tra ngày 21/12/2026

SQL Server thử riêng, tạo 18 bước nền qua 020 và bảng theo dõi tương ứng. Lập một giao dịch giả bằng luồng payment-loyalty để có sổ điểm trước nâng cấp. Giá trị sai bị CHECK từ chối với 547. Cách viết chữ thường vượt qua CHECK không phân biệt hoa thường nhưng bị migration chặn với 53122. Đưa dữ liệu thử về dạng chuẩn rồi thử rollback ngoài, nâng cấp trong transaction, kiểm tra chạy lại và so sánh nguyên 5 trường của dòng gốc.

Năm ca chọn từ [business-cases.sql](../../../src/Retail.Web/tests/Retail.SqlTests/business-cases.sql) chạy qua sqlcmd trên 021. Mỗi ca dùng biến @test riêng và giao dịch của script. Q19 trả cảnh báo loại NULL khi SUM trên LEFT JOIN. Kiểm đếm kết quả trả 0 sai lệch. Kiểm tra catalog cho 24 bảng, 146 cột, 23 PK, 39 FK, 19 mốc và temporal_type 2. EF Core đọc thành công bản ghi thật của fixture. Build ứng dụng đạt. Đây là kiểm thử SQL và EF trên máy thử. Kết quả 28/28 Testcontainers và 20 mục HTTP thuộc clone cũ. Chưa nâng cấp demo hoặc chạy lại bộ không đổi.

## Đợt kiểm tra tích hợp tiếp theo

[Minh chứng tích hợp 021](evidence/integration-021.txt) ghi kết quả chạy mới trên 5122, đối chiếu bản đã nâng cấp và bộ Testcontainers độc lập. Không chạy lại các phép đo hiệu năng hoặc nâng cấp đã có minh chứng.
