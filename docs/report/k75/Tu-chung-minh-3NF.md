# Phiếu tự chứng minh 3NF

Ba bảng dưới đây là trích xuất vật lý. Sinh viên tự xác lập tập phụ thuộc hàm F và trình bày lập luận. Dùng cột nguyên tử trong ngữ cảnh nghiệp vụ. Xét một trạng thái dữ liệu hợp lệ tại một thời điểm, tránh trộn các phiên bản lịch sử.

1. Ghi tập thuộc tính R và các quy tắc nghiệp vụ giới hạn nó. Phân biệt điều được SQL bảo đảm với giả định cần xác nhận.
2. Với mỗi X → A dự kiến, thử dựng hai dòng hợp lệ giống X nhưng khác A. Chỉ cần một phản ví dụ hợp lệ để bác bỏ. Mẫu không trùng chưa đủ để khẳng định.
3. Tính X⁺ từ X. Lặp việc thêm vế phải của từng phụ thuộc có vế trái nằm trong bao đóng đến khi không đổi. Nếu phủ R, thử bỏ lần lượt từng thuộc tính của X để xét tối thiểu. Tìm mọi khóa ứng viên trước khi đánh dấu thuộc tính khóa.
4. Kiểm tra 1NF, phụ thuộc bộ phận trên mọi khóa ghép, rồi xét mỗi phụ thuộc không tầm thường X → A của phủ tương đương. Điều kiện 3NF là X là siêu khóa hoặc A thuộc ít nhất một khóa ứng viên. Nếu vi phạm, chỉ rõ phụ thuộc và tự đề xuất cách xử lý. Không sửa CSDL.
5. Phân biệt số dư duy trì qua giao dịch với phụ thuộc hàm trong một quan hệ. Giải thích cách đối soát. Bài làm ba bảng không thay kiểm tra các bảng còn lại.

**PARTIAL · Phiếu chưa điền.** Đọc [mục 3.3–3.4](chapter-03.md) và [căn cứ FD](04-functional-dependency-evidence.md). Mỗi X dưới đây là tập cần thử. Không phải mọi X đều là khóa. Khi xét bao đóng, ghi X₀ = X, mỗi bước ghi FD được áp dụng và thuộc tính mới. Dừng khi không bổ sung được thuộc tính. Với cột cho phép NULL, nêu rõ quy ước so sánh và lý do có thể hoặc không thể dùng làm định danh. Tách FD nội bộ khỏi quy tắc liên bảng.

**Mốc 021.** Ba bảng tự làm không đổi. Giữ phần lập luận Temporal riêng. Không tính LoaiBienDong vào tập thuộc tính sổ điểm hiện tại.

## HANG_HOA

**Câu hỏi bổ sung.** Lập hai cột phân tích cho phép chiếu tám thuộc tính nghiệp vụ và bản vật lý có PERIOD. Ghi thời điểm quan sát. Mốc kết thúc của bản đang mở có biến thiên không? Tập nào xác định mốc đó? Phản ví dụ hai lần đổi giá thuộc cùng một snapshot hay hai thời điểm? Không dùng khóa hiện hành để nhận diện mọi phiên bản lịch sử.

| Thuộc tính | Kiểu | NULL | Khóa và ràng buộc |
|---|---|---|---|
|MaHangHoa|varchar(32)|Không|PK PK_HANG_HOA|
|TenHangHoa|nvarchar(200)|Không||
|MaDanhMuc|varchar(32)|Không|FK_HANGHOA_DANHMUC → DANH_MUC.MaDanhMuc|
|DonViTinh|nvarchar(50)|Không||
|GiaBan|decimal(18,0)|Không|CK_HANGHOA_GIABAN|
|LoaiQuanLyHSD|varchar(20)|Không|CK_HANGHOA_HSD|
|TrangThai|bit|Không|((1))|
|MaVach|varchar(64)|Có||
|SysStartTime|datetime2(7)|Không||
|SysEndTime|datetime2(7)|Không||

CBR-03, CORE-06. Tại sao cần xét riêng MaHangHoa và MaVach khi cột thứ hai cho phép NULL và không có UNIQUE? Một danh mục có thể có hai hàng khác giá không? SysStartTime và SysEndTime mô tả phiên bản nào? Thử phân biệt thời gian hiệu lực với khóa nhận dạng.

So sánh hai phạm vi có và không có cột PERIOD. Hãy ghi riêng giả định về SysEndTime và trường hợp nhiều mặt hàng cùng danh mục.

