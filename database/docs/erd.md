# THIẾT KẾ ERD

## Danh sách thực thể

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

Tổng cộng 14 thực thể.

## Quan hệ 1-1

SalesOrder - Payment

## Quan hệ 1-N

Branch - Employee
Category - Product
Customer - SalesOrder

## Quan hệ N-N

Product - Supplier
SalesOrder - Product
Warehouse - Product
