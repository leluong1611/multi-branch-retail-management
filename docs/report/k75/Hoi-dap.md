# 26 câu hỏi và đáp án gợi ý

## 1. Vì sao 23 bảng trên ERD nhưng catalog có 24?

WebComposeMigration là nhật ký triển khai của Compose. Bỏ bảng này giảm hai cột và một PK. HANG_HOA_HISTORY vẫn còn vì lưu phiên bản hệ thống.

## 2. 39 FK có tương đương 39 cột FK không?

Không. FK_BDK_TONKHO dùng cả MaKho và MaHangHoa. Đếm ràng buộc trong sys.foreign_keys, rồi đọc các thành phần theo thứ tự trong sys.foreign_key_columns.

## 3. Một chi nhánh có bắt buộc một kho không?

FK từ kho và UNIQUE trên MaChiNhanh giới hạn mỗi chi nhánh tối đa một kho. Muốn mọi chi nhánh có kho cần kiểm tra quy trình tạo và đối chiếu chi nhánh chưa có kho.

## 4. Quan hệ n–n thể hiện ở đâu?

Một kho có nhiều mặt hàng và một mặt hàng có thể ở nhiều kho. TON_KHO lưu số lượng cho từng cặp. PK ghép ngăn tạo hai dòng cùng cặp.

## 5. FK tự tham chiếu có ngăn chu trình không?

FK giúp bảo đảm mã cha tồn tại. Chu trình A → B → A vẫn có thể tham chiếu đến hai mã hợp lệ. Cần kiểm tra chuỗi tổ tiên khi đổi cha.

## 6. Dữ liệu hiện tại không trùng có chứng minh khóa không?

Không. Phải dựa trên ràng buộc và quy tắc cho mọi trạng thái hợp lệ, kiểm tra bao đóng và tính tối thiểu. Với MaVach cần xét cả NULL lẫn UNIQUE.

## 7. Tiêu chí chính xác của 3NF là gì?

Với mỗi phụ thuộc không tầm thường X → A, X là siêu khóa hoặc A là thuộc tính thuộc một khóa ứng viên. Phải xét cả khóa khác PK. Áp dụng trên phiếu tự làm.

## 8. Số dư có tự động vi phạm 3NF không?

Cần chỉ ra phụ thuộc vi phạm trong cùng quan hệ. Số dư lưu sẵn tạo yêu cầu đồng bộ với sổ. Q18 và Q19 kiểm tra sự khớp giữa hai nguồn.

## 9. Vì sao hóa đơn cũ giữ đơn giá?

Giá chốt lúc bán là dữ kiện giao dịch. Ghép hóa đơn cũ với giá hiện tại sẽ làm thay đổi số tiền lịch sử. Temporal cho biết giá danh mục tại mốc cần tra.

## 10. Q04 sai thế nào?

Hai mã trùng tên bị gộp. Nhóm theo mã và tên giữ mức chi tiết chi nhánh. Hai khoản 10 và 5 thuộc mã 1, 30 thuộc mã 2, khoản 800 của hóa đơn nháp bị loại.

## 11. Điều kiện WHERE có thể làm hỏng LEFT JOIN thế nào?

Lọc cột của bảng phải bằng phép bằng trong WHERE loại dòng NULL. Q03 đặt điều kiện hoàn tất trong ON rồi đếm khóa phía phải để tìm hàng chưa bán.

## 12. Q10 dùng hai NOT EXISTS để làm gì?

Loại mặt hàng có ít nhất một kho hoạt động mà hàng ấy không có tồn dương. EXISTS ngoài tránh trả mọi hàng khi không có kho hoạt động.

## 13. Tại sao lấy trung vị?

Bỏ lượt làm nóng và dùng giá trị giữa của ba lượt còn lại để giảm ảnh hưởng của một quan sát bất thường. Mẫu nhỏ và tải nền vẫn giới hạn kết luận.

## 14. Index Seek có luôn nhanh hơn Scan?

Không. Khi trả nhiều dòng hoặc phải tra cứu thêm, Scan có thể rẻ hơn. Đối chiếu số dòng, logical reads, CPU và elapsed trên cùng dữ liệu.

## 15. Vì sao chỉ mục kho có thứ tự kho, hàng, thời gian?

Hai điều kiện bằng nhau thu hẹp vùng tìm kiếm, sau đó đọc theo khoảng thời gian. INCLUDE cung cấp dữ liệu trả về và làm tăng chi phí duy trì khi ghi.

## 16. CHECK không âm bỏ sót lỗi gì?

Hai phiên có thể cùng đọc 1 rồi cùng ghi 0, trong khi tổng bán là 2. CHECK chỉ nhìn giá trị của dòng, nên cần điều kiện đủ hàng ngay tại UPDATE.

## 17. Phân biệt 51005 và 51205?

51005 ở đường xác nhận phiếu xuất khi cập nhật không đủ dòng. 51205 ở đường thanh toán thiếu hàng. Hai ca dùng hai loại chứng từ và hai thử nghiệm khác nhau.

## 18. Tại sao PX2 còn nháp?

PX2 chờ khóa ghi của PX1. Sau commit, tồn còn 0 nên cập nhật có điều kiện không đủ số dòng. Thủ tục phát lỗi và giao dịch không hoàn tất.

## 19. Nếu đơn có ba mặt hàng và một hàng thiếu?

Kiểm tra số dòng đã cập nhật so với số dòng cần xử lý. Phát lỗi để hoàn tác giao dịch, tránh trừ một phần. Khi bảo vệ cần chỉ đúng khối xử lý lỗi.

## 20. Rollback lỗi 547 chứng minh gì?

Phương thức thanh toán sai vi phạm CHECK. Các đại lượng quan sát trước và sau trùng nhau. Thử nghiệm này không kiểm chứng hoàn tiền qua nhà cung cấp ngoài.

## 21. AS OF lấy mốc nào?

Dùng UTC cho thời gian hệ thống. SQL Server xét phiên bản có thời điểm bắt đầu không sau mốc hỏi và thời điểm kết thúc sau mốc đó.

## 22. Tại sao có cả role web và role SQL?

Role web quyết định hành vi và phạm vi chi nhánh. Role SQL giới hạn đối tượng mà tài khoản kết nối được phép truy cập. Lỗi 229 chứng minh một lệnh cụ thể bị từ chối.

## 23. EF Core tham gia ở đâu?

Controller dùng RetailDbContext.Database và lệnh nội suy có tham số. SqlQuery ánh xạ kết quả, ExecuteSqlInterpolatedAsync gọi thủ tục. Không đồng nhất với SaveChanges thuần.

## 24. Swagger có chứng minh API đúng không?

Swagger mô tả hợp đồng. Smoke xác nhận các operation và một số luồng. Phải kiểm quyền, đầu vào sai và tác động lên dữ liệu riêng.

## 25. VERIFYONLY đủ cho backup chưa?

Cần restore sang catalog riêng, kiểm tra dòng fixture đã xóa và chạy CHECKDB để có căn cứ về khả năng dùng lại dữ liệu.

## 26. Nếu hỏi nội dung AI hỗ trợ thì trả lời thế nào?

Nêu đúng phần công cụ đã hỗ trợ ở bản khai, chỉ ra nguồn dữ liệu, giải thích kết quả và tự sửa một truy vấn. Không nhận nội dung chưa tự làm là đóng góp cá nhân.