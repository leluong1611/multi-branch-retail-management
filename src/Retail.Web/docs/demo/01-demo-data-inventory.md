# Kiểm kê ngày 14/12/2026

Số liệu chốt sau tạo demo, trước thao tác nghiệm thu. Đơn vị tiền là đồng. [Nguồn SQL](../../scripts/demo/inventory.sql) và [kết quả](logs/inventory.txt).

| Bảng | Số dòng |
| --- | --- |
| BIEN_DONG_KHO | 26348 |
| CHENH_LECH_CHUYEN_KHO | 20 |
| CHI_NHANH | 5 |
| CHI_TIET_CHUYEN_KHO | 75 |
| CHI_TIET_HOA_DON | 23518 |
| CHI_TIET_PHIEU_NHAP | 2625 |
| CHI_TIET_PHIEU_XUAT | 75 |
| DANH_MUC | 12 |
| HANG_HOA | 105 |
| HANG_HOA_HISTORY | 8 |
| HOA_DON | 6699 |
| KHACH_HANG | 500 |
| KHO_HANG | 5 |
| LICH_SU_DIEM | 4678 |
| NHA_CUNG_CAP | 15 |
| NHAT_KY_HE_THONG | 5 |
| PHIEU_CHUYEN_KHO | 75 |
| PHIEU_NHAP | 250 |
| PHIEU_XUAT | 75 |
| TAI_KHOAN | 30 |
| THANH_TOAN | 6699 |
| TON_KHO | 525 |
| VAI_TRO | 5 |
| WebComposeMigration | 18 |

## Bán hàng

| Mã | Chi nhánh | Hóa đơn | HĐ thành viên | Doanh thu | Điểm |
| --- | --- | --- | --- | --- | --- |
| CN01 | Retail Cầu Giấy | 1.261 | 861 | 100.394.000 | 6.363 |
| CN02 | Retail Thanh Xuân | 1.449 | 1.014 | 117.482.000 | 7.727 |
| CN03 | Retail Hà Đông | 1.617 | 1.122 | 127.945.000 | 8.405 |
| CN04 | Retail Đống Đa | 1.092 | 799 | 89.866.500 | 6.198 |
| CN05 | Retail Nam Từ Liêm | 1.280 | 882 | 104.387.500 | 6.707 |
| Tổng | 5 chi nhánh | 6.699 | 4.678 | 540.075.000 | 35.400 |

2.021 hóa đơn khách lẻ. 500 thành viên đều có giao dịch. Thành viên tích nhiều nhất 246 điểm. 3.998 lần thu tiền mặt đạt 319.809.500 đồng và 2.701 lần chuyển khoản mô phỏng đạt 220.265.500 đồng. Trung bình 131 ngày trong tuần đạt khoảng 2.549.721 đồng/ngày và 53 ngày cuối tuần đạt 3.887.953 đồng/ngày.

| Tháng | Hóa đơn | Doanh thu |
| --- | --- | --- |
| 2026-06 | 632 | 51.409.000 |
| 2026-07 | 1.100 | 87.975.000 |
| 2026-08 | 1.156 | 91.898.500 |
| 2026-09 | 1.065 | 86.320.000 |
| 2026-10 | 1.126 | 90.688.500 |
| 2026-11 | 1.107 | 91.123.000 |
| 2026-12 | 513 | 40.661.000 |

Tháng 6 và tháng 12 chỉ tính một phần tháng. Cửa sổ sáu tháng có giao dịch trên 184 ngày lịch.

## Tồn kho

| Kho | Tổng đơn vị | Mã hết | Mã còn 1–5 | Tồn lớn nhất |
| --- | --- | --- | --- | --- |
| KH01 | 6750 | 1 | 1 | 104 |
| KH02 | 6527 | 1 | 1 | 95 |
| KH03 | 6560 | 1 | 1 | 99 |
| KH04 | 6702 | 1 | 1 | 99 |
| KH05 | 6497 | 1 | 1 | 95 |

Tổng 33.036 đơn vị. Có 5 phiếu nháp, 5 đang chuyển, 5 chờ xử lý và 60 hoàn tất. Trong nhóm hoàn tất có 45 nhận đủ, 15 nhận thiếu một đơn vị. Không sinh phiếu hủy do luồng chuyển hiện có không có thủ tục hủy.

| Mã hàng | Tên | Đã bán |
| --- | --- | --- |
| HH007 | Mì ly hải sản | 790 |
| HH001 | Mì tôm chua cay | 760 |
| HH004 | Mì hải sản | 757 |
| HH078 | Sữa đặc 380g | 183 |