### A. Xác lập F

| X → A dự kiến | BR, PK, UQ hoặc giả thiết | Phản ví dụ hợp lệ có thể có | Giữ, bác bỏ hoặc cần xác nhận |
|---|---|---|---|
| … | … | … | … |
| … | … | … | … |

Tập F sau khi tách vế phải và loại phụ thuộc thừa …

### B. Bao đóng và khóa ứng viên

| X cần xét | X₀, các bước và FD đã dùng | X⁺ có phủ R? | Bỏ từng thành phần, còn phủ R? |
|---|---|---|---|
| MaHangHoa | … | … | … |
| MaVach | … | … | … |
| MaDanhMuc | … | … | … |
| ∅ (nếu xét cột hệ thống) | … | … | … |

Các tập X khác cần xét …
Danh sách khóa ứng viên và căn cứ không bỏ sót …
Thuộc tính thuộc ít nhất một khóa …
Thuộc tính không khóa …

### C. Lập luận và kết luận của sinh viên

| Mức | Tiêu chí kiểm tra | Bằng chứng, phản ví dụ, kết luận |
|---|---|---|
| 1NF | Mỗi ô là một giá trị theo miền đã chọn, không có nhóm lặp. Giải thích cách phân biệt các dòng. | … |
| 2NF | Đã xét 1NF. Với mỗi khóa ứng viên K, có tập con thực sự nào xác định thuộc tính không khóa? Ghi quy ước cho ∅. | … |
| 3NF | Với từng X → A không tầm thường, tính X⁺. X có là siêu khóa hoặc A có thuộc khóa ứng viên nào không? Kiểm tra cả đường bắc cầu. | … |

Kết luận theo phạm vi đã chọn …
Nếu phát hiện vi phạm, mô tả bất thường và phương án tự đề xuất …
Điểm cần xác nhận với giảng viên …

## TON_KHO

**Câu hỏi bổ sung.** Phân biệt tập rỗng, từng mã riêng và cả cặp. Tự đặt các dòng sao cho thay kho hoặc thay hàng có thể đổi số dư. Giải thích vì sao phép cộng sổ Q18 thuộc kiểm tra liên bảng. Nếu bỏ một chiều thì nghiệp vụ nào mất thông tin?

| Thuộc tính | Kiểu | NULL | Khóa và ràng buộc |
|---|---|---|---|
|MaKho|varchar(32)|Không|PK PK_TONKHO, FK_TKHO_KHO → KHO_HANG.MaKho|
|MaHangHoa|varchar(32)|Không|PK PK_TONKHO, FK_TKHO_HANGHOA → HANG_HOA.MaHangHoa|
|SoLuongTon|int|Không|((0)), CK_TKHO_SOLUONG|

CBR-07, CORE-08. Giữ một kho, thay mặt hàng. Sau đó giữ một mặt hàng, thay kho. Có buộc SoLuongTon bằng nhau không? Phân tích từng tập con của khóa ghép. So sánh với tổng BIEN_DONG_KHO trong Q18 và giải thích tình huống lệch sổ.

Dựng bảng minh họa nhỏ với hai kho, hai mặt hàng và số lượng khác nhau. Thử bác bỏ từng FD chỉ dùng một thành phần.

### A. Xác lập F

| X → A dự kiến | BR, PK, UQ hoặc giả thiết | Phản ví dụ hợp lệ có thể có | Giữ, bác bỏ hoặc cần xác nhận |
|---|---|---|---|
| … | … | … | … |
| … | … | … | … |

Tập F sau khi tách vế phải và loại phụ thuộc thừa …

### B. Bao đóng và khóa ứng viên

| X cần xét | X₀, các bước và FD đã dùng | X⁺ có phủ R? | Bỏ từng thành phần, còn phủ R? |
|---|---|---|---|
| MaKho, MaHangHoa | … | … | … |
| MaKho | … | … | … |
| MaHangHoa | … | … | … |

Các tập X khác cần xét …
Danh sách khóa ứng viên và căn cứ không bỏ sót …
Thuộc tính thuộc ít nhất một khóa …
Thuộc tính không khóa …

### C. Lập luận và kết luận của sinh viên

