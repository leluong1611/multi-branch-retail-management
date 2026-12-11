# Rà soát phụ thuộc ERD hiện hành

Căn cứ 14-data-dictionary.md trên nhánh simplify/core-system (35 bảng, 218 cột theo tài liệu) và các đề xuất 16–18 trong requirements. Đây là rà soát tác động, không phải ERD mới hay lệnh xóa bảng.

| Nhóm phụ thuộc hiện hành | Vấn đề cần giải quyết nếu tinh gọn |
|---|---|
| LO_HANG | HANG_HOA có loại quản lý hạn; TON_KHO và chi tiết nhập/xuất/chuyển tham chiếu khóa ghép hàng/lô; lịch sử đổi lô có hai tham chiếu lô. |
| PHAN_BO_XUAT_KHO, PHAN_BO_CHUYEN_KHO, PHAN_BO_BAN_HANG | BIEN_DONG_KHO tham chiếu các cặp phân bổ; bỏ phân bổ đòi hỏi cơ chế truy vết chứng từ thay thế. |
| TON_KHO | Khóa hiện tại MaLanNhan; tham chiếu chi tiết nhập, chuyển, lô và phân bổ trả. Không thể chỉ bỏ cột lô mà giữ nguyên ý nghĩa khóa và các thủ tục. |
| DINH_MUC_TON_KHO | Phụ thuộc chi nhánh/hàng; rà soát báo cáo, view, seed, test ngưỡng. |
| KIEM_DEM_CHUYEN_KHO, LICH_SU_DOI_LO_CHUYEN_KHO, CHENH_LECH_CHUYEN_KHO | Chi tiết chuyển có FK lần kiểm đếm chốt; giữ bằng chứng số thực gửi/nhận và người xử lý sai lệch. |
| PHIEU_TRA_HANG, CHI_TIET_TRA_HANG, PHAN_BO_TRA_HANG | TON_KHO, LICH_SU_DIEM, DOI_SOAT_GIAO_DICH phụ thuộc nghiệp vụ trả. Rà soát trigger và báo cáo doanh thu. |
| DOI_SOAT_GIAO_DICH | THANH_TOAN tham chiếu đối soát; chỉ đơn giản hóa khi thanh toán hoàn toàn giả lập, không có tiền thật ngoài transaction. |
| QUYEN_HAN, VAI_TRO_QUYEN | Nếu dùng vai trò cố định, phải thay thế kiểm tra quyền và giữ giới hạn chi nhánh, least privilege ở CSDL. |
| HANG_HOA, CHI_TIET_HOA_DON | Bảo toàn giá tại thời điểm bán và yêu cầu temporal SQL Server. |

## Tiêu chí nghiệm thu thiết kế sinh viên
- Mỗi bảng hiện có được phân loại giữ/sửa/bỏ có lý do nghiệp vụ và ánh xạ DR/BR; kiểm kê bảng kỹ thuật riêng.
- Kiểm tra khóa ứng viên, phụ thuộc hàm, 3NF, quan hệ 1–1, 1–n, n–n và phân cấp.
- Truy vết từng biến động kho đến chứng từ, không tạo FK mồ côi; xác nhận nhập/xuất/chuyển/bán không lặp hiệu ứng.
- Bảo toàn kiểm soát tồn âm khi đồng thời, lịch sử giá, trigger điểm và audit.
- Kiểm kê migration, procedure, function, view, trigger, seed, test và báo cáo phụ thuộc trước khi thay đổi schema.
- Sinh viên tự thiết kế ERD và chuẩn hóa, AI rà soát kết quả. Không DROP hoặc sửa CSDL PostgreSQL đã sao lưu; SQL Server là triển khai riêng.

## Trạng thái
Đã rà soát các đích FK được ghi trong từ điển dữ liệu; chưa kiểm kê toàn bộ mã SQL thực thi. Chưa xác minh hướng dẫn riêng mục 5 của giảng viên; bỏ lô/hạn dùng vẫn có điều kiện. Chưa có ERD mới, chưa chạy migration hay test. Không tuyên bố hoàn thành thiết kế.
