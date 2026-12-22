# SRS v1.0 – CHUỖI BÁN LẺ ĐA CHI NHÁNH

> Tài liệu Core hiện hành · [ERD Retail Core](../design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

Bản đặc tả chờ review trên PR #8 theo yêu cầu của giảng viên. Một sinh viên thực hiện toàn bộ năm nhóm công việc. Chưa có người review và chưa được đánh dấu review hoàn thành. Không tự merge PR #8. Mô hình cửa hàng tiện lợi, mỗi chi nhánh một kho, CSDL tập trung.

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
- [8. DANH SÁCH USE CASE](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/08-use-case-list.md)
- [9. ĐẶC TẢ CHI TIẾT USE CASE](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md)
- [10. QUY TẮC NGHIỆP VỤ](10-business-rules.md)
- [11. YÊU CẦU DỮ LIỆU](11-data-requirements.md)
- [12. MA TRẬN PHÂN QUYỀN](12-permission-matrix.md)
- [13. MA TRẬN TRUY VẾT](13-traceability-matrix.md)
- [14. TIÊU CHÍ NGHIỆM THU](14-acceptance-criteria.md)

## Tổng hợp

5 Actor, 15 quy trình, 18 chính sách và bổ sung, 36 FR, 15 NFR, 30 UC, 40 BR, 24 DR, 15 PER. Kế hoạch kiểm tra gồm 30 TC, 15 TN, 10 TP và kiểm tra bổ sung. Chưa có kết quả chạy thực tế.

## Bàn giao thiết kế

Sinh viên tự vẽ Use Case, ERD và chứng minh chuẩn hóa. AI chỉ hướng dẫn và rà soát ERD, chuẩn hóa. Áp dụng DEC-49 đến DEC-53 trong [nhật ký quyết định](00-decisions.md) khi thiết kế dữ liệu lô, chuyển kho, trả hàng, đối chiếu thanh toán và cảnh báo tồn. Cấu trúc bảng và cơ chế lưu bằng chứng đối chiếu sẽ được xác định ở giai đoạn thiết kế. Các yêu cầu kỹ thuật và sản phẩm bàn giao trong slide giảng viên vẫn bắt buộc.

## Môi trường phát triển

Đã chốt PostgreSQL 17 cho môi trường phát triển hiện tại (DEC-05). PostgreSQL 17.12 đã được cài đặt và kết nối thành công với DBeaver. Xem [môi trường phát triển trong README](../../README.md#môi-trường-phát-triển) để biết trạng thái các công cụ. Backend, Frontend và ORM chưa chốt. Chưa có bằng chứng giảng viên phê duyệt lựa chọn công nghệ.