| Mức | Tiêu chí kiểm tra | Bằng chứng, phản ví dụ, kết luận |
|---|---|---|
| 1NF | Mỗi ô là một giá trị theo miền đã chọn, không có nhóm lặp. Giải thích cách phân biệt các dòng. | … |
| 2NF | Đã xét 1NF. Với mỗi khóa ứng viên K, có tập con thực sự nào xác định thuộc tính không khóa? Ghi quy ước cho ∅. | … |
| 3NF | Với từng X → A không tầm thường, tính X⁺. X có là siêu khóa hoặc A có thuộc khóa ứng viên nào không? Kiểm tra cả đường bắc cầu. | … |

Kết luận theo phạm vi đã chọn …
Nếu phát hiện vi phạm, mô tả bất thường và phương án tự đề xuất …
Điểm cần xác nhận với giảng viên …

## CHI_TIET_HOA_DON

**Câu hỏi bổ sung.** Xét từng thuộc tính SoLuongBan và DonGiaBan riêng với mỗi thành phần của UQ. Giữ một hóa đơn, thay hàng. Sau đó giữ một hàng, thay hóa đơn qua hai thời điểm. So sánh BR-04 với BR-25. Tự nhận diện thuộc tính khóa sau khi tính bao đóng của cả PK và UQ.

| Thuộc tính | Kiểu | NULL | Khóa và ràng buộc |
|---|---|---|---|
|MaChiTietHoaDon|bigint|Không|PK PK_CHI_TIET_HOA_DON|
|MaHoaDon|varchar(32)|Không|UQ UQ_CTHD_HANGHOA, FK_CTHD_HOADON → HOA_DON.MaHoaDon|
|MaHangHoa|varchar(32)|Không|UQ UQ_CTHD_HANGHOA, FK_CTHD_HANGHOA → HANG_HOA.MaHangHoa|
|SoLuongBan|int|Không|CK_CTHD_SOLUONG|
|DonGiaBan|decimal(18,0)|Không|CK_CTHD_DONGIA|

CBR-17, CORE-14/15. Xét riêng mã dòng và cặp có UNIQUE. Kiểm tra từng cột của cặp có thể lặp ở dòng khác không. Dùng hai lần bán trước và sau đổi giá để xem MaHangHoa có quyết định DonGiaBan hay không. Phân biệt đơn giá chụp lúc bán và giá hiện hành.

So sánh hai hóa đơn mua cùng hàng và hai dòng khác hàng trên một hóa đơn. Kiểm tra cả khóa thay thế trước khi xác định thuộc tính không khóa.

### A. Xác lập F

| X → A dự kiến | BR, PK, UQ hoặc giả thiết | Phản ví dụ hợp lệ có thể có | Giữ, bác bỏ hoặc cần xác nhận |
|---|---|---|---|
| … | … | … | … |
| … | … | … | … |

Tập F sau khi tách vế phải và loại phụ thuộc thừa …

### B. Bao đóng và khóa ứng viên

| X cần xét | X₀, các bước và FD đã dùng | X⁺ có phủ R? | Bỏ từng thành phần, còn phủ R? |
|---|---|---|---|
| MaChiTietHoaDon | … | … | … |
| MaHoaDon, MaHangHoa | … | … | … |
| MaHoaDon | … | … | … |
| MaHangHoa | … | … | … |

Các tập X khác cần xét …
Danh sách khóa ứng viên và căn cứ không bỏ sót …
Thuộc tính thuộc ít nhất một khóa …
Thuộc tính không khóa …

### C. Lập luận và kết luận của sinh viên

| Mức | Tiêu chí kiểm tra | Bằng chứng, phản ví dụ, kết luận |
|---|---|---|
| 1NF | Mỗi ô là một giá trị theo miền đã chọn, không có nhóm lặp. Giải thích cách phân biệt các dòng. | … |
| 2NF | Đã xét 1NF. Với mỗi khóa ứng viên K, có tập con thực sự nào xác định thuộc tính không khóa? Ghi quy ước cho ∅. | … |
| 3NF | Với từng X → A không tầm thường, tính X⁺. X có là siêu khóa hoặc A có thuộc khóa ứng viên nào không? Kiểm tra cả đường bắc cầu. | … |

Kết luận theo phạm vi đã chọn …
Nếu phát hiện vi phạm, mô tả bất thường và phương án tự đề xuất …
Điểm cần xác nhận với giảng viên …

## Kiểm tra chéo trước khi nộp

Đối chiếu [năm vấn đề ở mục 3.3.3](chapter-03.md). Mỗi phản ví dụ phải là trạng thái hợp lệ theo BR và ràng buộc, không dùng một dòng bị CHECK từ chối làm bằng chứng dữ liệu hợp lệ.

