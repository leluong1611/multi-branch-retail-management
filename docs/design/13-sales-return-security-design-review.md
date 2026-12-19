# Rà soát bán hàng, trả hàng, điểm thưởng, phân quyền và toàn vẹn dữ liệu

> Tài liệu Core hiện hành · [ERD Retail Core](Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

**Kết luận tổng quát:** Các nhóm thực thể ở Trang 1, 4, 5 và 6 của [ERD](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) đáp ứng phần lớn cấu trúc nghiệp vụ nền tảng, nhưng cần chốt rõ các điểm còn mở về **mốc hoàn tất hóa đơn 0 đồng**, **tình trạng hàng trả hỗn hợp trong cùng dòng bán**, **tính bắt buộc chứng từ theo loại biến động điểm**, **phân vai người tiếp nhận với quản lý duyệt trả hàng**, **truy vết nguồn sự kiện audit/lọc bí mật** và **phân loại các trường dẫn xuất/ảnh chụp** trước khi sinh viên cập nhật ERD và chứng minh chuẩn hóa.

## Căn cứ và phạm vi

Đối chiếu các nhóm nghiệp vụ chưa có báo cáo rà soát chuyên sâu riêng từ 16A–16D: dữ liệu nền (`DR-01`..`DR-08`), bán hàng và thanh toán 0 đồng (`DR-17`..`DR-19`), khách hàng và điểm thưởng (`DR-20`, `DR-21`), trả hàng và hoàn tiền (`DR-22`), tài khoản, phân quyền và nhật ký (`DR-23`, `DR-24`). [SRS v1.0](../requirements/SRS-v1.0.md) · [UC-01 đến UC-09](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L7) · [UC-22 đến UC-30](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L381) · [BR-01 đến BR-12](../requirements/10-business-rules.md#L9) · [BR-24 đến BR-40](../requirements/10-business-rules.md#L52) · [DEC-38, DEC-41, DEC-45, DEC-51, DEC-53](../requirements/00-decisions.md#L51) · [PER-01 đến PER-15](../requirements/12-permission-matrix.md#L42) · [Kế hoạch DBT](04-database-validation-plan.md).

Kế thừa khung đối soát `DEC-52`, transaction/concurrency và truy vết tồn kho từ các báo cáo trước, không sửa đặc tả đã chốt, không tự đóng mã `RV` và không thực hiện chuẩn hóa thay sinh viên. [Kiểm kê 05](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/05-erd-inventory.md) · [Rà soát 06](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md) · [Truy vết 07](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/07-erd-traceability-matrix.md) · [Đối soát 08](08-reconciliation-design-review.md) · [Phương án 09](09-reconciliation-resolution-proposal.md) · [Transaction 10](10-transaction-concurrency-design-review.md) · [Nguồn gốc tồn 11](11-inventory-traceability-design-review.md) · [Chuyển kho 12](12-transfer-discrepancy-design-review.md).

### Danh sách các mã RV trọng tâm của nhiệm vụ 16E

| Nhóm rà soát | Các mã RV trọng tâm | Trang ERD |
| --- | --- | --- |
| **Bán hàng 0 đồng, mốc thời gian & khoản tiền** | [RV-20](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L229), [RV-21](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L239), [RV-22](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L249), [RV-33](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L359), [RV-34](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L369), [RV-35](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L379) | P2, P4, P5 |
| **Trả hàng toàn hóa đơn, tình trạng hỗn hợp & điểm thưởng** | [RV-19](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L219), [RV-23](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L259), [RV-30](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L329), [RV-36](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L389), [RV-39](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L419), [RV-40](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L429) | P4, P5 |
| **Tài khoản, phân quyền, nhật ký & bảo mật** | [RV-24](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L269), [RV-25](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L279), [RV-28](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L309), [RV-29](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L319), [RV-42](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L449) | P2–P6 |
| **Toàn vẹn dữ liệu nền, tồn có thể bán & trình bày** | [RV-26](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L289), [RV-27](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L299), [RV-31](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L339), [RV-32](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L349), [RV-41](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L439), [RV-43](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L459), [RV-44](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L469), [RV-45](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L479) | P1–P6 |

---

## Phần 1 · Bán hàng 0 đồng, mốc thời gian và các khoản tiền

### 1.1. Mốc xác nhận hóa đơn 0 đồng và danh nghĩa các mốc thời gian (RV-20, RV-21)

- **Vấn đề `RV-20`:** `BR-36` và `DEC-51` tính hạn trả hàng 72 giờ kể từ thời điểm **thanh toán thành công**. Với hóa đơn có `SoTienPhaiTra = 0` (`DEC-41`, `BR-26`), khách không chọn phương thức và không thu tiền nên nếu dựa vào bản ghi giao dịch tiền thực hoặc `THANH_TOAN.PhuongThucThanhToan` thì sẽ thiếu căn cứ tính 72 giờ khi trả hàng (`UC-25`, `DBT-15`).
  - **Phương án đề xuất:** Phân biệt rõ trên `HOA_DON` hai mốc thời gian: `ThoiGianLap` (lúc lập hóa đơn nháp ở `UC-22`) và `ThoiGianHoanTat` (lúc hóa đơn hoàn tất giao dịch ở `UC-23`, kể cả thực trả dương lẫn thực trả `0`). Dùng `HOA_DON.ThoiGianHoanTat` làm mốc chuẩn tính thời hạn **72 giờ** tại `PHIEU_TRA_HANG.ThoiGianTiepNhan`, đồng thời vẫn giữ bản ghi `THANH_TOAN` xác nhận `0` đồng (`PhuongThucThanhToan IS NULL`, `SoTienThanhToan = 0`, `KetQuaThanhToan = 'THANH_CONG'`) nếu muốn thống nhất nguồn tra cứu thanh toán.
- **Vấn đề `RV-21`:** Hiện tại `PHIEU_XUAT.ThoiGianXuat` và `HOA_DON.ThoiGianGiaoDich` mới có một cột thời gian duy nhất, trong khi `UC-16` và `UC-22`/`UC-23` đều có hai bước **lập** và **xác nhận/hoàn tất**.
  - **Phương án đề xuất:** Trên `HOA_DON` tách `ThoiGianLap` và `ThoiGianHoanTat` như trên để phục vụ `RV-20` và báo cáo doanh thu `UC-29` (chỉ tính hóa đơn đã hoàn tất theo mốc `ThoiGianHoanTat`). Trên `PHIEU_XUAT`, `DR-12` chỉ yêu cầu một mốc "thời gian": có thể quy ước `ThoiGianXuat` là mốc **xác nhận xuất kho thành công** (khi trừ tồn), và chỉ bổ sung `ThoiGianLap` nếu cần truy vết phiếu nháp giống `PHIEU_NHAP` (`DR-10`).

### 1.2. Điều kiện phương thức và các lần thử thanh toán (RV-22)

Hiện quan hệ `HOA_DON` – `THANH_TOAN` là `1 : 0..N*`, cho phép lưu nhiều lần thử thanh toán nhưng chưa phân biệt điều kiện bắt buộc theo kết quả và theo hóa đơn `0` đồng:

| Trường hợp thanh toán | `SoTienThanhToan` | `PhuongThucThanhToan` | `KetQuaThanhToan` | Điều kiện kiểm soát (đề xuất) |
| --- | --- | --- | --- | --- |
| **Thực trả `> 0`, thành công** | `= HOA_DON.ThucTra` (`> 0`) | Bắt buộc: `TIEN_MAT` hoặc `CHUYEN_KHOAN` | `THANH_CONG` | Tối đa **1** bản ghi `THANH_CONG` cho mỗi `MaHoaDon` (`BR-27`, `DBT-16`); đồng bộ với `DOI_SOAT_GIAO_DICH` (`DEC-52`). |
| **Thực trả `> 0`, thất bại** | `> 0` | Giá trị đã chọn lúc thử | `THAT_BAI` (hoặc `CHO_DOI_SOAT`) | Không đổi tồn/điểm; có thể thử lại bằng bản ghi mới sau khi kiểm tra không có bản ghi `THANH_CONG` và không treo tiền thực. |
| **Thực trả `= 0` (`DEC-41`)** | `= 0` | **Bắt buộc `NULL`** (không yêu cầu phương thức) | `THANH_CONG` | Hoàn tất hóa đơn, trừ tồn và trừ điểm đã dùng trong cùng transaction; **không tích điểm mới** (`BR-26`, `DBT-15`). |

### 1.3. Kiểm soát giá lịch sử và các khoản tiền trên hóa đơn (RV-33, RV-34, RV-35)

| Thuộc tính | Bản chất dữ liệu | Quan điểm thiết kế & chuẩn hóa (để sinh viên tự chứng minh) |
| --- | --- | --- |
| `CHI_TIET_HOA_DON.DonGiaBan` | **Giá trị lịch sử chụp tại thời điểm mua (`BR-25`)** — *không phải* dữ liệu dư thừa. | Bắt buộc lưu vì `HANG_HOA.GiaBan` thay đổi theo thời gian (`UC-10`) không được làm sai lệch hóa đơn cũ. |
| `HOA_DON.TongTienHang` | Có thể dẫn xuất từ `SUM(SoLuongBan * DonGiaBan)`. | Nếu giữ trên `HOA_DON` để đọc nhanh ở báo cáo `UC-29`, phải giải trình đây là tổng dẫn xuất có kiểm soát và bắt buộc khớp tổng chi tiết khi hoàn tất (`RV-33`). |
| `HOA_DON.SoTienGiam` | Dẫn xuất từ `SoDiemSuDung * 100` (`BR-32`), `<= TongTienHang` (`BR-34`). | Nếu quy tắc `1 điểm = 100đ` bất biến theo đặc tả, sinh viên cân nhắc hoặc lưu chụp tỷ giá/tiền giảm lịch sử (giải trình giữ lịch sử nếu chính sách đổi trong tương lai), hoặc tính từ `SoDiemSuDung * 100` (`RV-34`). |
| `HOA_DON.SoTienPhaiTra` | Nghĩa vụ phải trả (`TongTienHang - SoTienGiam >= 0`). | Phân biệt rạch ròi nghĩa vụ (`HOA_DON.SoTienPhaiTra`) với số tiền thực thu ở từng lần thử (`THANH_TOAN.SoTienThanhToan`); chỉ khi hoàn tất mới ràng buộc `THANH_TOAN(THANH_CONG).SoTienThanhToan = HOA_DON.SoTienPhaiTra` (`RV-35`). |

---

## Phần 2 · Trả hàng toàn hóa đơn, tình trạng hỗn hợp và điểm thưởng

### 2.1. Khớp hóa đơn gốc, dòng bán gốc và phân bổ bán gốc (RV-19, RV-40)

Trong ERD Trang 5 hiện tại:
- `PHIEU_TRA_HANG` có `FK MaHoaDonGoc → HOA_DON.MaHoaDon`.
- `CHI_TIET_TRA_HANG` có `FK MaPhieuTra` và `FK MaChiTietHoaDonGoc → CHI_TIET_HOA_DON.MaChiTietHoaDon`.
- `PHAN_BO_TRA_HANG` có PK ghép `(MaChiTietTra, MaLanNhanGoc)` và FK ghép `(MaChiTietHoaDonGoc, MaLanNhanGoc) → PHAN_BO_BAN_HANG`.

**Hai lỗ hổng cần chốt trước khi chuyển sang mô hình quan hệ:**
1. **`RV-19` (Khớp cha–con xuyên bảng):** Hai FK độc lập trên `CHI_TIET_TRA_HANG` không tự ngăn trường hợp `MaChiTietHoaDonGoc` thuộc một hóa đơn *khác* với `PHIEU_TRA_HANG.MaHoaDonGoc`. Tương tự, cần kiểm tra `PHAN_BO_TRA_HANG` phải khớp đúng dòng bán của chính hóa đơn gốc đó và `PHIEU_TRA_HANG` phải đúng `MaChiNhanh` nơi đã bán (`BR-36`).
2. **`RV-40` (Lặp `MaChiTietHoaDonGoc` ở hai cấp):** `MaChiTietHoaDonGoc` vừa nằm ở `CHI_TIET_TRA_HANG`, vừa nằm trong `PHAN_BO_TRA_HANG` để lập FK ghép tới `PHAN_BO_BAN_HANG`. Nếu không ràng buộc đồng nhất, hai cấp có thể trỏ hai dòng bán khác nhau.
   - **Hai hướng giải quyết đề xuất để sinh viên chọn khi chuẩn hóa:**
     - **Hướng 1 (Chuẩn hóa chặt, giảm lặp):** Khóa ghép `(MaChiTietHoaDonGoc, MaLanNhanGoc)` chỉ lưu ở `PHAN_BO_TRA_HANG`, hoặc dùng cặp `(MaHoaDonGoc, MaChiTietHoaDonGoc)` làm khóa duy nhất trên `CHI_TIET_HOA_DON` để truyền xuống và loại bỏ sự sai lệch giữa cha và con.
     - **Hướng 2 (Giữ FK ghép hiện tại kèm ràng buộc phụ thuộc nhận dạng):** Đặt `UNIQUE (MaChiTietTra, MaChiTietHoaDonGoc)` trên `CHI_TIET_TRA_HANG` và cho `PHAN_BO_TRA_HANG` dùng FK ghép `(MaChiTietTra, MaChiTietHoaDonGoc) → CHI_TIET_TRA_HANG` song song với FK `(MaChiTietHoaDonGoc, MaLanNhanGoc) → PHAN_BO_BAN_HANG`. Như vậy mức SQL chặn tuyệt đối trường hợp `MaChiTietHoaDonGoc` lệch giữa chi tiết và phân bổ trả!

### 2.2. Trả hàng có tình trạng hỗn hợp và lượng nhập lại ở hai cấp (RV-30, RV-39)

- **Vấn đề `RV-30`:** Giả sử hóa đơn gốc bán **5 hộp sữa** (lấy từ 1 phân bổ bán `MaLanNhanGoc = R1`). Khi trả toàn bộ hóa đơn, khách trả **3 hộp nguyên vẹn** (đủ điều kiện bán → nhập lại tồn) và **2 hộp lỗi đã xác nhận / rách bao bì** (vẫn hợp lệ để trả theo `BR-37` nhưng *không* đủ điều kiện bán → không nhập lại tồn theo `BR-38`). Với ERD hiện tại, `CHI_TIET_TRA_HANG` chỉ có *một* cột `TinhTrangHangHoa` và `PHAN_BO_TRA_HANG` có PK ghép `(MaChiTietTra, MaLanNhanGoc)`, nên **không thể lưu hai dòng tách biệt cho cùng cặp `(MaChiTietTra, R1)`** nếu khách có 2 tình trạng khác nhau trên cùng một lần nhận gốc!
  - **Hai phương án đề xuất:**
    - **Phương án 1 (Khuyến nghị):** Đưa `TinhTrangHangHoa` (hoặc `DuDieuKienBan`) thành thuộc tính phân tách dòng — ví dụ đặt PK của `PHAN_BO_TRA_HANG` là `(MaChiTietTra, MaLanNhanGoc, TinhTrangHangHoa)` (hoặc cho phép một dòng bán gốc tách nhiều dòng `CHI_TIET_TRA_HANG` theo từng tình trạng với tổng `SUM(SoLuongTra) = CHI_TIET_HOA_DON.SoLuongBan` và tách `MaChiTietTra` làm PK riêng). Khi đó `3` hộp `NGUYEN_VEN` có `SoLuongNhapLai = 3` (tạo lần nhận `TON_KHO` mới `R_moi` với `ThoiGianNhan = ThoiGianHoanTat` theo `DEC-49`), còn `2` hộp `LOI_XAC_NHAN` có `SoLuongNhapLai = 0` (không tạo tồn bán được).
    - **Phương án 2:** Giữ 1 dòng `CHI_TIET_TRA_HANG` đại diện tổng, bỏ `TinhTrangHangHoa` đơn trị ở cấp dòng cha mà ghi rõ chi tiết số lượng từng tình trạng (`SoLuongNguyenVenNhapLai`, `SoLuongLoiKhongNhapLai`) ở cấp phân bổ hoặc bảng con tình trạng.
- **Vấn đề `RV-39`:** `SoLuongNhapLai` hiện xuất hiện ở cả `CHI_TIET_TRA_HANG` và `PHAN_BO_TRA_HANG`. Tổng lượng nhập lại ở chi tiết suy ra được từ `SUM(PHAN_BO_TRA_HANG.SoLuongNhapLai)` (hoặc từ tổng các phần đủ điều kiện bán). Sinh viên cần chọn: hoặc **bỏ `SoLuongNhapLai` ở cấp chi tiết** (chỉ giữ ở phân bổ/phần đủ điều kiện bán để đạt 3NF sạch), hoặc chứng minh đây là tổng dẫn xuất cần kiểm tra bằng trigger khi hoàn tất trả.

### 2.3. Chuỗi toàn bộ hóa đơn, loại biến động điểm và đối chiếu số dư (RV-23, RV-36)

- **Vấn đề `RV-23` (`LICH_SU_DIEM`):**
  1. Đặc tả `UC-28` nhắc đến "tích, dùng, điều chỉnh", trong khi thiết kế Trang 5 dự kiến 4 loại: `TICH_DIEM`, `SU_DUNG_DIEM`, `HOAN_DIEM`, `THU_HOI_DIEM`. Cần xác nhận **không có nghiệp vụ điều chỉnh điểm thủ công** ngoài 4 loại này (vì `DEC-12`, `BR-30`..`BR-35`, `BR-39` chỉ có 4 loại phát sinh từ bán và trả hàng; chữ "điều chỉnh" trong `UC-28` là gọi chung cho `HOAN_DIEM` và `THU_HOI_DIEM`).
  2. Quy tắc bắt buộc tham chiếu chứng từ cho từng loại (đề xuất đặt `CHECK` ở mức quan hệ):
     - `TICH_DIEM`, `SU_DUNG_DIEM`: **bắt buộc** `MaHoaDon IS NOT NULL` và `MaPhieuTra IS NULL`; tối đa 1 bản ghi mỗi loại cho cùng `MaHoaDon` (`BR-35`, `RV-08`).
     - `HOAN_DIEM`, `THU_HOI_DIEM`: **bắt buộc** `MaPhieuTra IS NOT NULL` (và `MaHoaDon` khớp `PHIEU_TRA_HANG.MaHoaDonGoc` hoặc suy qua `MaPhieuTra`); tối đa 1 bản ghi mỗi loại cho cùng `MaPhieuTra` (`BR-39`, `BR-40`).
- **Vấn đề `RV-36` (Số dư vs lịch sử điểm):** `KHACH_HANG.SoDiemHienCo` lưu số dư hiện tại bên cạnh `LICH_SU_DIEM.SoDiemThayDoi`. Nguồn chân lý khi đối chiếu sai lệch phải là `SUM(LICH_SU_DIEM.SoDiemThayDoi)` theo từng `MaKhachHang` đã commit; mọi thao tác cập nhật `SoDiemHienCo` (khi dùng điểm, trigger tích điểm `BR-35`, hoàn và thu hồi điểm `BR-39`) phải chạy trong cùng transaction khóa bản ghi `KHACH_HANG` và luôn thỏa `SoDiemHienCo >= 0` (`RV-08`).

---

## Phần 3 · Tài khoản, phân quyền, nhật ký và bảo mật

### 3.1. Đích FK nhân viên và phân biệt vai trò trên chứng từ (RV-24, RV-25)

1. **Chốt đích FK `MaNhanVien` (`RV-24`):** Theo `DEC-38`, nhân viên dùng chung thông tin với tài khoản, không tách hồ sơ nhân sự. Do đó toàn bộ **9 vị trí** thuộc tính nhân viên trên ERD (`PHIEU_NHAP.MaNhanVien`, `PHIEU_XUAT.MaNhanVien`, `PHIEU_CHUYEN_KHO.MaNVLap/Xuat/Nhan`, `CHENH_LECH_CHUYEN_KHO.MaNVXuLy`, `HOA_DON.MaNhanVien`, `PHIEU_TRA_HANG.MaNhanVienXuLy`, `NHAT_KY_HE_THONG.MaNhanVien`) đều trỏ về **`TAI_KHOAN.MaNhanVien`**.
2. **Thiếu phân tách vai trò ở `PHIEU_TRA_HANG` (`PER-12`):** `UC-25` và `PER-12` quy định nhân viên bán hàng (`ACT-05`) tiếp nhận/xử lý trả hàng thông thường, còn quản lý chi nhánh (`ACT-03`) xử lý ngoại lệ (như ca chờ thiếu điểm thu hồi ở `DBT-21`, `DBT-31`). Hiện `PHIEU_TRA_HANG` mới có 1 cột `MaNhanVienXuLy`.
   - **Đề xuất:** Bổ sung `MaNVTiepNhan` (bắt buộc, thuộc chi nhánh của hóa đơn gốc) và `MaQuanLyDuyet` (`NULL` nếu trả thông thường; bắt buộc `ACT-03` cùng chi nhánh nếu qua trạng thái chờ quản lý/ngoại lệ).
3. **Phạm vi chi nhánh theo vai trò (`RV-25`):** `PER-02` quy định mỗi tài khoản có đúng 1 vai trò chính; `ACT-03`, `ACT-04`, `ACT-05` bắt buộc thuộc đúng 1 chi nhánh, còn `ACT-01` (Quản trị viên) và `ACT-02` (Quản lý toàn chuỗi) không gắn chi nhánh cố định (`MaChiNhanh IS NULL`). Cần quy định rõ ràng buộc chéo giữa `MaVaiTro` và `MaChiNhanh` (ví dụ `VAI_TRO` có cờ `BatBuocChiNhanh` hoặc kiểm tra trong hàm/trigger theo mã vai trò), đồng thời chặn mọi giao dịch lập chứng từ bởi tài khoản `TrangThai = 'KHOA'` (`TP-05`).

### 3.2. Nguồn sự kiện, lọc bí mật và bảo vệ nhật ký hệ thống (RV-28, RV-29)

- **Nguồn sự kiện chưa có user (`RV-28`):** `NHAT_KY_HE_THONG.MaNhanVien` hiện đánh dấu `?` vì có các sự kiện như: đăng nhập sai (`UC-01`, có `TenDangNhap` thử nhưng không xác thực được), tác vụ hệ thống tự động, hoặc thao tác từ trigger CSDL.
  - **Đề xuất:** Cho phép `MaNhanVien` (hoặc `MaTaiKhoan`) nhận `NULL` kèm thêm thuộc tính `NguonThaoTac` (`UNG_DUNG`, `HE_THONG`, `TRIGGER_CSDL`, `DANG_NHAP_LOI`) và `DinhDanhNguon` (ví dụ tên đăng nhập thử khi lỗi). Khi dùng trigger audit trên PostgreSQL 17, ứng dụng truyền danh tính người dùng đang thao tác qua biến phiên cục bộ của transaction (`SET LOCAL app.current_user_id = ...`), tránh để trigger ghi nhầm thành user kết nối chung `db_app`.
- **Lọc bí mật và bất biến (`RV-29`):** Tuyệt đối không ghi `MatKhau`, `MatKhauHash`, `token`, chuỗi kết nối vào `DuLieuTruoc`/`DuLieuSau` của `NHAT_KY_HE_THONG` (`NFR-05`, `NFR-06`). Người dùng nghiệp vụ và vai trò `db_app` chỉ được `INSERT` (và `ACT-01` chỉ được `SELECT` qua `UC-05`), **thu hồi quyền `UPDATE` và `DELETE`** trên `NHAT_KY_HE_THONG` để chống sửa xóa dấu vết (`PER-15`).

### 3.3. Tách biệt hai tầng phân quyền ứng dụng và PostgreSQL 17 (RV-42)

| Tầng kiểm soát | Đối tượng quản lý | Phạm vi quyền & nguyên tắc triển khai |
| --- | --- | --- |
| **Tầng ứng dụng (RBAC)** | `TAI_KHOAN`, `VAI_TRO`, `QUYEN_HAN`, `VAI_TRO_QUYEN` (`ACT-01`..`ACT-05`) | Backend kiểm tra cả **mã quyền (`PER-01`..`PER-15`)** và **phạm vi chi nhánh (`MaChiNhanh`)** trước khi thực hiện (`PER-14`, `TP-01`..`TP-08`); không chỉ ẩn nút ở UI. Lưu ý rà lại bảng `QUYEN_HAN` theo đúng 30 UC và phân biệt quyền `1` (thực hiện) với quyền `2` (chỉ xem). |
| **Tầng PostgreSQL 17** | `db_admin`, `db_app`, `db_readonly` (`12-permission-matrix.md#L60`) | `db_admin` chỉ dùng cho migration, `UC-06` backup/restore; ứng dụng chạy bằng `db_app` (chỉ `SELECT/INSERT/UPDATE` cần thiết, **không có `DROP TABLE`** theo `TP-10`, không `UPDATE/DELETE` nhật ký); báo cáo chỉ đọc hoặc tra cứu tách biệt có thể dùng `db_readonly` (không có `DELETE` theo `TP-09`). |

---

## Phần 4 · Toàn vẹn dữ liệu nền, tồn có thể bán, chuẩn hóa và trình bày ERD

### 4.1. Chi nhánh–kho 1:1 và chống vòng lặp danh mục (RV-26, RV-27)

- **Chống chu trình danh mục (`RV-26`):** `FK MaDanhMucCha → DANH_MUC.MaDanhMuc` chỉ chặn cha không tồn tại chứ không chặn tự trỏ `A → A` hay vòng nhiều cấp `A → B → C → A` (`DR-03`, `DEC-43`, `DBT-04`). Cần kết hợp `CHECK (MaDanhMucCha <> MaDanhMuc)` cho vòng 1 nút và trigger `BEFORE INSERT OR UPDATE OF MaDanhMucCha` dùng `WITH RECURSIVE` đi ngược từ `MaDanhMucCha` lên gốc để từ chối nếu gặp lại `MaDanhMuc`.
- **Tính bắt buộc hai phía `CHI_NHANH` – `KHO_HANG` (`RV-27`):** `KHO_HANG.MaChiNhanh` đã có `UNIQUE, NOT NULL` nên ngăn được kho thứ 2 (`DBT-02`) và kho không chủ. Để ngăn tình trạng chi nhánh được tạo mà chưa có kho (`1..1` ở cả hai đầu), `UC-07` bắt buộc tạo `CHI_NHANH` và `KHO_HANG` tương ứng trong **cùng một transaction** (hoặc kiểm tra ràng buộc sau bước tạo trong cùng giao dịch trước khi commit).

### 4.2. Định nghĩa tồn có thể bán và ràng buộc giá trị theo loại hàng (RV-31, RV-32)

- **Phân biệt 3 chỉ số tồn theo `DEC-53` (`RV-31`, `DBT-35`):**
  1. **Tồn thực tế tại kho (`SoLuongTonThucTe`):** `SUM(TON_KHO.SoLuongTon)` của mọi lần nhận tại `MaKho` đó (gồm cả hàng đã hết hạn chưa xuất hủy).
  2. **Tồn có thể bán (`SoLuongCoTheBan`):** `SUM(TON_KHO.SoLuongTon)` lọc chỉ những lô mà `HANG_HOA.TrangThai = 'DANG_KINH_DOANH'` (khi tính khả năng bán), `LO_HANG.HanSuDung IS NULL` (nếu không quản lý hạn) **HOẶC** `LO_HANG.HanSuDung > CURRENT_DATE` (nếu có quản lý hạn — *không bán từ ngày hết hạn* theo `BR-08`). **Loại trừ hoàn toàn hàng đang vận chuyển** vì hàng đang chuyển chưa tạo `TON_KHO` ở kho đích (`BR-22`).
  3. **Hàng đang vận chuyển đến (`SoLuongDangChuyenDen`):** `SUM(CHI_TIET_CHUYEN_KHO.SoLuongThucGui)` của các phiếu có `MaKhoDich = MaKho` đang ở trạng thái `DANG_VAN_CHUYEN` hoặc `CHO_XU_LY_CHENH_LECH`.
  - Cảnh báo dưới ngưỡng (`DINH_MUC_TON_KHO.SoLuongTonToiThieu`): kích hoạt khi **`SoLuongCoTheBan < SoLuongTonToiThieu`** (`DEC-53`, `DBT-35`).
- **Miền giá trị số lượng & hạn sử dụng (`RV-32`):**
  - Số nguyên dương (`> 0`): `SoLuongNhap`, `SoLuongXuat`, `SoLuongYeuCau`, `SoLuongThucGui` (sau xuất), `SoLuongBan`, `SoLuongPhanBo`, `SoLuongTra`, `DonGiaBan > 0` (hoặc `>= 0` tùy chính sách giá), `GiaBan > 0`.
  - Số nguyên không âm (`>= 0`): `SoLuongTon`, `SoLuongTonToiThieu`, `SoLuongThucNhan` (khi duyệt thiếu), `SoLuongNhapLai`, `SoDiemHienCo`, `SoDiemSuDung`, `SoTienGiam`, `SoTienPhaiTra`.
  - Số nguyên có dấu: `BIEN_DONG_KHO.SoLuongBienDong` (hoặc dương kèm chiều), `LICH_SU_DIEM.SoDiemThayDoi` (`!= 0`).
  - Ràng buộc chéo `LO_HANG.HanSuDung` theo `HANG_HOA.LoaiQuanLyHSD` (`BR-10`): Nếu hàng `CO_HSD` thì `HanSuDung NOT NULL`; nếu `KHONG_HSD` thì `HanSuDung IS NULL`. (Trên một cột ở PostgreSQL, kiểm tra chéo bảng thực hiện bằng trigger hoặc đưa `LoaiQuanLyHSD` vào khóa ngoại phức hợp/hàm kiểm tra trong transaction).

### 4.3. Phân loại các thuộc tính lặp phục vụ bước chuẩn hóa của sinh viên (RV-41)

Để sinh viên thực hiện chứng minh 1NF/2NF/3NF chính xác ở bước tiếp theo mà không xóa nhầm dữ liệu lịch sử cần thiết, bảng sau phân loại rõ từng nhóm dữ liệu đang lặp trong ERD:

| Nhóm thuộc tính | Xuất hiện ở | Phân loại | Định hướng khi chuẩn hóa |
| --- | --- | --- | --- |
| `CHI_TIET_HOA_DON.DonGiaBan`, `CHI_TIET_PHIEU_NHAP.GiaNhap` | P2, P4 | **Ảnh chụp lịch sử (Bắt buộc giữ)** | Phụ thuộc vào khóa chi tiết chứng từ tại thời điểm giao dịch, **không** suy được từ `HANG_HOA.GiaBan` hiện tại (`BR-25`). |
| `TON_KHO.SoLuongTon`, `KHACH_HANG.SoDiemHienCo` | P2, P5 | **Tổng hợp tồn/số dư hiện hành** | Lưu phục vụ khóa cạnh tranh & hiệu năng đọc (`NFR-01`..`NFR-03`), bắt buộc nhất quán với `BIEN_DONG_KHO` và `LICH_SU_DIEM` (`RV-36`, `RV-37`). |
| `HOA_DON.TongTienHang`, `SoTienGiam`, `SoTienPhaiTra`; `CHI_TIET_TRA_HANG.SoLuongNhapLai`; `CHENH_LECH_CHUYEN_KHO.SoLuongChenhLech` | P3, P4, P5 | **Giá trị có thể dẫn xuất từ con/công thức** | Sinh viên đánh giá từng trường: bỏ ở mô hình chuẩn hóa nếu tính trực tiếp được, hoặc giải trình lý do giữ kèm cơ chế kiểm tra nhất quán (`RV-33`, `RV-34`, `RV-35`, `RV-38`, `RV-39`). |
| `BIEN_DONG_KHO.(MaKho, MaHangHoa, MaLo)` (nếu đã có `MaLanNhan`); `PHAN_BO_TRA_HANG.MaChiTietHoaDonGoc` | P2, P5 | **Lặp thuộc tính suy ra từ bảng cha** | Cần giải thích: hoặc rút gọn suy qua `MaLanNhan` / `MaChiTietTra`, hoặc giữ có chủ đích để lập FK ghép đảm bảo toàn vẹn tham chiếu như đã phân tích ở `RV-40`. |

### 4.4. Vấn đề trình bày ERD và bằng chứng tài liệu gốc (RV-43, RV-44, RV-45)

- **`RV-43` (Đường `KHACH_HANG – HOA_DON` ở P4 & P5):** Cần quy ước rõ Trang 4 giữ tham chiếu chính `KHACH_HANG ↗ P5` tới `HOA_DON`, còn Trang 5 bỏ đường nối lặp (hoặc chú thích rõ đây là hình chiếu cùng một quan hệ `0..1 — 0..N`, không đếm thành 2 quan hệ khi báo cáo).
- **`RV-44` (Chú giải `?` và `*`):** Thống nhất một bảng chú giải chung đặt ở Trang 1 (hoặc đầu mỗi trang): `?` là lực lượng tối thiểu phụ thuộc trạng thái (nháp `0..N`, xác nhận `1..N`), `*` là quan hệ/phương án dự kiến đang rà soát.
- **`RV-45` (Đề gốc giảng viên & Chương 3 báo cáo):** Trước khi chốt mô hình quan hệ và migration PostgreSQL 17, sinh viên cần đối chiếu trực tiếp với slide/yêu cầu nộp bài của giảng viên (số lượng bảng tối thiểu, yêu cầu thực thể yếu/phân cấp `DANH_MUC`–`LO_HANG`, ngưỡng dữ liệu lớn `10.000` / `100.000` bản ghi như ghi chú trong `03-database-design-workbook.md` và `04-database-validation-plan.md`).

---

## Phần 5 · 14 kịch bản rà soát thiết kế cho Nhiệm vụ 16E

Dữ liệu là giả lập trên tài liệu; **chưa chạy kiểm thử trên PostgreSQL 17**.

| Ca | Dữ liệu ban đầu | Luồng thao tác | Thực thể liên quan | Điều kiện kiểm soát | Kết quả mong đợi | Mã `RV`, `DR`, `BR`, `DEC`, `PER`, `DBT` | Vấn đề còn mở |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **01** | Hóa đơn 5.000đ, khách thành viên còn 50 điểm. | Dùng 50 điểm giảm 5.000đ → thực trả `0`đ → xác nhận `UC-23`. | `HOA_DON`, `THANH_TOAN`, `PHAN_BO_BAN_HANG`, `LICH_SU_DIEM`, `KHACH_HANG`. | `PhuongThucThanhToan IS NULL`, không thu tiền, không gọi tích điểm mới; ghi `ThoiGianHoanTat`. | Hóa đơn hoàn tất, tồn giảm, trừ 50 điểm, `0` điểm tích mới. | `DR-17`, `DR-19`, `BR-26`, `BR-34`, `BR-35`, `DEC-41`, `DBT-15`, `RV-20`, `RV-22`. | Chốt tách `ThoiGianHoanTat` trên `HOA_DON` để làm mốc 72h. |
| **02** | Hóa đơn 0đ đã hoàn tất ở giờ 0; khách trả hàng ở giờ 71 tại đúng chi nhánh. | Nhân viên bán hàng lập `PHIEU_TRA_HANG`. | `HOA_DON`, `PHIEU_TRA_HANG`, `CHI_TIET_TRA_HANG`. | Lấy mốc `HOA_DON.ThoiGianHoanTat` kiểm tra `ThoiGianTiepNhan <= 72h`, đúng chi nhánh. | Cho phép tiếp nhận trả hàng hợp lệ cho hóa đơn 0đ. | `DR-22`, `BR-36`, `DEC-41`, `DEC-51`, `DBT-15`, `DBT-18`, `RV-20`. | Không để truy vấn 72h phụ thuộc phương thức thanh toán khác `NULL`. |
| **03** | Hóa đơn mua 5 hộp sữa (lấy từ R1=5). Khách trả toàn bộ: 3 hộp nguyên vẹn, 2 hộp lỗi xác nhận. | Trả toàn bộ hóa đơn tại `UC-25`. | `CHI_TIET_TRA_HANG`, `PHAN_BO_TRA_HANG`, `TON_KHO`. | Tách được 2 tình trạng trên cùng dòng bán gốc; nhập lại `3` tạo `R_moi` với `ThoiGianNhan = ThoiGianHoanTat`; `2` lỗi không tăng tồn bán được. | Hoàn tiền đủ 5 hộp, tồn kho tăng đúng `3` ở lần nhận mới; vẫn giữ dấu vết 2 hộp lỗi. | `DR-22`, `BR-37`, `BR-38`, `DEC-49`, `DBT-28`, `RV-11`, `RV-30`, `RV-39`. | Chốt PK `PHAN_BO_TRA_HANG` có thêm `TinhTrangHangHoa` (hoặc tách dòng con). |
| **04** | Khách tích 19đ từ hóa đơn 195k (dùng 50đ). Hiện số dư `0`đ. Yêu cầu trả tiếp nhận ở giờ 71. | Tiếp nhận ở giờ 71 → thiếu điểm giữ chờ → đến giờ 73 khách đủ điểm → `ACT-03` hoàn tất. | `PHIEU_TRA_HANG`, `KHACH_HANG`, `LICH_SU_DIEM`. | Kiểm tra 72h tại `ThoiGianTiepNhan` (giờ 71). Lưu `MaNVTiepNhan` (`ACT-05`) và `MaQuanLyDuyet` (`ACT-03`). Hoàn 50đ, thu hồi 19đ. | Đơn cũ hoàn tất thành công ở giờ 73; yêu cầu mới tạo ở giờ 73 bị từ chối. | `DR-21`, `DR-22`, `BR-36`, `BR-39`, `DEC-51`, `PER-12`, `DBT-21`, `DBT-31`, `RV-23`, `RV-24`. | Bổ sung phân tách `MaNVTiepNhan` và `MaQuanLyDuyet` trên `PHIEU_TRA_HANG`. |
| **05** | Phiếu trả hàng `PHIEU_TRA_HANG` thuộc Hóa đơn HD-01 nhưng chi tiết truyền nhầm `MaChiTietHoaDonGoc` của HD-02. | Lưu hoặc hoàn tất trả hàng. | `PHIEU_TRA_HANG`, `CHI_TIET_TRA_HANG`, `PHAN_BO_TRA_HANG`. | Ràng buộc khớp đồng thời `MaHoaDonGoc` và `MaChiTietHoaDonGoc` giữa phiếu, chi tiết và phân bổ trả. | Hệ thống từ chối ngay; không nhập nhầm tồn lô của hóa đơn khác. | `DR-22`, `BR-36`, `RV-19`, `RV-40`. | Cần chốt khóa ghép kiểm chéo cha–con ở mức quan hệ. |
| **06** | Hóa đơn 100.000đ bán 2 món (đơn giá lúc mua 50.000đ). Hôm sau `ACT-02` tăng `HANG_HOA.GiaBan` lên 60.000đ. | Xem lại hóa đơn cũ và báo cáo doanh thu. | `HANG_HOA`, `CHI_TIET_HOA_DON`, `HOA_DON`. | Đọc `CHI_TIET_HOA_DON.DonGiaBan` (50.000đ), không nhân lại theo `HANG_HOA.GiaBan`. | Hóa đơn cũ vẫn giữ tổng 100.000đ, không bị tính lại. | `DR-17`, `DR-18`, `BR-04`, `BR-25`, `UC-10`, `RV-33`. | Chứng minh giữ `DonGiaBan` lịch sử khi chuẩn hóa. |
| **07** | Khách hàng A có số dư `50`đ; thử sửa hoặc thêm dòng `LICH_SU_DIEM` loại `TICH_DIEM` nhưng `MaHoaDon = NULL`. | Kiểm tra ràng buộc loại biến động điểm. | `KHACH_HANG`, `LICH_SU_DIEM`. | `CHECK` theo `LoaiBienDong`: `TICH_DIEM`/`SU_DUNG_DIEM` phải gắn `MaHoaDon`; `HOAN_DIEM`/`THU_HOI_DIEM` phải gắn `MaPhieuTra`. | Từ chối bản ghi mồ côi; `SUM(SoDiemThayDoi)` luôn khớp `SoDiemHienCo`. | `DR-20`, `DR-21`, `BR-35`, `BR-39`, `RV-08`, `RV-23`, `RV-36`. | Chốt danh sách đúng 4 mã `LoaiBienDong` (giải thích `UC-28`). |
| **08** | Nhân viên bán hàng (`ACT-05`, CN1) gọi API sửa `HANG_HOA.GiaBan` hoặc xem hóa đơn CN2 (không liên quan lịch sử mua khách). | Kiểm tra quyền Backend và CSDL. | `TAI_KHOAN`, `VAI_TRO`, `VAI_TRO_QUYEN`, `HOA_DON`. | Backend kiểm `PER-07`, `PER-08`, `PER-13`, `PER-14`; kết nối DB dùng `db_app` không có quyền DDL. | Từ chối thao tác ngoài quyền/chi nhánh; `db_app DROP TABLE` thất bại. | `DR-23`, `PER-07`, `PER-08`, `PER-13`, `PER-14`, `TP-01`, `TP-08`, `TP-10`, `RV-25`, `RV-42`. | Lập bảng ánh xạ 30 UC × 5 Actor sang `QUYEN_HAN` chính thức. |
| **09** | Tạo tài khoản `ACT-04` (Nhân viên kho) với `MaChiNhanh = NULL`, hoặc tài khoản bị khóa thử đăng nhập. | Quản trị viên tạo/cập nhật tài khoản và người dùng đăng nhập. | `TAI_KHOAN`, `VAI_TRO`, `NHAT_KY_HE_THONG`. | `PER-02` buộc `ACT-03`..`ACT-05` có `MaChiNhanh NOT NULL`; `UC-01` từ chối tài khoản khóa và ghi nhận sự kiện an toàn. | Từ chối tạo `ACT-04` thiếu chi nhánh; từ chối đăng nhập tài khoản khóa. | `DR-23`, `DR-24`, `PER-01`, `PER-02`, `TP-05`, `RV-25`, `RV-28`. | Chốt quy tắc `MaChiNhanh` cho `ACT-01`, `ACT-02` (bắt buộc `NULL` hay tùy chọn). |
| **10** | Người dùng nhập sai mật khẩu tại `UC-01`, hoặc ứng dụng chạy `UPDATE` qua `db_app` kích hoạt trigger audit. | Ghi `NHAT_KY_HE_THONG` và thử xóa dòng nhật ký đó. | `NHAT_KY_HE_THONG`, `TAI_KHOAN`. | `MaNhanVien` cho phép `NULL` kèm `NguonThaoTac` khi đăng nhập lỗi; lọc sạch `MatKhauHash`; thu hồi `UPDATE`/`DELETE` trên bảng nhật ký. | Ghi nhận sự kiện đủ dấu vết không lộ bí mật; mọi lệnh sửa/xóa log bị từ chối. | `DR-24`, `NFR-05`, `NFR-06`, `PER-15`, `RV-28`, `RV-29`. | Chốt cơ chế truyền `app.current_user_id` cho trigger audit PostgreSQL 17. |
| **11** | Danh mục `A` là cha của `B`, `B` là cha của `C`. Người dùng sửa `A` thành con của `C`. | Cập nhật `DANH_MUC.MaDanhMucCha`. | `DANH_MUC`. | Trigger kiểm tra đệ quy `WITH RECURSIVE` phát hiện chu trình 3 nút `A ← C ← B ← A`. | Từ chối cập nhật, không tạo vòng lặp. | `DR-03`, `DEC-43`, `UC-08`, `DBT-04`, `RV-26`. | Không chỉ kiểm tra vòng 1 nút bằng `CHECK`. |
| **12** | Tạo mới Chi nhánh 3 (`CN-03`) ở `UC-07`. | Thêm `CHI_NHANH` và thử thêm kho thứ 2 cho `CN-01`. | `CHI_NHANH`, `KHO_HANG`. | `UC-07` tạo `CN-03` và `KHO-03` trong cùng transaction; `UNIQUE (MaChiNhanh)` trên `KHO_HANG` chặn kho thứ 2. | `CN-03` luôn có đúng 1 kho; mọi nỗ lực tạo kho thứ 2 bị từ chối. | `DR-01`, `DR-02`, `BR-02`, `UC-07`, `DBT-02`, `RV-27`. | Quy định quy trình/hàm tạo chi nhánh không tách rời kho. |
| **13** | Kho có `TON_KHO`: 3 đv còn hạn, 5 đv đã tới `HanSuDung <= CURRENT_DATE`, cộng thêm 4 đv đang chuyển đến; ngưỡng = 5. | Tính tồn báo cáo và kiểm tra cảnh báo `UC-14`, `UC-30`. | `TON_KHO`, `LO_HANG`, `DINH_MUC_TON_KHO`, `CHI_TIET_CHUYEN_KHO`. | `SoLuongTonThucTe = 8`, `SoLuongCoTheBan = 3`, `SoLuongDangChuyenDen = 4`. So ngưỡng với `3 < 5`. | Hiển thị tách bạch 3 số liệu và phát cảnh báo thiếu hàng vì `3 < 5`. | `DR-07`, `DR-08`, `BR-08`, `BR-12`, `BR-22`, `DEC-53`, `DBT-35`, `RV-31`. | Không lấy `SUM(SoLuongTon)` thô để so sánh ngưỡng. |
| **14** | Hàng hóa `H1` có `LoaiQuanLyHSD = 'CO_HSD'` nhưng thêm lô `L1` với `HanSuDung = NULL`; hoặc bán số lượng `0` / `-1`. | Thêm lô hàng hoặc lập dòng giao dịch. | `HANG_HOA`, `LO_HANG`, các bảng chi tiết. | Kiểm tra điều kiện `HanSuDung` theo `LoaiQuanLyHSD`; `CHECK (SoLuong > 0)` cho số lượng giao dịch. | Từ chối lô thiếu hạn khi hàng quản lý hạn; từ chối số lượng `<= 0`. | `DR-06`, `BR-10`, `BR-13`, `DEC-44`, `DBT-05`, `RV-32`. | Chốt cơ chế kiểm tra chéo bảng `HANG_HOA` – `LO_HANG` tại bước vật lý. |

---

## Phần 6 · Tổng hợp lộ trình xử lý toàn bộ 45 vấn đề (`RV-01`..`RV-45`)

Bảng dưới đây khép lại chuỗi rà soát 16A–16E, phân loại đích xử lý cho **đủ 45 mã RV** từ [rà soát ERD cũ](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md) để sinh viên làm theo từng bước của [03-database-design-workbook.md](03-database-design-workbook.md):

| Giai đoạn xử lý tiếp theo | Các mã RV thuộc phạm vi | Công việc cụ thể sinh viên cần thực hiện (AI hỗ trợ rà soát) |
| --- | --- | --- |
| **1. Cập nhật [bản thiết kế cũ](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) (hoàn thiện ERD chính thức)** | `RV-01`..`RV-03` (`DOI_SOAT_GIAO_DICH` ở 16A.2), `RV-09`..`RV-16` (nguồn `TON_KHO`, đích `BIEN_DONG_KHO`, lịch sử đổi lô, số đếm/duyệt & mốc hoàn tất chuyển), `RV-19`..`RV-24` (mốc 0đ, tách `MaNVTiepNhan`/`MaQuanLyDuyet`, nối FK `TAI_KHOAN`), `RV-28` (`NguonThaoTac` audit), `RV-30` (tình trạng trả hỗn hợp), `RV-43`, `RV-44` | Chốt các lựa chọn thiết kế còn mở từ 16A–16E, cập nhật 6 trang [bản thiết kế cũ](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) cho thống nhất chú giải, bỏ đường lặp P4/P5, xuất thử Draw.io Desktop kiểm tra trực quan. |
| **2. Mô hình quan hệ, chuẩn hóa (1NF/2NF/3NF) & Từ điển dữ liệu** | `RV-17`, `RV-18`, `RV-25`, `RV-32`, `RV-33`..`RV-41` (dư thừa/dẫn xuất, lặp khóa cha–con), `RV-42` (danh mục `QUYEN_HAN`), `RV-45` (đối chiếu đề gốc giảng viên) | Sinh viên tự chuyển ERD sang mô hình quan hệ, liệt kê phụ thuộc hàm, chứng minh 1NF/2NF/3NF (ít nhất 3 quan hệ + kiểm tra nối không mất mát), chốt giữ/bỏ các cột dẫn xuất và lập từ điển cột PostgreSQL 17 đầy đủ `NULL`/`DEFAULT`/`CHECK`/`UNIQUE`. |
| **3. Thiết kế vật lý PostgreSQL 17, Migration & kiểm thử `DBT-01`..`DBT-35`** | `RV-04`..`RV-08` (khóa cạnh tranh, chống lặp pha/hiệu ứng, idempotency `MaYeuCau`), `RV-26` (trigger chống chu trình danh mục), `RV-27` (transaction tạo chi nhánh + kho), `RV-29` (lọc bí mật & phân quyền log), `RV-31` (view/truy vấn tồn có thể bán), `RV-42` (`db_admin`/`db_app`/`db_readonly`) | Viết migration SQL tuần tự trên PostgreSQL 17, tạo trigger tích điểm (`BR-35`) / chống chu trình / audit, tạo dữ liệu giả lập (bộ nhỏ + bộ lớn hiệu năng), chạy toàn bộ `DBT-01`..`DBT-35`, `TC`, `TN`, `TP`, backup/restore và ghi biên bản kết quả thực tế. |

---

## Các quyết định sinh viên cần chốt trước khi sửa [bản thiết kế cũ](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio)

1. **Cách biểu diễn tình trạng hàng trả hỗn hợp (`RV-30`) và lặp `MaChiTietHoaDonGoc` / `SoLuongNhapLai` (`RV-39`, `RV-40`)** trên Trang 5.
2. **Cách lưu lịch sử kiểm đếm / duyệt chênh lệch (`RV-14`, `RV-16`, `RV-38`)** và bảng `LICH_SU_DIEU_CHINH_LO_CHUYEN` (`RV-13`) trên Trang 3.
3. **Cách nối nguồn nhận của `TON_KHO` (`RV-09`..`RV-11`)** và cấu trúc tham chiếu chứng từ của `BIEN_DONG_KHO` (`RV-12`) trên Trang 2 (ưu tiên **Phương án B** cho chuyển kho theo 16D).
4. **Thiết kế tích hợp `DOI_SOAT_GIAO_DICH` (`RV-01`..`RV-03`, `16A.2`)** vào Trang 4 và mốc `ThoiGianHoanTat` cho hóa đơn 0 đồng (`RV-20`, `RV-22`).
5. **Tách `MaNVTiepNhan` & `MaQuanLyDuyet` (`RV-24`)**, bổ sung `NguonThaoTac` trên `NHAT_KY_HE_THONG` (`RV-28`), và chốt toàn bộ đích FK `TAI_KHOAN.MaNhanVien` trên P2–P6.
6. **Đối chiếu đề gốc / slide giảng viên (`RV-45`)** trước khi khóa số lượng thực thể và chuyển sang bước mô hình quan hệ, chuẩn hóa.
