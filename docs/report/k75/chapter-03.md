# Chương 03

## ERD từ hồ sơ Retail Core

<img src="../../design/Retail_Core_ERD_DBeaver.webp"><p>Ảnh DBeaver [3]. Đối chiếu 145 cột và 39 FK trong ERD-020.md. Bảng lịch sử tách khỏi hàng hiện hành. Bảng kỹ thuật WebComposeMigration được kiểm kê riêng.</p>

## Đọc mô hình từ ràng buộc

<p>Catalog dbo gồm 21 bảng nghiệp vụ, 2 bảng kỹ thuật và 1 bảng lịch sử. Trong 24 bảng có 147 cột, 23 PK, 39 FK, 10 UNIQUE và 4 chỉ mục duy nhất có điều kiện. Bỏ WebComposeMigration còn 23 bảng và 22 PK. HANG_HOA_HISTORY lưu nhiều phiên bản nên không dùng PK của bảng hiện hành [4].</p><table><thead><tr><th>Tình huống</th><th>Ràng buộc và giới hạn</th></tr></thead><tr><td>Chi nhánh và kho</td><td>UNIQUE trên KHO_HANG.MaChiNhanh giới hạn tối đa một kho. FK không ép mọi chi nhánh phải có kho.</td></tr><tr><td>Hóa đơn và dòng hàng</td><td>Một dòng tham chiếu hóa đơn. Riêng FK không bảo đảm hóa đơn có ít nhất một dòng.</td></tr><tr><td>Kho và hàng</td><td>TON_KHO có PK (MaKho, MaHangHoa). Mỗi cặp xuất hiện tối đa một lần.</td></tr><tr><td>Danh mục</td><td>MaDanhMucCha trỏ về DANH_MUC. Cần kiểm tra chu trình riêng.</td></tr></table><p>Hành động FK trong catalog là NO ACTION khi xóa hoặc cập nhật khóa đang được tham chiếu. SQL Server từ chối thao tác làm mất tham chiếu. Tên và cột đích chi tiết có trong hồ sơ 02 [4].</p>

## Rà soát chuẩn hóa và phương án loại

<p>Sinh viên tự xác định các phụ thuộc hàm, xét khóa ứng viên và chứng minh tối thiểu ba bảng. Hồ sơ này chưa kết luận toàn bộ schema đạt 3NF [1].</p><ul><li>TON_KHO. Thử giữ nguyên hàng nhưng đổi kho và ngược lại. Thuộc tính nào phụ thuộc vào cả cặp?</li><li>CHI_TIET_HOA_DON. Xét khóa kỹ thuật và cặp duy nhất. Giá bán có xác định được từ giá danh mục hôm nay không?</li><li>HANG_HOA. MaVach có thể NULL và không có UNIQUE. Cần căn cứ nào để coi một thuộc tính là khóa? Phân biệt hàng hiện hành với lịch sử.</li></ul><p>Với mỗi bảng, sinh viên ghi tập phụ thuộc, tính bao đóng, giải thích tính tối thiểu của khóa và kiểm tra từng phụ thuộc không tầm thường. Một mẫu dữ liệu chưa có trùng lặp không chứng minh được quy tắc.</p><p>Hai phương án cần cân nhắc là tính lại tồn từ sổ ở mọi lần bán và lấy giá hiện hành để dựng hóa đơn cũ. Cách thứ nhất tăng số lần đọc và đòi hỏi kiểm soát đồng thời. Cách thứ hai làm thay đổi chứng từ quá khứ. Core giữ số dư và đơn giá lúc bán. Q18–19 hỗ trợ phát hiện sai lệch số dư.</p>