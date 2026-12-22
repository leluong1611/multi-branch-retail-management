# Đối chiếu DBeaver và hướng dẫn tự thiết kế · 021

**PARTIAL về học thuật.** Đây là bản kiểm tra kỹ thuật từ metadata, có AI hỗ trợ. Tệp XML giữ bố cục tham chiếu 020 vì migration 021 chỉ bỏ cột hằng trong sổ điểm. Không dùng tệp này làm bằng chứng sinh viên tự vẽ. Chưa chạy DBeaver để xác nhận kết nối trên máy đích.

## Tự làm trước khi xem đáp án kỹ thuật

1. Từ SRS và bảng 2.1–2.4, ghi vai trò, sự kiện, thông tin cần lưu, định danh và quy tắc chưa duyệt. Tự vẽ trên một sơ đồ trống, tách dữ liệu ở thời điểm bán khỏi giá hiện hành.
2. Với từng cặp, hỏi một đối tượng có thể tồn tại trước đối tượng kia không, có thể có nhiều hơn một không. Ghi min và max ở cả hai đầu, kể cả phiếu nháp, danh mục gốc và điều chuyển nhân viên.
3. Tự xác định cách biểu diễn N–N và tính tối thiểu của khóa ghép. Lưu bản cá nhân, ngày, lý do và các phương án đã loại. Sau đó mới mở bản kiểm tra.
4. Đánh dấu khác biệt theo mẫu cuối trang. Ghi rõ phần hỗ trợ AI. Chỉ xác nhận sau khi giải thích được quan hệ và đối chiếu quy định giảng viên.

## Mở bản tham chiếu có thể chỉnh bố cục

Sao chép tệp vào thư mục Diagrams của dự án DBeaver. Dùng kết nối chỉ đọc tới bản SQL Server thử riêng đã ở 021, schema dbo. XML tham chiếu mã kết nối và tên catalog của dự án gốc, không chứa mật khẩu. Không mở mặc định vào demo. Nếu mã kết nối hoặc tên catalog khác, tạo sơ đồ mẫu một bảng trong dự án đích, đối chiếu data-source id, path và tiền tố fq-name rồi ánh xạ trên bản sao XML hoặc kéo lại bảng từ kết nối đích. Không đổi FK thật hoặc áp dụng DDL.

Làm mới metadata, hiển thị toàn bộ thuộc tính, kiểu và khóa. Chọn Crow’s Foot nếu có. Xác nhận LICH_SU_DIEM có 5 cột, không còn LoaiBienDong. BIEN_DONG_KHO vẫn có cột này. Tệp .erd lấy thuộc tính từ database khi mở. Nếu thấy 6 cột ở sổ điểm, kiểm tra lại kết nối và cache. Lưu bản sao, đóng và mở lại trước khi xuất ảnh.

| Tệp XML | Bảng | FK nội bộ |
|---|---:|---:|
| [00-Tong-the-021.erd](DBeaver-021/00-Tong-the-021.erd) | 23 | 39 |
| [01-To-chuc-021.erd](DBeaver-021/01-To-chuc-021.erd) | 5 | 4 |
| [02-Danh-muc-021.erd](DBeaver-021/02-Danh-muc-021.erd) | 5 | 4 |
| [03-Nhap-xuat-021.erd](DBeaver-021/03-Nhap-xuat-021.erd) | 10 | 14 |
| [04-Chuyen-kho-021.erd](DBeaver-021/04-Chuyen-kho-021.erd) | 8 | 13 |
| [05-Ban-hang-021.erd](DBeaver-021/05-Ban-hang-021.erd) | 8 | 9 |
| [06-So-kho-021.erd](DBeaver-021/06-So-kho-021.erd) | 8 | 11 |

## Kiểm tra schema 021

[ERD](ERD-021.md) · [Lược đồ](Luoc-do-quan-he-021.md) · [Từ điển](04-data-dictionary.csv) · [Biên bản tích hợp](evidence/integration-021.txt)

Đối chiếu ngoại tuyến với bản catalog 021 đã lưu và khóa của nền 020 sau khi kiểm tra [thay đổi 021](Migration-021.md). Đã khớp 146 chữ ký cột gồm tên, kiểu, độ dài, precision, scale và NULL cùng 39 tên FK và bảng hai đầu. ERD có 23 bảng, 144 cột, 22 PK. Ngoài ERD có WebComposeMigration với 2 cột và 1 PK. HANG_HOA_HISTORY không có PK. NHAT_KY_HE_THONG là nhật ký kỹ thuật trong ERD.