| Câu hỏi tự bảo vệ | Căn cứ tự chọn | Lập luận hoặc nội dung cần hỏi |
|---|---|---|
| So sánh cột loại điểm ở 020 với cấu trúc đã bỏ cột tại 021. Nếu xét ∅⁺, quy ước 2NF/3NF nào đang dùng? | … | … |
| Tại sao một FD đúng tại t có thể sai khi hợp nhất nhiều phiên bản? | … | … |
| Làm sao nhận biết khóa lịch sử mới là giả thuyết? Xét nhiều cập nhật trong cùng giao dịch. | … | … |
| Vẽ trên giấy dòng thời gian hai hóa đơn và một lần điều chuyển. FD nào cần kiểm tra lại? | … | … |
| Đã xét đủ tập con của mọi bộ ghép, cả UQ và khóa theo BR chưa? Vì sao chỉ mục lọc không đủ? | … | … |

Sinh viên tự điền kết luận, ngoại lệ còn mở và nguồn sử dụng …

## Bộ dữ liệu tự kiểm tra 021

Các dòng sau là ví dụ giấy, chỉ chiếu các cột cần so sánh. Không phải kết quả chạy SQL. Đọc [rà soát 24 bảng](Ra-soat-FD-021.md) và đối chiếu tập R đầy đủ ở từng phiếu trên.

**HANG_HOA** tại cùng thời điểm, theo thứ tự mã hàng, mã danh mục, giá bán, mã vạch.

| Mã | Danh mục | Giá | Mã vạch |
|---|---|---:|---|
| H1 | D1 | 4500 | NULL |
| H2 | D1 | 5500 | 002 |
| H3 | D2 | 4500 | 003 |

Thử D1 với hai giá. Mã vạch có UQ và NOT NULL không? Nếu H1 đổi sang 5500 ngày sau, có thể đặt cả hai phiên bản trong cùng quan hệ hiện hành không? Ghi riêng FD nghi vấn với ∅ và PERIOD.

**TON_KHO** theo thứ tự mã kho, mã hàng, số tồn.

| Kho | Hàng | Tồn |
|---|---|---:|
| K1 | H1 | 4 |
| K1 | H2 | 9 |
| K2 | H1 | 7 |

So sánh dòng 1 với dòng 2 và dòng 1 với dòng 3. Tính ba bao đóng tương ứng từng thành phần và cặp. Nếu thêm tên kho thì FD nào cần xem xét lại?

**CHI_TIET_HOA_DON** theo thứ tự mã dòng, hóa đơn, hàng, số lượng, đơn giá chốt.

| Dòng | Hóa đơn | Hàng | Lượng | Giá |
|---:|---|---|---:|---:|
| 101 | HD1 | H1 | 2 | 4500 |
| 102 | HD1 | H2 | 1 | 5500 |
| 103 | HD2 | H1 | 3 | 5500 |

Giả sử hai lần bán cách nhau một lần thay đổi giá H1. So sánh theo hàng và theo hóa đơn. Thêm dòng 104 cho HD1 và H1 có hợp lệ không? Kiểm tra khóa thay thế, khóa ghép và từng phần của nó.

### Phiếu tính cho mỗi quan hệ

- X₀ = X. Xᵢ₊₁ = Xᵢ ∪ ⋃{Y | Z → Y thuộc F và Z ⊆ Xᵢ}. Dừng khi Xᵢ₊₁ = Xᵢ. Ghi từng FD đã dùng.
- K là khóa ứng viên nếu K⁺ = R và với mọi a thuộc K, (K − {a})⁺ ≠ R. Thuộc tính nguyên tố thuộc ít nhất một khóa ứng viên.
- 1NF — Giải thích miền, tính nguyên tử và nhóm lặp. Kết luận và căn cứ riêng …
- 2NF — Với từng K, từng X ⊊ K và A không nguyên tố, kiểm tra A ∉ X⁺. Ghi phản ví dụ hoặc căn cứ BR …
- 3NF — Với từng X → A, A ∉ X, kiểm tra X⁺ = R hoặc A nguyên tố. Xét cả FD bắc cầu. Ghi bất thường thêm, sửa, xóa nếu có …
- Tự điền tập F, nguồn chứng minh, phần chưa chắc chắn, kết luận mỗi bảng và ngày thực hiện. Mẫu có thể bác bỏ FD khi hợp lệ nhưng không đủ chứng minh FD đúng với mọi trạng thái.
