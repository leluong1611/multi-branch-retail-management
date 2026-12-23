# Bộ câu hỏi vấn đáp — Phần SQL, View/Function & Hiệu năng (Mạnh)

Dùng để tự bảo vệ phần **Issue #5** trên **Retail Core 021**. Mọi con số dưới đây đều trích từ bằng chứng thật trong repository.

---

### 1. Vì sao `Q03` phải đặt `a.TrangThai = 'HOAN_TAT'` trong mệnh đề `ON` mà không đặt trong `WHERE`?
**Trả lời**: `LEFT JOIN` giữ lại mọi mặt hàng kể cả khi không khớp `HOA_DON`. Nếu đặt `a.TrangThai = 'HOAN_TAT'` trong `WHERE`, các dòng không có hóa đơn (hoặc chỉ có hóa đơn `NHAP`/`HUY`) sẽ mang `a.TrangThai = NULL` và bị `WHERE` loại bỏ — biến `LEFT JOIN` thành `INNER JOIN`. Đặt trong `ON` giúp chỉ ghép hóa đơn `HOAN_TAT`, còn hàng chỉ có nháp vẫn được giữ với `a.MaHoaDon = NULL`, nên `HAVING COUNT(a.MaHoaDon) = 0` bắt đúng. *(Chứng minh: **TC01 PASS**).*

### 2. Tại sao `Q09` dùng `NOT EXISTS` thay vì `NOT IN`?
**Trả lời**: Hóa đơn bán cho khách vãng lai có `MaKhachHang IS NULL`. Với `NOT IN`, chỉ cần tập con trả về **một giá trị `NULL`**, SQL Server đánh giá logic 3 giá trị (`x <> 1 AND x <> NULL` → `UNKNOWN`), làm cả truy vấn trả về **0 dòng**. `NOT EXISTS` chỉ kiểm tra có dòng khớp hay không (TRUE/FALSE) và dừng sớm ngay khi thấy dòng đầu tiên. *(Chứng minh: **TC06 PASS**).*

### 3. Trong `Q10` (phép chia quan hệ), nếu bỏ điều kiện `EXISTS (SELECT 1 FROM dbo.KHO_HANG WHERE TrangThai = 1)` thì chuyện gì xảy ra?
**Trả lời**: Xảy ra hiện tượng **chân lý rỗng (vacuous truth)**. Khi không có kho nào đang hoạt động, truy vấn con `NOT EXISTS (kho đang hoạt động không có hàng)` luôn đúng cho **mọi** mặt hàng — trên dữ liệu seed nó trả nhầm cả **100 mặt hàng** thay vì `0`. *(Chứng minh: **TC07 PASS**).*

### 4. Giải thích lỗi `Q04` cũ khi hai chi nhánh trùng tên và cách sửa?
**Trả lời**: Bảng `CHI_NHANH` không đặt `UNIQUE` trên `TenChiNhanh`, chỉ có `PK` trên `MaChiNhanh`. `Q04` cũ `GROUP BY c.TenChiNhanh` nên gộp nhầm chi nhánh A (`15.000đ`) và chi nhánh B (`30.000đ`) thành **1 dòng `45.000đ`**. Bản sửa `22cd623` thêm `c.MaChiNhanh` vào `GROUP BY` và `SELECT`, tách đúng `15.000` và `30.000`. Lưu ý thêm: `INNER JOIN` sẽ ẩn chi nhánh chưa có hóa đơn (`TC_CN_C = 0`).

