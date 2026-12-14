# CHUẨN HÓA DỮ LIỆU ĐẾN 3NF

## Giới thiệu

Chuẩn hóa dữ liệu là quá trình tổ chức dữ liệu trong cơ sở dữ liệu nhằm giảm dư thừa dữ liệu, tránh bất nhất dữ liệu và tăng hiệu quả quản lý.

Trong hệ thống quản lý chuỗi bán lẻ đa chi nhánh, dữ liệu được chuẩn hóa đến chuẩn 3NF (Third Normal Form).

## Dữ liệu ban đầu

Ban đầu dữ liệu đơn hàng có thể được lưu như sau:

ORDER(
order_id,
customer_name,
customer_phone,
product_name,
quantity,
price
)

Bảng trên tồn tại nhiều dữ liệu lặp lại và có nguy cơ gây dư thừa dữ liệu.

## Chuẩn 1NF

Điều kiện:

- Mỗi cột chỉ chứa một giá trị đơn.
- Không có nhóm thuộc tính lặp.

Ví dụ:

ORDER(
order_id,
customer_name,
customer_phone,
product_name,
quantity,
price
)

Dữ liệu đã ở dạng nguyên tử.

## Chuẩn 2NF

Điều kiện:

- Đạt chuẩn 1NF.
- Không tồn tại phụ thuộc bộ phận vào khóa chính.

Thực hiện tách bảng:

CUSTOMER(
customer_id,
customer_name,
customer_phone
)

PRODUCT(
product_id,
product_name,
price
)

ORDER(
order_id,
customer_id
)

ORDER_DETAIL(
order_id,
product_id,
quantity
)

Kết quả:

Thông tin khách hàng và sản phẩm không còn bị lặp lại trong nhiều đơn hàng.

## Chuẩn 3NF

Điều kiện:

- Đạt chuẩn 2NF.
- Không tồn tại phụ thuộc bắc cầu.

Ví dụ:

EMPLOYEE(
employee_id,
employee_name,
branch_name,
branch_address
)

Có phụ thuộc:

employee_id
→ branch_name
→ branch_address

Tách thành:

BRANCH(
branch_id,
branch_name,
branch_address
)

EMPLOYEE(
employee_id,
branch_id,
employee_name
)

Kết quả:

Loại bỏ hoàn toàn phụ thuộc bắc cầu.

## Các bảng sau khi chuẩn hóa

- Branch
- Employee
- Customer
- Category
- Product
- Supplier
- ProductSupplier
- Warehouse
- Inventory
- SalesOrder
- OrderDetail
- Payment
- PurchaseOrder
- PurchaseDetail

Tổng số bảng: 14

## Kết luận

Cơ sở dữ liệu đã được chuẩn hóa đến chuẩn 3NF.

Lợi ích:

- Giảm dư thừa dữ liệu.
- Tăng tính nhất quán.
- Dễ mở rộng.
- Dễ bảo trì.
- Đáp ứng yêu cầu thiết kế cơ sở dữ liệu cho hệ thống quản lý chuỗi bán lẻ đa chi nhánh.
