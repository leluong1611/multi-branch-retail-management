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

## 20/12/2026 · Chương 3

Đã bổ sung [mục 3.1](docs/report/k75/chapter-03.md) theo K75, đối chiếu 4 quan hệ với schema 020, DDL 001 và thủ tục 006. Phân biệt hóa đơn nháp 0..n dòng với điều kiện thanh toán 1..n. ERD gốc vẫn **PARTIAL**. Chỉ cập nhật Markdown, chưa xuất lại PDF hoặc ZIP.

## 20/12/2026 · Mục 3.2

Đối chiếu metadata 020 đã lưu và XML DBeaver. ERD có 23 bảng, 145 cột, 22 PK và 39 FK. Catalog Compose thêm WebComposeMigration, đạt 24 bảng, 147 cột và 23 PK. [Phiếu lược đồ](docs/report/k75/Luoc-do-quan-he-020.md) tách nghiệp vụ, kiểm toán, lịch sử và triển khai. ERD gốc vẫn PARTIAL. Sinh viên chưa xác nhận lược đồ tự làm. Chỉ cập nhật Markdown.

## 20/12/2026 · Mục 3.3–3.4

Đã rà căn cứ FD, khóa và các tiêu chí 1NF–3NF cho 21 bảng nghiệp vụ, một lịch sử và hai kỹ thuật trong [chương 3](docs/report/k75/chapter-03.md). Lưu ý cột hằng của LICH_SU_DIEM, mốc hệ thống HANG_HOA, điều chuyển nhân viên và khóa lịch sử chưa xác định. Đã phân biệt số dư, sổ và giá chụp lúc thêm dòng. [Phiếu ba bảng](docs/report/k75/Tu-chung-minh-3NF.md) dành cho sinh viên tự lập F, tính bao đóng và kết luận. ERD gốc và chứng minh chuẩn hóa vẫn PARTIAL. Chỉ dùng hồ sơ sẵn có, chưa cập nhật PDF/ZIP.

## 20/12/2026 · Rà soát năm vấn đề chuẩn hóa

[Chương 3](docs/report/k75/chapter-03.md) mục 3.3.3 ghi căn cứ, FD, phản ví dụ giả định, kết luận kỹ thuật và tác động cho năm vấn đề. Mục 3.4.3 đối chiếu K75. Đã bổ sung [phiếu tự làm](docs/report/k75/Tu-chung-minh-3NF.md).

- Đã phân biệt phân công hiện tại và lịch sử hóa đơn, bốn bộ ghép toàn bảng và chỉ mục lọc. Chưa có căn cứ tách thêm do phụ thuộc bộ phận theo một thành phần riêng.
- NEED FIX về chuẩn hóa nếu xét toàn bộ cột vật lý và FD vế trái rỗng. Xem LoaiBienDong của LICH_SU_DIEM và SysEndTime của hàng hiện hành. Chưa duyệt thay đổi schema. Cần xác nhận cách chấm phần hệ thống và khóa phiên bản.
- PARTIAL cho ERD gốc, chứng minh cá nhân và kết luận toàn schema. Không chạy lại test, không thay đổi DB, chưa commit hoặc xuất PDF/ZIP.

## 21/12/2026 · Bản làm việc 021

- Đã xử lý FD hằng ở sổ điểm. Xem [phạm vi và bằng chứng hồi quy](docs/report/k75/Migration-021.md). Chỉ DB thử mới được nâng cấp. Demo chưa đổi. HANG_HOA giữ Temporal. Cập nhật EF, ERD kỹ thuật, 144 cột trong ERD và 146 cột toàn catalog, 19 script.
- Build, đọc thực qua EF, 5 ca SQL liên quan, Q19, kiểm tra chặn giá trị bất thường, rollback, nâng cấp và áp dụng lại đều đạt. Không gán kết quả Docker 020 cho 021.
- Đã cập nhật hồ sơ K75, PDF 50 trang và slide 12 trang. Xuất ZIP 021 riêng để giữ gói đã duyệt. Các ghi chú 020 bên trên là lịch sử. ERD tự thiết kế, 3NF sinh viên, xác nhận giảng viên và review vẫn PARTIAL. Chưa commit, push, merge hoặc tag.

## 21/12/2026 · Nghiệm thu tích hợp 021