### 5. `Q18` và `Q19` phát hiện sai lệch bằng cách nào? Có điểm mù không?
**Trả lời**: Cả hai đối chiếu **bảng số dư** với **sổ cái biến động** bằng `LEFT JOIN` + `GROUP BY` + `HAVING số_dư <> COALESCE(SUM(...), 0)`. Kết quả **rỗng** nghĩa là khớp. Điểm mù:
- `Q18` giả định tồn đầu = 0 và dựa vào `FK_BDK_TONKHO` còn tin cậy (chưa đối chiếu ngược về chứng từ gốc).
- `Q19` phát hiện được lệch khi sửa trực tiếp `SoDiemHienCo`, **nhưng bỏ sót** nếu hóa đơn `>=10.000đ` được `INSERT` thẳng trạng thái `HOAN_TAT` vì `trg_HoaDon_TichDiem` chỉ là `AFTER UPDATE` (hai vế đều bằng 0 nên `0 = 0`). Em đã viết truy vấn đối soát bổ sung và chứng minh ở **TC12**.

### 6. Core 021 bỏ cột `LoaiBienDong` ở `LICH_SU_DIEM` có làm hỏng `Q19` không?
**Trả lời**: Không. `Q19` chỉ cộng `SoDiemThayDoi` theo `MaKhachHang`, không dẫn chiếu `LoaiBienDong`. Script [manh_query_edge_cases.sql](../../../database/sqlserver/tests/manh_query_edge_cases.sql) đã kiểm tra trực tiếp `COL_LENGTH('dbo.LICH_SU_DIEM','LoaiBienDong') IS NULL` và chạy `Q19` thành công trên Core 021.

### 7. Vì sao `vw_DanhMucCongKhai` được cấp cho `db_readonly` mà hai View còn lại thì không?
**Trả lời**: Áp dụng nguyên tắc **đặc quyền tối thiểu (least privilege)**. `vw_DanhMucCongKhai` chỉ lộ thông tin danh mục của hàng **đang kinh doanh** (`TrangThai=1`), ẩn tồn kho (`vw_TonKho`) và doanh thu (`vw_DoanhThuNgay`). **TC14** chứng minh `db_readonly` chỉ có `SELECT` trên `vw_DanhMucCongKhai` và bị chặn trên 2 View còn lại lẫn bảng gốc `HANG_HOA`.

### 8. Vì sao `fn_GiaTaiThoiDiem` phải truyền tham số UTC?
**Trả lời**: SQL Server System-Versioned Temporal Table luôn lưu `SysStartTime` và `SysEndTime` theo chuẩn **UTC** (`datetime2`). Nếu người dùng truyền giờ Việt Nam (`+07:00`) mà không quy đổi sang UTC, kết quả `FOR SYSTEM_TIME AS OF` sẽ bị lệch 7 tiếng. Ngược lại, `vw_DoanhThuNgay` dùng `SWITCHOFFSET(ThoiGianHoanTat, '+07:00')` để quy ngày báo cáo theo giờ Việt Nam (**TC10 PASS**).

### 9. Gọi hàm vô hướng `fn_TongTienHoaDon` trong `Q15` có bị chậm (RBAR) không?
**Trả lời**: Trước SQL Server 2019, scalar UDF luôn bị thực thi từng dòng (RBAR). Trên môi trường đồ án (**SQL Server 2022, compatibility 160**), em đã kiểm tra `sys.sql_modules.is_inlineable` và kết quả là **`True`** (hỗ trợ Scalar UDF Inlining). Dù vậy, với truy vấn báo cáo lớn vẫn nên ưu tiên `GROUP BY` trực tiếp hoặc Inline TVF để đảm bảo kế hoạch thực thi ổn định trên mọi cấu hình.

### 10. Vì sao trong `Q07` (CTE đệ quy) em lại nói có 2 hạn chế thật?
**Trả lời**: Trên thực tế `Q07` kiểm tra lặp bằng `CHARINDEX('/' + d.MaDanhMuc + '/', t.DuongDan) = 0` và khởi tạo từ `MaDanhMucCha IS NULL`. Trong **TC04**, em chứng minh: (1) nếu mã danh mục chứa `'/'` (ví dụ `'TCA/TCB'` là cháu của `'TCA' → 'TCB'`), chuỗi `'/TCA/TCB/'` bị nhận nhầm là đã đi qua → **rớt dòng** dù không có chu trình; (2) nếu tồn tại chu trình mồ côi `CYC1 ↔ CYC2` không nối về gốc `NULL`, CTE không bao giờ duyệt tới.

