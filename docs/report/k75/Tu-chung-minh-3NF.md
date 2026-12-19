# Phiếu tự chứng minh 3NF

Ba bảng dưới đây là trích xuất vật lý. Sinh viên tự xác lập tập phụ thuộc hàm F và trình bày lập luận. Dùng cột nguyên tử trong ngữ cảnh nghiệp vụ. Xét một trạng thái dữ liệu hợp lệ tại một thời điểm, tránh trộn các phiên bản lịch sử.

1. Ghi tập thuộc tính R và các quy tắc nghiệp vụ giới hạn nó. Phân biệt điều được SQL bảo đảm với giả định cần xác nhận.
2. Với mỗi X → A dự kiến, thử dựng hai dòng hợp lệ giống X nhưng khác A. Chỉ cần một phản ví dụ hợp lệ để bác bỏ. Mẫu không trùng chưa đủ để khẳng định.
3. Tính X⁺ từ X. Lặp việc thêm vế phải của từng phụ thuộc có vế trái nằm trong bao đóng đến khi không đổi. Nếu phủ R, thử bỏ lần lượt từng thuộc tính của X để xét tối thiểu. Tìm mọi khóa ứng viên trước khi đánh dấu thuộc tính khóa.
4. Kiểm tra 1NF, phụ thuộc bộ phận trên mọi khóa ghép, rồi xét mỗi phụ thuộc không tầm thường X → A của phủ tương đương. Điều kiện 3NF là X là siêu khóa hoặc A thuộc ít nhất một khóa ứng viên. Nếu vi phạm, chỉ rõ phụ thuộc và tự đề xuất cách xử lý. Không sửa CSDL.
5. Phân biệt số dư duy trì qua giao dịch với phụ thuộc hàm trong một quan hệ. Giải thích cách đối soát. Bài làm ba bảng không thay kiểm tra các bảng còn lại.

## HANG_HOA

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

Sinh viên điền

- Căn cứ BR và F …
- Các bước tính bao đóng, khóa và kiểm tra tối thiểu …
- Thuộc tính khóa, 1NF và 2NF …
- Từng X → A, điều kiện áp dụng, kết luận và giới hạn …

## TON_KHO

| Thuộc tính | Kiểu | NULL | Khóa và ràng buộc |
|---|---|---|---|
|MaKho|varchar(32)|Không|PK PK_TONKHO, FK_TKHO_KHO → KHO_HANG.MaKho|
|MaHangHoa|varchar(32)|Không|PK PK_TONKHO, FK_TKHO_HANGHOA → HANG_HOA.MaHangHoa|
|SoLuongTon|int|Không|((0)), CK_TKHO_SOLUONG|

CBR-07, CORE-08. Giữ một kho, thay mặt hàng. Sau đó giữ một mặt hàng, thay kho. Có buộc SoLuongTon bằng nhau không? Phân tích từng tập con của khóa ghép. So sánh với tổng BIEN_DONG_KHO trong Q18 và giải thích tình huống lệch sổ.

Sinh viên điền

- Căn cứ BR và F …
- Các bước tính bao đóng, khóa và kiểm tra tối thiểu …
- Thuộc tính khóa, 1NF và 2NF …
- Từng X → A, điều kiện áp dụng, kết luận và giới hạn …

## CHI_TIET_HOA_DON

| Thuộc tính | Kiểu | NULL | Khóa và ràng buộc |
|---|---|---|---|
|MaChiTietHoaDon|bigint|Không|PK PK_CHI_TIET_HOA_DON|
|MaHoaDon|varchar(32)|Không|UQ UQ_CTHD_HANGHOA, FK_CTHD_HOADON → HOA_DON.MaHoaDon|
|MaHangHoa|varchar(32)|Không|UQ UQ_CTHD_HANGHOA, FK_CTHD_HANGHOA → HANG_HOA.MaHangHoa|
|SoLuongBan|int|Không|CK_CTHD_SOLUONG|
|DonGiaBan|decimal(18,0)|Không|CK_CTHD_DONGIA|

CBR-17, CORE-14/15. Xét riêng mã dòng và cặp có UNIQUE. Kiểm tra từng cột của cặp có thể lặp ở dòng khác không. Dùng hai lần bán trước và sau đổi giá để xem MaHangHoa có quyết định DonGiaBan hay không. Phân biệt đơn giá chụp lúc bán và giá hiện hành.

Sinh viên điền

- Căn cứ BR và F …
- Các bước tính bao đóng, khóa và kiểm tra tối thiểu …
- Thuộc tính khóa, 1NF và 2NF …
- Từng X → A, điều kiện áp dụng, kết luận và giới hạn …

