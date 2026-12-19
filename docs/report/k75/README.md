# DT02 · Hồ sơ K75

[Báo cáo 38 trang](Retail-Core-DT02.pdf) · [Slide 15 phút](Retail-Core-DT02.pptx) · [Video 02:40](DT02-minh-chung.mp4) · [Vấn đáp](Van-dap.md)

Nguồn kiểm tra là Đồ án Cơ sở dữ liệu K75.pptx, SHA-256 baa5f1c7fc7d37a6059bc269604919c4ea2b59faa0c98ff6d014702b38011ff5. Dùng số trang in trên slide. Phiên bản này thay kết luận thiếu rubric và ERD cũ trong hồ sơ học thuật ngày 15/12. Các báo cáo lịch sử giữ nguyên. Các đường dẫn trong bảng tính từ thư mục này.

## Hồ sơ bổ sung

[ERD và 39 FK](ERD-020.md) · [Bản DBeaver tái dựng](DBeaver/00-Tong-the.erd) · [Phiếu 3NF](Tu-chung-minh-3NF.md) · [Đối chiếu phạm vi](Doi-chieu.md)

[Thành viên và khai báo](Thanh-vien-AI.md) · [Lời đọc](Thuyet-minh.md) · [Phụ đề](DT02-minh-chung.srt) · [26 câu hỏi có đáp án](Hoi-dap.md) · [Kế hoạch phát hành](Ke-hoach-final.md)

## Ma trận kiểm chứng

|Trang|Tiêu chí|Kết luận và bằng chứng|
|---|---|---|
|10|≥3 tác nhân, ≥15 UC, ≥10 BR|PASS số lượng. 5 vai trò, 18 CORE trong [PDF](../../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf), 40 BR nguồn, 24 CBR dự thảo. Chương 2 và 08-srs-core-gap-analysis.md ghi điểm cần duyệt.|
|10|ERD và phân cấp|PARTIAL. [WebP](../../design/Retail_Core_ERD_DBeaver.webp) có 23 bảng. Xem 02-entity-relationship-inventory.md. Quan hệ 1–0..1, 1–n, n–n qua TON_KHO và phân cấp DANH_MUC. Cần sinh viên xác nhận mô hình khái niệm, bản gốc và lực lượng.|
|10|3NF|PARTIAL. 04-functional-dependency-evidence.md và 05-normalization-review.md. Sinh viên tự kiểm mọi bảng, nộp lập luận phụ thuộc hàm tối thiểu ba bảng.|
|10|DDL, từ điển|PASS kiểm kê 24 bảng, 147 cột, 23 PK, 39 FK NO ACTION, 10 UNIQUE và 4 chỉ mục duy nhất có lọc. Xem 01-current-schema.md và 04-data-dictionary.csv. Giá trị băm được che.|
|10|Dữ liệu|PASS Perf. 10.000 hóa đơn, 100.000 chi tiết, 100.500 biến động. 002 và 011 tại ../../../database/sqlserver/migrations. Xem evidence/validation.txt và metrics.csv.|
|11|20 câu|PASS. Q04 JOIN 3 bảng, Q03 LEFT JOIN và HAVING, Q06 tương quan, Q07 đệ quy, Q08/17 cửa sổ, Q09/10 NOT EXISTS, Q18/19 đối soát. SQL 008_business_queries và evidence/Q01–Q20. Q04 thay riêng sau khi phát hiện trùng tên.|
|11|View, SP, hàm, trigger|PASS theo catalog 3/21/20/2. View công khai giới hạn cột, trigger tích điểm và audit. Chương 4, migrations 003–008, Data/Sql 014–020.|
|11|Hiệu năng|PASS. 5 chỉ mục 009, 3 phép đo trước và sau. Xem chương 5, evidence/metrics.csv và 24 sqlplan.|
|12–13|Đồng thời và DT02|PASS. Race mô phỏng lỗi, lastA/B và lastVerify kiểm chứng xuất bán. Hai phiếu xuất thực tế trên database mới ở outbound.txt. Truy hồi AS OF trong evidence/price.sql.txt và price.txt.|
|12|Bảo mật|PASS trong phạm vi kiểm tra. Ba role, lỗi 229, BCrypt, quyền app tách provisioning, tham số EF. Xem evidence/security.txt, 010_security và ComposeDatabaseProvisioner.cs.|
|12|Khôi phục|PASS fixture sao lưu, xóa dòng thử, phục hồi sang DB khác và CHECKDB. Xem evidence/recovery.txt và src/Retail.Web/tests/recovery-audit.sql.|
|12|ORM, Swagger|PASS 6 luồng gọi qua EF Core tới SP theo chương 7. 5121.txt xác nhận smoke và Swagger. Không suy ra sáu luồng LINQ thuần.|
|12|Testcontainers, Docker|PASS kế thừa 28/28, 20 mục smoke của clone 12348b8. 5121.txt. Docker không chạy trong phiên này. Chưa chạy lại phần không đổi.|
|16–17|Bộ nộp|PARTIAL. Báo cáo, slide 12 trang có ghi chú, video minh chứng không tiếng. Chưa có video thao tác trực tiếp, bản ERD nguồn do sinh viên xác nhận hoặc tag final.|
|18–20|Quá trình và cá nhân|NEED CONFIRMATION. Cần lịch sử thực, review của người khác, phê duyệt phạm vi, xác nhận khai báo AI và bảo vệ. Chưa tự tính điểm.|

## Cách kiểm chứng

Đọc từ gốc repository. README hướng dẫn khởi động hai lệnh trong src/Retail.Web. Compose, Dockerfile, .env.example, ứng dụng và tests đặt tại đây. SQL Server dùng database/sqlserver/migrations và src/Retail.Web/Data/Sql thay cho các thư mục ví dụ của K75. Không dùng script PostgreSQL cũ cho SQL Server.

Q04-regression.sql tạo ba bảng tạm theo phiên, so sánh nhóm theo tên với nhóm theo mã và tên rồi báo lỗi nếu số tiền sai. Chạy bằng sqlcmd trên tempdb của máy thử. Bảng tạm hết hiệu lực khi đóng kết nối. Q04-perf.txt là kết quả SELECT trên Perf riêng.

Để trình diễn lại hai phiên xuất trên SQL Server 2022 thử nghiệm, chạy từ thư mục gốc bằng Python và sqlcmd có xác thực Windows. Lệnh dưới tạo database RetailCore_K75 có hậu tố ngẫu nhiên, áp dụng 18 script qua 020, tạo dữ liệu giả lập, chạy hai kết nối và giữ database kiểm tra. Cần quyền tạo database. Không chạy lại nếu chỉ đọc kết quả.

    python docs/report/k75/outbound.py "localhost\MSSQLSERVER01"

Các bản .sql.txt trong evidence là trích dẫn lab lịch sử, có thể ghi dữ liệu. Chỉ đọc để giải thích. Không chạy trên demo. Khác với lab mô phỏng, ca outbound dùng đúng thủ tục hiện tại. Video là chuỗi ảnh nghiệm thu có chú thích và log SQL, không phải bản ghi thao tác trực tiếp.

## Trước khi nộp

Sinh viên điền thông tin cá nhân, kiểm tra sơ đồ và tự chứng minh 3NF, rà lại đề xuất SRS, xác nhận khai báo AI và nguồn thư viện. Dùng slide để tập giải thích truy vấn và thay đổi tại chỗ. Đối chiếu quy định nhóm một người, mời reviewer và tự quyết định thời điểm tạo tag sau duyệt. Không dùng tài liệu này làm bằng chứng đã bảo vệ.
