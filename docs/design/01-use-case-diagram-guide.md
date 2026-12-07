# HƯỚNG DẪN VẼ SƠ ĐỒ USE CASE

Dựa trên SRS v1.0, danh sách UC và ma trận phân quyền. Dùng diagrams.net để nhóm vẽ và chỉnh sửa.

| Sơ đồ | Nội dung |
|---|---|
| UCD-00 | Tổng quan 6 nhóm chức năng |
| UCD-01 | UC-01 đến UC-06 |
| UCD-02 | UC-07 đến UC-11 |
| UCD-03 | UC-12 đến UC-17 |
| UCD-04 | UC-18 đến UC-21 |
| UCD-05 | UC-22 đến UC-28 |
| UCD-06 | UC-29 đến UC-30 |

## Cách vẽ

- Actor đặt ngoài ranh giới hệ thống; Use Case hình elip bên trong.
- Dùng đường liên kết thường giữa Actor và Use Case. Quyền chỉ xem ghi chú trên đường nối; xem [ma trận phân quyền](../requirements/12-permission-matrix.md).
- Sơ đồ tổng quan chỉ minh họa nhóm chức năng, không bổ sung UC mới. Tên và mã UC chi tiết theo [danh sách](../requirements/08-use-case-list.md).
- UC-27 «extend» UC-23, mũi tên nét đứt hướng về UC-23. Không thêm Include nếu chưa có căn cứ. Trigger tích điểm nằm trong UC-23.
- UC-21: nhân viên kho ghi sai lệch, quản lý chi nhánh nhận xác nhận hao hụt. UC-25: nhân viên bán hàng xử lý thông thường, quản lý chi nhánh xử lý ngoại lệ.
- UC-06 có thể thực hiện bằng công cụ hoặc script.
- Không đưa khách hàng, nhà cung cấp, ngân hàng hoặc CSDL vào danh sách Actor.

## Bàn giao

Lưu file use-case.drawio (7 trang) và ảnh xuất từ sơ đồ trong docs/design/. Kiểm tra đủ 5 Actor, 30 UC, quyền xem và thao tác, hướng Extend. Nhóm review trước khi merge. Đây là hướng dẫn, chưa phải file sơ đồ hoàn chỉnh.
