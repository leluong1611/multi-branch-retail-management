# SRS v1.0 – CHUỖI BÁN LẺ ĐA CHI NHÁNH

Bản đặc tả hoàn thiện để nhóm review trên PR #8. Chưa merge main. Mô hình cửa hàng tiện lợi, mỗi chi nhánh một kho, CSDL tập trung.

## Cách sử dụng

Bản SRS được tổ chức theo các file dưới đây để không phải duy trì hai bản nội dung trùng nhau. Các file cùng nhánh là nội dung chính thức của bản đặc tả. Nhật ký quyết định ghi các bổ sung mới nhất; ma trận phân quyền quy định quyền cụ thể.

- [Nhật ký quyết định](00-decisions.md)
- [1. XÁC ĐỊNH BÀI TOÁN](01-problem-statement.md)
- [2. MỤC TIÊU HỆ THỐNG](02-system-objectives.md)
- [3. PHẠM VI HỆ THỐNG](03-system-scope.md)
- [4. QUY TRÌNH NGHIỆP VỤ](04-business-processes.md)
- [5. XÁC ĐỊNH TÁC NHÂN](05-actors.md)
- [6. YÊU CẦU CHỨC NĂNG](06-functional-requirements.md)
- [7. YÊU CẦU PHI CHỨC NĂNG](07-non-functional-requirements.md)
- [8. DANH SÁCH USE CASE](08-use-case-list.md)
- [9. ĐẶC TẢ CHI TIẾT USE CASE](09-use-case-specifications.md)
- [10. QUY TẮC NGHIỆP VỤ](10-business-rules.md)
- [11. YÊU CẦU DỮ LIỆU](11-data-requirements.md)
- [12. MA TRẬN PHÂN QUYỀN](12-permission-matrix.md)
- [13. MA TRẬN TRUY VẾT](13-traceability-matrix.md)
- [14. TIÊU CHÍ NGHIỆM THU](14-acceptance-criteria.md)

## Tổng hợp

5 Actor, 15 quy trình, 18 chính sách và bổ sung, 36 FR, 15 NFR, 30 UC, 40 BR, 24 DR, 15 PER. Kế hoạch kiểm tra gồm 30 TC, 15 TN, 10 TP và kiểm tra bổ sung. Chưa có kết quả chạy thực tế.

## Bàn giao thiết kế

Nhóm tự vẽ Use Case, ERD và chứng minh chuẩn hóa. AI chỉ hướng dẫn và rà soát ERD, chuẩn hóa. Chưa chốt cấu trúc bảng, cách theo dõi nhiều lần nhập cùng lô, công nghệ backend/frontend và hệ quản trị CSDL (PostgreSQL đang đề xuất). Các yêu cầu kỹ thuật và sản phẩm bàn giao trong slide giảng viên vẫn bắt buộc. Không tự merge; nhóm review trước khi gộp main.
