# Hướng dẫn thiết kế và kiểm tra CSDL

Trạng thái: hướng dẫn, chưa phải ERD hoặc thiết kế đã nghiệm thu.
Nguồn: [DR](../requirements/11-data-requirements.md), [BR](../requirements/10-business-rules.md), [SRS](../requirements/SRS-v1.0.md).

## 1. Phân tích dữ liệu
| Nhóm DR | Câu hỏi cần tự giải quyết |
|---|---|
| 01–05 | Định danh chi nhánh, kho, danh mục, hàng, nhà cung cấp thế nào? Làm sao bảo đảm một kho mỗi chi nhánh và danh mục không có vòng lặp? |
| 06–09 | Phân biệt lô và lần nhập thế nào? Thiết kế lưu thời điểm xác nhận nhập tại kho hiện tại và lượng còn lại từng lần nhập thế nào (DEC-49)? Tồn và biến động đối chiếu thế nào? |
| 10–13 | Chứng từ và dòng hàng định danh thế nào? Xác nhận một lần bằng cách nào? |
| 14–16 | Ghi điều chỉnh lô trước khi xuất, giữ nguyên thông tin thực gửi và truy sai lệch đến đúng dòng hàng và lô như thế nào (DEC-50)? |
| 17–19 | Một dòng bán lấy nhiều lô thế nào? Giá lịch sử, thanh toán 0 đồng và chống xác nhận trùng ra sao? |
| 20–22 | Đối chiếu điểm với lịch sử, trả toàn hóa đơn, phân bổ hàng nhập lại và chống trả trùng thế nào? |
| 23–24 | Phạm vi chi nhánh, mật khẩu băm, nhật ký và quyền truy cập được lưu thế nào? |

## 2. Mẫu tự thực hiện
- ERD: ghi tên thực thể, thuộc tính, định danh, lực lượng và tính bắt buộc của từng quan hệ; ghi DR/BR liên quan. Kiểm tra đủ quan hệ 1–1, 1–n, n–n và thực thể yếu hoặc phân cấp theo đề.
- Mô hình quan hệ: ghi tên quan hệ, thuộc tính, khóa ứng viên, PK, FK, UNIQUE và quy tắc tham chiếu.
- Chuẩn hóa: tự liệt kê phụ thuộc hàm từ nghiệp vụ, khóa ứng viên, kiểm tra 1NF/2NF/3NF; chứng minh ít nhất ba quan hệ, kiểm tra nối không mất mát khi phân rã. Giải thích dữ liệu dư thừa nếu có.
- Từ điển: mỗi cột có tên, kiểu, NULL, DEFAULT, ràng buộc, ý nghĩa, ví dụ giả lập, DR/BR.
- Không chốt số bảng bằng số DR. Môi trường phát triển hiện tại dùng PostgreSQL 17 (DEC-05).

## 3. Cổng kiểm tra trước migration
- [ ] Đủ 24 DR, đối chiếu 40 BR và quyền theo chi nhánh.
- [ ] ERD và chuẩn hóa do sinh viên tự làm, có bằng chứng.
- [ ] Kiểm tra khóa, quan hệ, tính bắt buộc, vòng lặp danh mục, FK và chính sách xóa.
- [ ] Làm rõ FIFO nhiều lần nhập cùng lô, phân bổ bán và trả theo lô, hàng đang vận chuyển.
- [ ] Kiểm tra thanh toán 0, điểm, mốc tiếp nhận trả hàng, đối chiếu nhận hoặc hoàn tiền sau hoàn tác và cách phân biệt tồn thực tế với tồn có thể bán theo DEC-51 đến DEC-53.
- [ ] Rà soát thiết kế vật lý cho PostgreSQL 17 trước khi viết migration.
- [ ] Chạy migration trên DB sạch; kiểm tra seed, ràng buộc, backup/restore và ghi kết quả thực tế.
- [ ] Đối chiếu yêu cầu số bảng, số bản ghi và các yêu cầu kỹ thuật với slide giảng viên.
- [ ] Hoàn thiện chương 3 từ thiết kế thực tế.

Không đánh dấu đạt khi chưa kiểm tra. Không tự merge PR #8.
