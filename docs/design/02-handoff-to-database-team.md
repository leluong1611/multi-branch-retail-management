# Bàn giao cho nhóm công việc thiết kế CSDL

Đọc [SRS v1.0](../requirements/SRS-v1.0.md), [DR](../requirements/11-data-requirements.md), [BR](../requirements/10-business-rules.md) và [ma trận quyền](../requirements/12-permission-matrix.md).

1. Tự phân tích thực thể, thuộc tính, định danh và quan hệ từ 24 DR; không coi 24 DR là 24 bảng.
2. Tự vẽ ERD, kiểm tra lực lượng quan hệ, thực thể yếu hoặc phân cấp.
3. Chuyển sang mô hình quan hệ, chứng minh 3NF và phụ thuộc hàm.
4. Lập từ điển dữ liệu, đối chiếu FR, BR, DR.
5. Đối chiếu thiết kế với DEC-49 đến DEC-53, đặc biệt là lần nhập, lô thực gửi, mốc tiếp nhận trả hàng, bằng chứng đối chiếu độc lập và tồn có thể bán. Kiểm tra thêm phân bổ bán theo lô và điểm thưởng.
6. Sau review thiết kế mới tạo migration và dữ liệu mẫu.

Sinh viên tự thực hiện ERD và chuẩn hóa. AI chỉ hướng dẫn và rà soát. Môi trường phát triển hiện tại dùng PostgreSQL 17 (DEC-05). PR #8 còn chờ review theo yêu cầu của giảng viên. Chưa có người review và không tự merge.
