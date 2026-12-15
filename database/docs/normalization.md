# CHUẨN HÓA DỮ LIỆU ĐẾN 3NF

## Dữ liệu ban đầu

ORDER(
order_id,
customer_name,
customer_phone,
product_name,
quantity,
price
)

## Chuẩn 1NF

Mỗi thuộc tính chỉ chứa một giá trị đơn.

## Chuẩn 2NF

Tách dữ liệu khách hàng và sản phẩm khỏi bảng đơn hàng.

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

## Chuẩn 3NF

Loại bỏ phụ thuộc bắc cầu.

Ví dụ:

EMPLOYEE(
employee_id,
branch_name,
branch_address
)

Tách thành:

BRANCH(
branch_id,
branch_name,
branch_address
)

EMPLOYEE(
employee_id,
branch_id
)

## Kết luận

Hệ thống đạt chuẩn 3NF, giảm dư thừa dữ liệu và tăng tính nhất quán.
