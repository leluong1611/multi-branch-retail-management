# THIẾT KẾ ERD HỆ THỐNG QUẢN LÝ CHUỖI BÁN LẺ ĐA CHI NHÁNH

## Giới thiệu

Hệ thống quản lý chuỗi bán lẻ đa chi nhánh được xây dựng nhằm quản lý thông tin các chi nhánh, nhân viên, khách hàng, sản phẩm, nhà cung cấp, đơn hàng, kho hàng và thanh toán.

Mô hình ERD được sử dụng để mô tả các thực thể và mối quan hệ trong cơ sở dữ liệu.

## Danh sách thực thể

- Branch (Chi nhánh)
- Employee (Nhân viên)
- Customer (Khách hàng)
- Category (Danh mục sản phẩm)
- Product (Sản phẩm)
- Supplier (Nhà cung cấp)
- ProductSupplier (Liên kết sản phẩm - nhà cung cấp)
- Warehouse (Kho hàng)
- Inventory (Tồn kho)
- SalesOrder (Đơn hàng)
- OrderDetail (Chi tiết đơn hàng)
- Payment (Thanh toán)
- PurchaseOrder (Phiếu nhập hàng)
- PurchaseDetail (Chi tiết phiếu nhập)

Tổng số thực thể: 14

## Quan hệ 1 - 1

- SalesOrder và Payment

Một đơn hàng chỉ có một giao dịch thanh toán và một giao dịch thanh toán chỉ thuộc về một đơn hàng.

## Quan hệ 1 - N

- Branch và Employee

Một chi nhánh có nhiều nhân viên.

- Branch và Warehouse

Một chi nhánh có nhiều kho.

- Category và Product

Một danh mục có nhiều sản phẩm.

- Customer và SalesOrder

Một khách hàng có nhiều đơn hàng.

- Supplier và PurchaseOrder

Một nhà cung cấp có nhiều phiếu nhập hàng.

## Quan hệ N - N

- Product và Supplier

Một sản phẩm có thể được cung cấp bởi nhiều nhà cung cấp và một nhà cung cấp có thể cung cấp nhiều sản phẩm.

Bảng trung gian:

- ProductSupplier

- SalesOrder và Product

Một đơn hàng có nhiều sản phẩm và một sản phẩm có thể xuất hiện trong nhiều đơn hàng.

Bảng trung gian:

- OrderDetail

- Warehouse và Product

Một kho có nhiều sản phẩm và một sản phẩm có thể tồn tại ở nhiều kho khác nhau.

Bảng trung gian:

- Inventory

## Thực thể liên kết

- ProductSupplier
- OrderDetail
- Inventory
- PurchaseDetail

Các thực thể liên kết được sử dụng để xử lý các quan hệ nhiều - nhiều trong hệ thống.

## Kết luận

Mô hình ERD gồm 14 thực thể và đầy đủ các quan hệ 1-1, 1-N và N-N. Thiết kế này đáp ứng yêu cầu của hệ thống quản lý chuỗi bán lẻ đa chi nhánh và là cơ sở để chuyển đổi sang mô hình quan hệ ở bước tiếp theo.