- Compose cô lập retailcore-k75-021, cổng 5122. CSDL mới khớp catalog nâng cấp về 146 cột, 39 quan hệ FK, 24 bảng và 23 PK. HTTP smoke 20/20 và Testcontainers 28/28. Đã dừng riêng web và SQL thử nghiệm. Không thao tác trên DB demo.
- [Bằng chứng](docs/report/k75/evidence/integration-021.txt) và [ma trận](docs/report/k75/README.md). Đã chuẩn hóa cỡ chữ bảng PDF và cập nhật 50 trang, 12 slide, ZIP riêng 021. Không chạy lại benchmark hoặc ca nâng cấp cũ.
- PARTIAL cho ERD gốc, 3NF cá nhân và xác nhận giảng viên. Chờ review độc lập. Không merge hoặc gắn tag final.


## Đối chiếu báo cáo độc lập 021

Báo cáo độc lập 021 gồm 50 trang. Hai trang đầu dành cho bìa và mục lục, tám chương ở trang 3–39, từ điển và phân công ở trang 40–50. Đặc tả 18 CORE nằm ngay trong báo cáo. Phóng trang 18 lên 400% để đọc khóa và kiểu dữ liệu trên ERD.

- Word mở DOCX chỉ đọc, không sửa chữa. 32 bảng, 4 hình. Đóng tài liệu thành công. Lỗi RPC khi thoát ứng dụng không thay đổi SHA-256 của DOCX. Xuất lại và so sánh hình ảnh, nội dung khớp 50/50 trang.
- Khớp 18 đặc tả với tài liệu UC, 146 tên cột, kiểu và tính cho phép NULL với CSV. Đối chiếu Q03–04, ba cặp số đọc logic, lỗi 51205 và minh chứng HTTP 20/20, Testcontainers 28/28 đã lưu. Không chạy lại test.
- [Ma trận](docs/report/k75/K75-8-chuong.md) và ghi chú 12 slide dùng số trang mới. Gói Retail-Core-DT02-K75-021-Report.zip có manifest và checksum riêng. PARTIAL cho ERD tự thiết kế, 3NF cá nhân, thông tin sinh viên và xác nhận giảng viên.

## Bàn giao 021 · UML và hồ sơ học thuật

- Báo cáo 50 trang. Hình 2.2–2.19 ở trang 6–14 gồm 11 hình nguồn và 7 hình tách từ ba sơ đồ nhóm. Phụ lục B cập nhật phân công và khai báo AI. Bản Word có 41 bảng tính cả 9 khung ảnh, 22 hình tính cả tổng quan, ERD và hai màn hình.
- [7 tệp DBeaver](docs/report/k75/Kiem-tra-ERD-021.md) đã đối chiếu XML ngoại tuyến. Chưa mở bằng DBeaver trên kết nối đích. [Rà soát 24 bảng](docs/report/k75/Ra-soat-FD-021.md) và phiếu tự chứng minh dùng metadata đã lưu, không truy cập DB hoặc chạy lại test.
- Gói Retail-Core-DT02-K75-021-Academic.zip có manifest và checksum ngoài. Các số trang, số bảng và gói cũ ở trên là lịch sử. Thông tin cá nhân để trống theo yêu cầu sinh viên. Chờ tự thiết kế ERD, chứng minh cá nhân, xác nhận khai báo AI, review và phê duyệt của giảng viên. Không merge, không tag.

## Đồng bộ hiệu đính M2 · 021

- Đã sửa hai dòng diễn giải FD bị đảo giữa `NHAT_KY_HE_THONG` và `NHA_CUNG_CAP` tại [Ra-soat-FD-021.md](docs/report/k75/Ra-soat-FD-021.md) và chuẩn hóa năm nhãn `UX lọc UX_BDK_*` của `BIEN_DONG_KHO` tại [04-data-dictionary.csv](docs/report/k75/04-data-dictionary.csv).
- Đã xác minh metadata chỉ đọc trên DB thử `RetailCore_WebSmoke_K75_4cb68acf49` (24 bảng, 146 cột, 23 PK, 39 FK, 10 UQ, 4 UX lọc, 37 CHECK, 22 DEFAULT, `LICH_SU_DIEM` 5 cột, `HANG_HOA` temporal_type 2) và kiểm tra bao đóng ba bảng mẫu. Bản sao 7 tệp `.erd` ánh xạ sẵn sang DB thử lưu ngoài Git tại `.retail-local/k75/m2_verify/`.
- Đã đồng bộ lại gói `Retail-Core-DT02-K75-021-Academic.zip` (463 tệp) và SHA-256, giữ nguyên các gói lịch sử trước đó; báo cáo giữ nguyên 50 trang, 8 chương và 18 ảnh UML riêng. Giữ trạng thái PARTIAL cho ERD tự thiết kế, chứng minh 3NF cá nhân, thông tin sinh viên và xác nhận giảng viên. Không chạy lại test đã PASS, không đụng DB demo, chưa commit/push/tag.
