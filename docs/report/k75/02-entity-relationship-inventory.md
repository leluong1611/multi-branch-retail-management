> **Căn cứ lịch sử 020.** Khi áp dụng cho 021, bỏ LoaiBienDong khỏi LICH_SU_DIEM. Xem [chương 3](chapter-03.md) và [ERD 021](ERD-021.md).

> Bản trích đối chiếu trước e21b47f. Với ERD, Use Case, Q04 và rubric, dùng kết luận tại [hồ sơ K75](README.md).

# 02 · Kiểm kê quan hệ và lực lượng

Đọc một hàng theo hai chiều. Cột thứ tư đếm số cha với **một dòng con**. Cột thứ năm đếm số con với **một dòng cha**. Căn cứ vào nullable, FK, khóa duy nhất và điều kiện lọc trong [01](01-current-schema.md). Cả 39 FK và 38 CHECK đều bật và trusted. Tất cả FK có ON UPDATE và ON DELETE là NO ACTION. Không có xóa dây chuyền qua các FK này.

Một FK không NULL yêu cầu một cha hợp lệ. FK cho phép NULL có thể chưa tham chiếu. Không FK nào tự buộc cha phải có dòng con. Các cận dưới theo trạng thái được xét riêng. N là nhiều, không phải số đo trên demo.