### 11. `DENSE_RANK()` ở `Q08` khác `RANK()` và `ROW_NUMBER()` thế nào?
**Trả lời**: Với lượng bán `(5, 5, 2)`: `ROW_NUMBER()` đánh `(1, 2, 3)` (ép khác hạng); `RANK()` đánh `(1, 1, 3)` (nhảy qua hạng 2); `DENSE_RANK()` đánh `(1, 1, 2)` (đồng hạng và **không nhảy bậc**). Trên bộ Perf cả 100 mặt hàng đều bán 1.000 cái nên đều nhận `Hang = 1`. *(Chứng minh: **TC05 PASS**).*

### 12. Vì sao `01-invoices` giảm logical reads 11,06× (177 → 16) nhưng `elapsed time` trung vị vẫn là `2 ms`?
**Trả lời**: Vì bộ dữ liệu đã nằm sẵn trong RAM (buffer pool ấm, `physical reads = 0`) và số dòng trả về vẫn là **1.919 dòng**. Thời gian thực `2 ms` chủ yếu bị chi phối bởi chi phí trả 1.919 dòng về client và tải nền/độ phân giải bộ đếm. Không được kết luận "index không tác dụng" — bằng chứng chắc chắn là `logical reads` giảm **−90,96%** và `SubTreeCost` giảm **−89,58%**.

### 13. Vì sao `IX_BDK_KHO_HH_TIME` được thiết kế tốt hơn gợi ý `MissingIndex` của chính SQL Server?
**Trả lời**: Plan XML `before-2-03-movements.sqlplan` gợi ý `EQUALITY:[MaKho, MaHangHoa] INCLUDE:[LoaiBienDong, SoLuongBienDong, ThoiGianBienDong]`. Nếu làm đúng gợi ý đó, SQL Server vẫn phải thêm toán tử **`Sort`** (và xin `1.024 KB` Memory Grant) vì `ThoiGianBienDong` nằm ở `INCLUDE` không được sắp thứ tự. Nhóm đưa `ThoiGianBienDong` làm **cột khóa thứ 3**, nhờ đó triệt tiêu hoàn toàn `Sort`, `Memory Grant = 0 KB`, giảm reads **1.124 → 5 (−99,56%)**, và `EstRows=201` khớp chính xác `ActRows=201`.

### 14. Tại sao `IX_HD_CN_TIME` vẫn còn `ResidualPredicate` trong plan sau?
**Trả lời**: Vì trong `IX_HD_CN_TIME`, khóa là `(MaChiNhanh, ThoiGianHoanTat)`, còn `TrangThai` nằm ở `INCLUDE`. SQL Server chỉ `Seek` được trên 2 cột khóa, sau đó phải lọc lại `TrangThai = 'HOAN_TAT'` trên các dòng đọc từ trang lá. Em đã ghi đề xuất đánh giá đưa `TrangThai` vào khóa hoặc dùng filtered index `WHERE TrangThai = 'HOAN_TAT'` nếu tỷ lệ hóa đơn `NHAP`/`HUY` lớn.

### 15. Nhóm có nên tạo thật nhiều Index cho mọi cột lọc không? Vì sao 2 Index cuối chưa có số benchmark?
**Trả lời**: **Không.** Mỗi Nonclustered Index là một bản sao B-Tree riêng phải cập nhật mỗi khi `INSERT`/`UPDATE`/`DELETE` (write amplification), tốn dung lượng RAM/đĩa và thời gian bảo trì. Hai chỉ mục `IX_PCK_DICH_STATUS` và `IX_PN_KHO_TIME` hỗ trợ chuyển kho và nhập kho; bộ Perf `011_large_dataset.sql` chưa sinh dữ liệu lớn cho hai bảng đó nên nhóm ghi trung thực là **chưa đo riêng**, không bịa số liệu.
