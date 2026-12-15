# CHUYỂN ĐỔI ERD SANG LƯỢC ĐỒ QUAN HỆ

BRANCH(branch_id, branch_name, address, phone)

EMPLOYEE(employee_id, branch_id, full_name, email, phone, position, salary)

CUSTOMER(customer_id, full_name, email, phone, address)

CATEGORY(category_id, category_name, description)

PRODUCT(product_id, category_id, product_name, price, description)

SUPPLIER(supplier_id, supplier_name, email, phone, address)

PRODUCT_SUPPLIER(product_id, supplier_id)

WAREHOUSE(warehouse_id, branch_id, warehouse_name)

INVENTORY(inventory_id, warehouse_id, product_id, quantity)

SALES_ORDER(order_id, customer_id, employee_id, order_date, total_amount, status)

ORDER_DETAIL(order_detail_id, order_id, product_id, quantity, unit_price)

PAYMENT(payment_id, order_id, payment_method, payment_date, amount)

PURCHASE_ORDER(purchase_id, supplier_id, employee_id, purchase_date)

PURCHASE_DETAIL(purchase_detail_id, purchase_id, product_id, quantity, unit_cost)
