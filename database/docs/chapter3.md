# CHƯƠNG 3: THIẾT KẾ CƠ SỞ DỮ LIỆU

## 3.1 Phân tích yêu cầu dữ liệu

Mô tả các đối tượng quản lý:
- Chi nhánh
- Nhân viên
- Khách hàng
- Sản phẩm
- Nhà cung cấp
- Kho hàng

## 3.2 Thiết kế ERD

Hệ thống gồm 14 thực thể.

Quan hệ:
- 1-1
- 1-N
- N-N

## 3.3 Lược đồ quan hệ

Mô hình ERD được chuyển đổi thành 14 bảng dữ liệu.

## 3.4 Chuẩn hóa dữ liệu

Tiến hành chuẩn hóa đến mức 3NF.

## 3.5 Thiết kế ràng buộc

Sử dụng:
- PRIMARY KEY
- FOREIGN KEY
- UNIQUE
- NOT NULL
- CHECK
- DEFAULT

## 3.6 Sinh dữ liệu kiểm thử

- 10000 giao dịch
- 100000 bản ghi tồn kho

## 3.7 Backup và Restore

Thực hiện sao lưu và phục hồi cơ sở dữ liệu bằng PostgreSQL.