| FK | Con | Cha | Cha/con | Con/cha | Căn cứ giới hạn trên |
| --- | --- | --- | --- | --- | --- |
| FK_BDK_BAN | `BIEN_DONG_KHO(MaChiTietHoaDon)` | `CHI_TIET_HOA_DON(MaChiTietHoaDon)` | 0..1 | 0..1 | UX_BDK_BAN khi khác NULL |
| FK_BDK_CHUYEN | `BIEN_DONG_KHO(MaChiTietChuyen)` | `CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)` | 0..1 | 0..2 | UX_BDK_CHUYEN + CHECK loại và nguồn |
| FK_BDK_NHAP | `BIEN_DONG_KHO(MaChiTietNhap)` | `CHI_TIET_PHIEU_NHAP(MaChiTietNhap)` | 0..1 | 0..1 | UX_BDK_NHAP khi khác NULL |
| FK_BDK_TONKHO | `BIEN_DONG_KHO(MaKho,MaHangHoa)` | `TON_KHO(MaKho,MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_BDK_XUAT | `BIEN_DONG_KHO(MaChiTietXuat)` | `CHI_TIET_PHIEU_XUAT(MaChiTietXuat)` | 0..1 | 0..1 | UX_BDK_XUAT khi khác NULL |
| FK_CLCK_CHITIET | `CHENH_LECH_CHUYEN_KHO(MaChiTietChuyen)` | `CHI_TIET_CHUYEN_KHO(MaChiTietChuyen)` | 1 | 0..1 | UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen |
| FK_CLCK_NHANVIEN | `CHENH_LECH_CHUYEN_KHO(MaNVXuLy)` | `TAI_KHOAN(MaNhanVien)` | 0..1 | 0..N | FK không duy nhất |
| FK_CTCK_HANGHOA | `CHI_TIET_CHUYEN_KHO(MaHangHoa)` | `HANG_HOA(MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_CTCK_PHIEUCHUYEN | `CHI_TIET_CHUYEN_KHO(MaPhieuChuyen)` | `PHIEU_CHUYEN_KHO(MaPhieuChuyen)` | 1 | 0..N | FK không duy nhất |
| FK_CTHD_HANGHOA | `CHI_TIET_HOA_DON(MaHangHoa)` | `HANG_HOA(MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_CTHD_HOADON | `CHI_TIET_HOA_DON(MaHoaDon)` | `HOA_DON(MaHoaDon)` | 1 | 0..N | FK không duy nhất |
| FK_CTPN_HANGHOA | `CHI_TIET_PHIEU_NHAP(MaHangHoa)` | `HANG_HOA(MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_CTPN_PHIEUNHAP | `CHI_TIET_PHIEU_NHAP(MaPhieuNhap)` | `PHIEU_NHAP(MaPhieuNhap)` | 1 | 0..N | FK không duy nhất |
| FK_CTPX_HANGHOA | `CHI_TIET_PHIEU_XUAT(MaHangHoa)` | `HANG_HOA(MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_CTPX_PHIEUXUAT | `CHI_TIET_PHIEU_XUAT(MaPhieuXuat)` | `PHIEU_XUAT(MaPhieuXuat)` | 1 | 0..N | FK không duy nhất |
| FK_DANHMUC_CHA | `DANH_MUC(MaDanhMucCha)` | `DANH_MUC(MaDanhMuc)` | 0..1 | 0..N | FK không duy nhất |
| FK_HANGHOA_DANHMUC | `HANG_HOA(MaDanhMuc)` | `DANH_MUC(MaDanhMuc)` | 1 | 0..N | FK không duy nhất |
| FK_HD_CHINHANH | `HOA_DON(MaChiNhanh)` | `CHI_NHANH(MaChiNhanh)` | 1 | 0..N | FK không duy nhất |
| FK_HD_KHACHHANG | `HOA_DON(MaKhachHang)` | `KHACH_HANG(MaKhachHang)` | 0..1 | 0..N | FK không duy nhất |
| FK_HD_NHANVIEN | `HOA_DON(MaNhanVien)` | `TAI_KHOAN(MaNhanVien)` | 1 | 0..N | FK không duy nhất |
| FK_KHO_CHINHANH | `KHO_HANG(MaChiNhanh)` | `CHI_NHANH(MaChiNhanh)` | 1 | 0..1 | UQ_KHO_HANG_MaChiNhanh |
| FK_LSD_HOADON | `LICH_SU_DIEM(MaHoaDon)` | `HOA_DON(MaHoaDon)` | 1 | 0..1 | UQ_LICH_SU_DIEM_MaHoaDon |
| FK_LSD_KHACHHANG | `LICH_SU_DIEM(MaKhachHang)` | `KHACH_HANG(MaKhachHang)` | 1 | 0..N | FK không duy nhất |
| FK_NK_NHANVIEN | `NHAT_KY_HE_THONG(MaNhanVien)` | `TAI_KHOAN(MaNhanVien)` | 0..1 | 0..N | FK không duy nhất |
| FK_PCK_KHODICH | `PHIEU_CHUYEN_KHO(MaKhoDich)` | `KHO_HANG(MaKho)` | 1 | 0..N | FK không duy nhất |
| FK_PCK_KHONGUON | `PHIEU_CHUYEN_KHO(MaKhoNguon)` | `KHO_HANG(MaKho)` | 1 | 0..N | FK không duy nhất |
| FK_PCK_NVLAP | `PHIEU_CHUYEN_KHO(MaNVLap)` | `TAI_KHOAN(MaNhanVien)` | 1 | 0..N | FK không duy nhất |
| FK_PCK_NVNHAN | `PHIEU_CHUYEN_KHO(MaNVNhan)` | `TAI_KHOAN(MaNhanVien)` | 0..1 | 0..N | FK không duy nhất |
| FK_PCK_NVXUAT | `PHIEU_CHUYEN_KHO(MaNVXuat)` | `TAI_KHOAN(MaNhanVien)` | 0..1 | 0..N | FK không duy nhất |
| FK_PN_KHO | `PHIEU_NHAP(MaKho)` | `KHO_HANG(MaKho)` | 1 | 0..N | FK không duy nhất |
| FK_PN_NCC | `PHIEU_NHAP(MaNhaCungCap)` | `NHA_CUNG_CAP(MaNhaCungCap)` | 1 | 0..N | FK không duy nhất |
| FK_PN_NV | `PHIEU_NHAP(MaNhanVien)` | `TAI_KHOAN(MaNhanVien)` | 1 | 0..N | FK không duy nhất |
| FK_PX_KHO | `PHIEU_XUAT(MaKho)` | `KHO_HANG(MaKho)` | 1 | 0..N | FK không duy nhất |
| FK_PX_NV | `PHIEU_XUAT(MaNhanVien)` | `TAI_KHOAN(MaNhanVien)` | 1 | 0..N | FK không duy nhất |
| FK_TK_CHINHANH | `TAI_KHOAN(MaChiNhanh)` | `CHI_NHANH(MaChiNhanh)` | 0..1 | 0..N | FK không duy nhất |
| FK_TK_VAITRO | `TAI_KHOAN(MaVaiTro)` | `VAI_TRO(MaVaiTro)` | 1 | 0..N | FK không duy nhất |
| FK_TT_HOADON | `THANH_TOAN(MaHoaDon)` | `HOA_DON(MaHoaDon)` | 1 | 0..1 | UQ_THANH_TOAN_MaHoaDon |
| FK_TKHO_HANGHOA | `TON_KHO(MaHangHoa)` | `HANG_HOA(MaHangHoa)` | 1 | 0..N | FK không duy nhất |
| FK_TKHO_KHO | `TON_KHO(MaKho)` | `KHO_HANG(MaKho)` | 1 | 0..N | FK không duy nhất |


## Quan hệ phụ thuộc trạng thái và tầng thực thi

| Nghiệp vụ | SQL khai báo | Phần cần mã thực thi hoặc kiểm chứng |
|---|---|---|
| Chi nhánh – kho | UQ trên MaChiNhanh của kho tạo cận 0..1 | CBR-02 muốn 1..1. sp_WebLuuDanhSach tạo cả hai trong giao dịch (015, L88–100). FK không cấm chi nhánh đứng riêng |
| Danh mục | FK tự tham chiếu, CK_DANHMUC_CHA chặn chính nó | CBR-23 cần chống chu trình nhiều cấp. 015 L107–120 khóa ứng dụng và duyệt tổ tiên |
| Tài khoản | FK vai trò bắt buộc, FK chi nhánh tùy chọn | 015 L67–74 buộc VT03–05 có chi nhánh, VT01–02 không gắn. Program.cs, Services/LiveAccountCookieEvents.cs, controller và hàm SQL xét phiên và quyền. FK đơn lẻ không xác nhận nhân viên làm đúng kho |
| Phiếu và dòng | FK từ dòng không bắt phiếu có dòng | Nháp có thể rỗng. Kiểm tra trước xác nhận ở 003–006, ví dụ 006 L37–38 từ chối tổng NULL |
| Chuyển | Hai FK đến KHO_HANG, CK_PCK_KHO buộc khác nhau. Ba FK người lập, xuất, nhận có vai trò khác nhau | CK_PCK_NHANVIEN ghép mã với thời gian. CK_CLCK_XULY buộc người xử lý khi DA_XU_LY. 005 điều phối kho gửi, nhận và chênh lệch |
| Sổ kho | FK ghép về TON_KHO. CK_BDK_NGUON chọn đúng một trong bốn nguồn, CK_BDK_CHIEU ràng dấu và loại. Một dòng chuyển có tối đa một lần xuất và một lần nhập | Cặp kho–hàng tồn tại chưa bảo đảm đúng hàng và đúng kho của chứng từ. Thủ tục 003–006 lấy chúng từ chứng từ. Không suy rằng nhập luôn có ngay khi xuất |
| Hóa đơn | UQ thanh toán theo hóa đơn. FK KHACH_HANG có thể trống | 006 ghi thanh toán và hoàn tất trong một giao dịch. Trigger 007 trên UPDATE từ chối hoàn tất thiếu thanh toán. Không kết luận mọi INSERT trực tiếp đều qua trigger UPDATE |
| Điểm | MaHoaDon duy nhất ở sổ điểm, có FK khách và FK hóa đơn riêng | Trigger 007 lấy khách từ hóa đơn. Hai FK không tự kiểm tra cùng khách. Hóa đơn lẻ hoặc dưới 10.000 đồng có thể không có dòng điểm |
| Nhật ký | MaNhanVien tùy chọn | LoaiDoiTuong và MaDoiTuong là tham chiếu theo loại, không phải FK tới mọi bảng. Trigger 007 và thủ tục 015 ghi các sự kiện khác nhau |
| Phiên bản | sys.tables.history_table_id liên kết bảng hiện hành và lịch sử | Hệ thống temporal quản lý phiên bản. Không vẽ FK từ từng bản cũ về hàng hiện tại nếu catalog không khai báo |

## Gợi ý sinh viên kiểm tra

Phân biệt N–N ở mức khái niệm với các FK vật lý. Kho và hàng nối qua TON_KHO, hóa đơn và hàng nối qua CHI_TIET_HOA_DON. Ở chiều nhập, cùng một hàng có thể xuất hiện nhiều dòng trên một phiếu vì không có UQ cặp. Không ngầm cho mọi bảng chi tiết là thực thể yếu chỉ vì có FK. Với từng nét, sinh viên giải thích khóa định danh và thời điểm tham gia bắt buộc.