Một dòng con tham chiếu đúng một cha khi mọi cột FK bắt buộc. Nếu có cột cho phép NULL thì có thể không trỏ đến cha. Một cha có thể chưa có con. UNIQUE hoặc PK trên tập cột FK giới hạn một con, kể cả chỉ mục lọc nếu mọi dòng thực sự tham chiếu đều thỏa bộ lọc. Với khóa ghép phải xét toàn bộ cặp. Ví dụ hai chiều chuyển cùng MaChiTietChuyen không bị loại chỉ bởi UQ ghép thêm LoaiBienDong. Yêu cầu hóa đơn hoàn tất có ít nhất một dòng thuộc thủ tục, không suy ra từ FK.

| FK | Con → cha | Cha trên một con | Con trên một cha | Căn cứ giới hạn |
|---|---|---|---|---|
|FK_BDK_BAN|BIEN_DONG_KHO(MaChiTietHoaDon) → CHI_TIET_HOA_DON(MaChiTietHoaDon)|0..1|0..1|UX_BDK_BAN|
|FK_BDK_CHUYEN|BIEN_DONG_KHO(MaChiTietChuyen) → CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)|0..1|0..N|Không có UQ tương ứng|
|FK_BDK_NHAP|BIEN_DONG_KHO(MaChiTietNhap) → CHI_TIET_PHIEU_NHAP(MaChiTietNhap)|0..1|0..1|UX_BDK_NHAP|
|FK_BDK_TONKHO|BIEN_DONG_KHO(MaKho,MaHangHoa) → TON_KHO(MaKho,MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_BDK_XUAT|BIEN_DONG_KHO(MaChiTietXuat) → CHI_TIET_PHIEU_XUAT(MaChiTietXuat)|0..1|0..1|UX_BDK_XUAT|
|FK_CLCK_CHITIET|CHENH_LECH_CHUYEN_KHO(MaChiTietChuyen) → CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)|1|0..1|UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen|
|FK_CLCK_NHANVIEN|CHENH_LECH_CHUYEN_KHO(MaNVXuLy) → TAI_KHOAN(MaNhanVien)|0..1|0..N|Không có UQ tương ứng|
|FK_CTCK_HANGHOA|CHI_TIET_CHUYEN_KHO(MaHangHoa) → HANG_HOA(MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_CTCK_PHIEUCHUYEN|CHI_TIET_CHUYEN_KHO(MaPhieuChuyen) → PHIEU_CHUYEN_KHO(MaPhieuChuyen)|1|0..N|Không có UQ tương ứng|
|FK_CTHD_HANGHOA|CHI_TIET_HOA_DON(MaHangHoa) → HANG_HOA(MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_CTHD_HOADON|CHI_TIET_HOA_DON(MaHoaDon) → HOA_DON(MaHoaDon)|1|0..N|Không có UQ tương ứng|
|FK_CTPN_HANGHOA|CHI_TIET_PHIEU_NHAP(MaHangHoa) → HANG_HOA(MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_CTPN_PHIEUNHAP|CHI_TIET_PHIEU_NHAP(MaPhieuNhap) → PHIEU_NHAP(MaPhieuNhap)|1|0..N|Không có UQ tương ứng|
|FK_CTPX_HANGHOA|CHI_TIET_PHIEU_XUAT(MaHangHoa) → HANG_HOA(MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_CTPX_PHIEUXUAT|CHI_TIET_PHIEU_XUAT(MaPhieuXuat) → PHIEU_XUAT(MaPhieuXuat)|1|0..N|Không có UQ tương ứng|
|FK_DANHMUC_CHA|DANH_MUC(MaDanhMucCha) → DANH_MUC(MaDanhMuc)|0..1|0..N|Không có UQ tương ứng|
|FK_HANGHOA_DANHMUC|HANG_HOA(MaDanhMuc) → DANH_MUC(MaDanhMuc)|1|0..N|Không có UQ tương ứng|
|FK_HD_CHINHANH|HOA_DON(MaChiNhanh) → CHI_NHANH(MaChiNhanh)|1|0..N|Không có UQ tương ứng|
|FK_HD_KHACHHANG|HOA_DON(MaKhachHang) → KHACH_HANG(MaKhachHang)|0..1|0..N|Không có UQ tương ứng|
|FK_HD_NHANVIEN|HOA_DON(MaNhanVien) → TAI_KHOAN(MaNhanVien)|1|0..N|Không có UQ tương ứng|
|FK_KHO_CHINHANH|KHO_HANG(MaChiNhanh) → CHI_NHANH(MaChiNhanh)|1|0..1|UQ_KHO_HANG_MaChiNhanh|
|FK_LSD_HOADON|LICH_SU_DIEM(MaHoaDon) → HOA_DON(MaHoaDon)|1|0..1|UQ_LICH_SU_DIEM_MaHoaDon|
|FK_LSD_KHACHHANG|LICH_SU_DIEM(MaKhachHang) → KHACH_HANG(MaKhachHang)|1|0..N|Không có UQ tương ứng|
|FK_NK_NHANVIEN|NHAT_KY_HE_THONG(MaNhanVien) → TAI_KHOAN(MaNhanVien)|0..1|0..N|Không có UQ tương ứng|
|FK_PCK_KHODICH|PHIEU_CHUYEN_KHO(MaKhoDich) → KHO_HANG(MaKho)|1|0..N|Không có UQ tương ứng|
|FK_PCK_KHONGUON|PHIEU_CHUYEN_KHO(MaKhoNguon) → KHO_HANG(MaKho)|1|0..N|Không có UQ tương ứng|
|FK_PCK_NVLAP|PHIEU_CHUYEN_KHO(MaNVLap) → TAI_KHOAN(MaNhanVien)|1|0..N|Không có UQ tương ứng|
|FK_PCK_NVNHAN|PHIEU_CHUYEN_KHO(MaNVNhan) → TAI_KHOAN(MaNhanVien)|0..1|0..N|Không có UQ tương ứng|
|FK_PCK_NVXUAT|PHIEU_CHUYEN_KHO(MaNVXuat) → TAI_KHOAN(MaNhanVien)|0..1|0..N|Không có UQ tương ứng|
|FK_PN_KHO|PHIEU_NHAP(MaKho) → KHO_HANG(MaKho)|1|0..N|Không có UQ tương ứng|
|FK_PN_NCC|PHIEU_NHAP(MaNhaCungCap) → NHA_CUNG_CAP(MaNhaCungCap)|1|0..N|Không có UQ tương ứng|
|FK_PN_NV|PHIEU_NHAP(MaNhanVien) → TAI_KHOAN(MaNhanVien)|1|0..N|Không có UQ tương ứng|
|FK_PX_KHO|PHIEU_XUAT(MaKho) → KHO_HANG(MaKho)|1|0..N|Không có UQ tương ứng|
|FK_PX_NV|PHIEU_XUAT(MaNhanVien) → TAI_KHOAN(MaNhanVien)|1|0..N|Không có UQ tương ứng|
|FK_TKHO_HANGHOA|TON_KHO(MaHangHoa) → HANG_HOA(MaHangHoa)|1|0..N|Không có UQ tương ứng|
|FK_TKHO_KHO|TON_KHO(MaKho) → KHO_HANG(MaKho)|1|0..N|Không có UQ tương ứng|
|FK_TK_CHINHANH|TAI_KHOAN(MaChiNhanh) → CHI_NHANH(MaChiNhanh)|0..1|0..N|Không có UQ tương ứng|
|FK_TK_VAITRO|TAI_KHOAN(MaVaiTro) → VAI_TRO(MaVaiTro)|1|0..N|Không có UQ tương ứng|
|FK_TT_HOADON|THANH_TOAN(MaHoaDon) → HOA_DON(MaHoaDon)|1|0..1|UQ_THANH_TOAN_MaHoaDon|

## Sinh viên tự xác nhận

- Tên tệp tự thiết kế, ngày, phiên bản và nguồn yêu cầu …
- Quan hệ, lực lượng đã vẽ, căn cứ SQL hay nghiệp vụ, chênh lệch và quyết định …
- Phần tự làm, phần AI hỗ trợ, vấn đề xin ý kiến, người xác nhận …
