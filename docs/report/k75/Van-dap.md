# Bảo vệ trong 15 phút

Mỗi slide 75 giây. Sinh viên luyện thao tác và giải thích bằng lời của mình.

## 1. Một đơn vị cuối, hai yêu cầu xuất

Bắt đầu từ câu hỏi nếu hai người cùng nhìn thấy tồn 1 thì ai được xuất.

Gợi ý trả lời. Mục tiêu là ghi đúng số lượng, giữ đúng giá và giải thích được từng giao dịch. SQL Server 2022   /   ASP.NET Core MVC   /   EF Core 10

## 2. Những gì hệ thống thực hiện

Mở PDF Use Case trang 1–2. Giải thích vì sao trả hàng và đổi điểm cần xác nhận.

Gợi ý trả lời. Quản trị, quản lý chuỗi, quản lý chi nhánh, nhân viên kho và bán hàng. 30 UC nguồn → 24 được ánh xạ, 2 kỹ thuật và 4 ngoài Core. Thanh toán giả lập, có tích điểm.

## 3. Ranh giới của ERD

Mở WebP. Sinh viên tự chỉ quan hệ và trình bày chứng minh 3NF cho ít nhất ba bảng.

Gợi ý trả lời. TON_KHO có khóa ghép MaKho và MaHangHoa. HANG_HOA_HISTORY giữ nhiều phiên bản. 39 khóa ngoại • 23 khóa chính toàn catalog. WebComposeMigration chỉ theo dõi triển khai.

## 4. Điều gì giữ dữ liệu nhất quán?

Nêu ranh giới CHECK, FK và giao dịch qua ví dụ thanh toán lỗi 547.

Gợi ý trả lời. Thủ tục xác nhận xuất chỉ trừ khi đủ hàng. Thiếu một dòng thì cả giao dịch thất bại. Trigger ghi điểm khi hoàn tất hóa đơn. Trigger còn lại ghi nhật ký thay đổi giá.

## 5. Một lỗi tổng hợp doanh thu

Chỉ ra GROUP BY và phép nối ba bảng. Mở Q04-results.txt.

Gợi ý trả lời. Hai chi nhánh cùng tên bị gom chung trong Q04. Mã chi nhánh phân biệt đơn vị. Hóa đơn nháp 800 bị loại. Dữ liệu Perf trả 5 mã chi nhánh sau sửa.

## 6. Ba truy vấn giảm số trang đọc

Mở plan trước và sau. Lấy trung vị lượt 2–4. Hóa đơn vẫn 2 ms và 0 ms là độ phân giải phép đo.

Gợi ý trả lời. Hóa đơn     177 → 16        Dòng bán     648 → 10 Sổ kho     1.124 → 5        Thời gian     9 → 0 ms

## 7. Vì sao CHECK chưa đủ?

Đây là phản ví dụ lab. So sánh với thủ tục có điều kiện.

Gợi ý trả lời. Trong Race, A và B cùng đọc 1. Cả hai cùng ghi lại 0. Tổng bán là 2. UPDATE có điều kiện kiểm tra lượng còn trong lúc ghi. Số dòng bị tác động quyết định có thể hoàn tất hay không.

## 8. Hai phiếu xuất cùng tranh HH001

Đọc outbound.txt theo timestamp. Phân biệt lỗi 51005 khi xuất và 51205 khi bán.

Gợi ý trả lời. Phiên 71 giữ khóa 5 giây. Phiên 81 phải chờ và nhận 51005 sau khi PX1 commit. Một biến động −1 • Tồn KH01 còn 0 • Không xuất trùng

## 9. Giá lịch sử và đơn giá chứng từ

Đọc price.log và lý giải vì sao không dựng lại hóa đơn bằng giá hôm nay.

Gợi ý trả lời. HANG_HOA lưu phiên bản theo thời gian hệ thống. AS OF dùng mốc UTC. Đơn giá đã bán vẫn 4.500 đồng sau khi thay đổi giá danh mục.

## 10. Ngăn truy cập và khôi phục sai sót

Mở bằng chứng phục hồi. Không chạy thao tác xóa trên demo.

Gợi ý trả lời. db_readonly đọc danh mục công khai. Đọc trực tiếp TON_KHO bị từ chối với lỗi 229. Fixture riêng đã qua backup, xóa dòng thử, restore sang catalog khác và CHECKDB.

## 11. Từ controller đến kiểm thử

Nêu rõ kết quả kế thừa. Giải thích ExecuteSqlInterpolatedAsync và SQL tham số hóa.

Gợi ý trả lời. Sáu đường gọi CORE-09 đến CORE-14 đi qua EF Core và thủ tục có tham số. Clone 12348b8 • Compose 5121 • Swagger • Đăng nhập 5 vai trò

## 12. Kết luận và giới hạn

Tổng kết tình huống đầu. Khai báo AI và chuẩn bị mở SQL khi giảng viên yêu cầu.

Gợi ý trả lời. Kết quả cho bộ Perf và lab độc lập. Phạm vi Core chưa có trả hàng, đổi điểm hoặc phân bổ FEFO. Hồ sơ kiểm chứng • Báo cáo chương 5–7 và thư mục evidence

## Thực hành tại chỗ

Đổi điều kiện Q04 để chỉ lấy một mã chi nhánh. Dự đoán ảnh hưởng nếu bỏ điều kiện đủ tồn. Đọc cột INCLUDE và giải thích một trường hợp vẫn chọn Scan. Tự tính bao đóng khóa, chỉ ra một phản ví dụ phụ thuộc hàm và giải thích giới hạn của UNIQUE có lọc.

## Bổ sung 021

Giải thích vì sao CHECK chấp nhận cách viết khác hoa thường và migration phải so byte. Trình bày sổ 5 cột, sự khác nhau giữa chiếu nghiệp vụ và PERIOD. Chỉ rõ bằng chứng clone cũ và năm ca chạy riêng trên 021.

**Mốc nghiệm thu 021.** Dùng kết quả 20/20 HTTP trên cổng 5122 và 28/28 Testcontainers mới. Phân biệt với bằng chứng 020 tại 5121. Bảng kỹ thuật WebComposeMigration tạo chênh lệch 2 cột và 1 PK giữa catalog với ERD.
