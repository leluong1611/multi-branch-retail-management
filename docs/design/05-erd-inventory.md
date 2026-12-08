# Kiểm kê ERD toàn hệ thống

Nguồn kiểm kê là XML của [erd.drawio](erd.drawio). Kết quả đối chiếu nghiệp vụ nằm trong [báo cáo rà soát](06-erd-review.md) và [ma trận truy vết](07-erd-traceability-matrix.md).

| Trang | Thực thể thật | Thuộc tính | Đường nghiệp vụ | Ô tham chiếu |
| --- | ---: | ---: | ---: | ---: |
| 1 · Dữ liệu nền | 6 | 29 | 4 | 0 |
| 2 · Nhập kho, xuất kho và tồn kho | 8 | 45 | 13 | 7 |
| 3 · Chuyển kho | 4 | 28 | 7 | 4 |
| 4 · Bán hàng và thanh toán | 4 | 24 | 8 | 5 |
| 5 · Khách hàng, điểm thưởng và trả hàng | 5 | 33 | 10 | 4 |
| 6 · Tài khoản, phân quyền và nhật ký | 5 | 23 | 5 | 1 |
| **Tổng** | **32** | **182** | **47** | **21** |

Đếm 46 quan hệ logic khi gộp đường KHACH_HANG–HOA_DON xuất hiện ở trang 4 và 5. Hai đường kho nguồn và kho đích là hai vai trò riêng. Số thuộc tính bao gồm từng hàng thuộc tính vẽ trong XML, kể cả mục chứng từ liên quan đang chờ chốt cấu trúc. Ô tham chiếu và đường minh họa ký pháp trong chú giải nằm ngoài số thực thể và đường nghiệp vụ.

PK ghép được liệt kê dưới từng phần. Nhãn UNIQUE, NULL, NOT NULL, DEFAULT và các ghi chú điều kiện lấy từ trang nguồn. PK bắt buộc theo ý nghĩa khóa chính. Với thuộc tính thiếu ký hiệu bắt buộc hoặc tùy chọn, cần xác nhận trước mô hình quan hệ. Dấu hỏi biểu thị lực lượng tối thiểu chưa chốt hoặc phụ thuộc trạng thái. Dấu sao biểu thị quan hệ dự kiến hoặc cần đọc kèm ghi chú. Lực lượng ghi cạnh mỗi thực thể mô tả số bản ghi của thực thể đó ứng với một bản ghi ở đầu còn lại.

## Trang 1 · Dữ liệu nền

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| CHI_NHANH | PK  MaChiNhanh; TenChiNhanh; DiaChi; SoDienThoai; TrangThai | MaChiNhanh | — |
| KHO_HANG | PK  MaKho; FK  MaChiNhanh (UNIQUE, NOT NULL); TenKho; TrangThai | MaKho | MaChiNhanh → CHI_NHANH.MaChiNhanh |
| DANH_MUC | PK  MaDanhMuc; TenDanhMuc; MoTa; FK  MaDanhMucCha (NULL) | MaDanhMuc | MaDanhMucCha → DANH_MUC.MaDanhMuc |
| HANG_HOA | PK  MaHangHoa; TenHangHoa; FK  MaDanhMuc; DonViTinh; GiaBan; LoaiQuanLyHSD; TrangThai; MaVach (NULL) | MaHangHoa | MaDanhMuc → DANH_MUC.MaDanhMuc |
| LO_HANG | PK  MaLo; PK, FK  MaHangHoa; HanSuDung | (MaHangHoa, MaLo) | MaHangHoa → HANG_HOA.MaHangHoa |
| NHA_CUNG_CAP | PK  MaNhaCungCap; TenNhaCungCap; DiaChi; SoDienThoai; NguoiLienHe | MaNhaCungCap | — |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| CHI_NHANH | 1..1 | KHO_HANG | 1..1 | 1 : 1 |
| DANH_MUC | 1..1 | HANG_HOA | 0..N | — |
| HANG_HOA | 1..1 | LO_HANG | 0..N | — |
| DANH_MUC | 0..1 | DANH_MUC | 0..N | — |

## Trang 2 · Nhập kho, xuất kho và tồn kho

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| PHIEU_NHAP | PK  MaPhieuNhap; FK  MaKho; FK  MaNhaCungCap; MaNhanVien  [FK dự kiến]; ThoiGianLap; ThoiGianXacNhan [NULL khi chưa xác nhận]; TrangThai | MaPhieuNhap | MaKho → KHO_HANG.MaKho; MaNhaCungCap → NHA_CUNG_CAP.MaNhaCungCap; MaNhanVien → TAI_KHOAN.MaNhanVien (dự kiến) |
| PHIEU_XUAT | PK  MaPhieuXuat; FK  MaKho; MaNhanVien  [FK dự kiến]; ThoiGianXuat; LyDoXuat; TrangThai | MaPhieuXuat | MaKho → KHO_HANG.MaKho; MaNhanVien → TAI_KHOAN.MaNhanVien (dự kiến) |
| TON_KHO | PK  MaLanNhan; FK  MaKho; MaHangHoa  [FK ghép 1/2]; MaLo  [FK ghép 2/2]; ThoiGianNhan; SoLuongNhan; SoLuongTon | MaLanNhan | MaKho → KHO_HANG.MaKho; (MaHangHoa, MaLo) → LO_HANG.(MaHangHoa, MaLo) |
| CHI_TIET_PHIEU_NHAP | PK  MaChiTietNhap; FK  MaPhieuNhap; MaHangHoa  [FK ghép 1/2]; MaLo  [FK ghép 2/2]; SoLuongNhap; GiaNhap | MaChiTietNhap | MaPhieuNhap → PHIEU_NHAP.MaPhieuNhap; (MaHangHoa, MaLo) → LO_HANG.(MaHangHoa, MaLo) |
| CHI_TIET_PHIEU_XUAT | PK  MaChiTietXuat; FK  MaPhieuXuat; MaHangHoa  [FK ghép 1/2]; MaLo  [FK ghép 2/2]; SoLuongXuat | MaChiTietXuat | MaPhieuXuat → PHIEU_XUAT.MaPhieuXuat; (MaHangHoa, MaLo) → LO_HANG.(MaHangHoa, MaLo) |
| DINH_MUC_TON_KHO | PK, FK  MaChiNhanh; PK, FK  MaHangHoa; SoLuongTonToiThieu | (MaChiNhanh, MaHangHoa) | MaChiNhanh → CHI_NHANH.MaChiNhanh; MaHangHoa → HANG_HOA.MaHangHoa |
| BIEN_DONG_KHO | PK  MaBienDong; FK  MaKho; MaHangHoa  [FK ghép 1/2]; MaLo  [FK ghép 2/2]; LoaiBienDong; SoLuongBienDong; ThoiGianBienDong; Chứng từ liên quan  [cấu trúc chưa chốt] | MaBienDong | MaKho → KHO_HANG.MaKho; (MaHangHoa, MaLo) → LO_HANG.(MaHangHoa, MaLo) |
| PHAN_BO_XUAT_KHO | PK, FK  MaChiTietXuat; PK, FK  MaLanNhan; SoLuongPhanBo | (MaChiTietXuat, MaLanNhan) | MaChiTietXuat → CHI_TIET_PHIEU_XUAT.MaChiTietXuat; MaLanNhan → TON_KHO.MaLanNhan |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| NHA_CUNG_CAP | 1..1 | PHIEU_NHAP | 0..N | — |
| KHO_HANG | 1..1 | PHIEU_NHAP | 0..N | — |
| KHO_HANG | 1..1 | PHIEU_XUAT | 0..N | — |
| KHO_HANG | 1..1 | TON_KHO | 0..N | — |
| PHIEU_NHAP | 1..1 | CHI_TIET_PHIEU_NHAP | ?..N | ? |
| PHIEU_XUAT | 1..1 | CHI_TIET_PHIEU_XUAT | ?..N | ? |
| LO_HANG | 1..1 | TON_KHO | 0..N | — |
| LO_HANG | 1..1 | CHI_TIET_PHIEU_NHAP | 0..N | — |
| LO_HANG | 1..1 | CHI_TIET_PHIEU_XUAT | 0..N | — |
| CHI_NHANH | 1..1 | DINH_MUC_TON_KHO | 0..N | — |
| HANG_HOA | 1..1 | DINH_MUC_TON_KHO | 0..N | — |
| TON_KHO | 1..1 | PHAN_BO_XUAT_KHO | 0..N | — |
| CHI_TIET_PHIEU_XUAT | 1..1 | PHAN_BO_XUAT_KHO | 0..N | — |

Ô tham chiếu liên trang theo sơ đồ gồm NHA_CUNG_CAP ↗ P1; KHO_HANG ↗ P1; LO_HANG ↗ P1; LO_HANG ↗ P1; LO_HANG ↗ P1; CHI_NHANH ↗ P1; HANG_HOA ↗ P1.

## Trang 3 · Chuyển kho

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| PHIEU_CHUYEN_KHO | PK  MaPhieuChuyen; FK  MaKhoNguon; FK  MaKhoDich; MaNVLap  [FK dự kiến]; MaNVXuat  [FK dự kiến]; MaNVNhan  [FK dự kiến]; ThoiGianLap; ThoiGianXuat; ThoiGianNhan; TrangThai | MaPhieuChuyen | MaKhoNguon → KHO_HANG.MaKho; MaKhoDich → KHO_HANG.MaKho; MaNVLap → TAI_KHOAN.MaNhanVien (dự kiến); MaNVXuat → TAI_KHOAN.MaNhanVien (dự kiến); MaNVNhan → TAI_KHOAN.MaNhanVien (dự kiến) |
| CHI_TIET_CHUYEN_KHO | PK  MaChiTietChuyen; FK  MaPhieuChuyen; MaHangHoa  [FK ghép dự kiến 1/2]; MaLo  [FK ghép dự kiến 2/2]; SoLuongYeuCau; SoLuongThucGui; SoLuongThucNhan | MaChiTietChuyen | MaPhieuChuyen → PHIEU_CHUYEN_KHO.MaPhieuChuyen; (MaHangHoa, MaLo) → LO_HANG.(MaHangHoa, MaLo) (dự kiến) |
| CHENH_LECH_CHUYEN_KHO | PK  MaChenhLech; FK  MaChiTietChuyen; SoLuongChenhLech; SoLuongThatThoat; LyDoChenhLech; MaNVXuLy  [FK dự kiến]; ThoiGianXuLy; TrangThaiXuLy | MaChenhLech | MaChiTietChuyen → CHI_TIET_CHUYEN_KHO.MaChiTietChuyen; MaNVXuLy → TAI_KHOAN.MaNhanVien (dự kiến) |
| PHAN_BO_CHUYEN_KHO | PK, FK  MaChiTietChuyen; PK, FK  MaLanNhan; SoLuongPhanBo | (MaChiTietChuyen, MaLanNhan) | MaChiTietChuyen → CHI_TIET_CHUYEN_KHO.MaChiTietChuyen; MaLanNhan → TON_KHO.MaLanNhan |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| KHO_HANG (kho nguồn) | 1..1 | PHIEU_CHUYEN_KHO | 0..N | — |
| KHO_HANG (kho đích) | 1..1 | PHIEU_CHUYEN_KHO | 0..N | — |
| PHIEU_CHUYEN_KHO | 1..1 | CHI_TIET_CHUYEN_KHO | ?..N | ? |
| LO_HANG | 1..1 | CHI_TIET_CHUYEN_KHO | 0..N | — |
| CHI_TIET_CHUYEN_KHO | 1..1 | CHENH_LECH_CHUYEN_KHO | 0..N | * |
| CHI_TIET_CHUYEN_KHO | 1..1 | PHAN_BO_CHUYEN_KHO | 0..N | — |
| TON_KHO | 1..1 | PHAN_BO_CHUYEN_KHO | 0..N | — |

Ô tham chiếu liên trang theo sơ đồ gồm KHO_HANG ↗ P1 · kho nguồn; KHO_HANG ↗ P1 · kho đích; LO_HANG ↗ P1; TON_KHO ↗ P2.

### Ghi chú từ sơ đồ

- Kho nguồn và kho đích phải khác nhau. Lập phiếu chưa làm thay đổi tồn. Được điều chỉnh lô yêu cầu trước khi xuất nếu lưu lịch sử. Sau khi xác nhận xuất, giữ nguyên thông tin lô thực gửi (DEC-50).
- Phiếu đã xuất phải có ít nhất một dòng hợp lệ. Kiểm tra đủ tồn và FEFO/FIFO. Chỉ giảm tồn kho nguồn khi xác nhận xuất chuyển thành công. Không giảm tồn nguồn hoặc tăng tồn đích hai lần cho cùng lượt chuyển.
- Tổng phân bổ phải bằng số lượng thực gửi khi xác nhận xuất. Phân bổ không vượt tồn từng lần nhận. Kho nguồn, hàng hóa và lô phải khớp. MaLanNhan tham chiếu TON_KHO trang 2. FK ghép (MaHangHoa, MaLo) trỏ đến LO_HANG trang 1.
- Hàng đang vận chuyển chưa tính vào tồn có thể bán tại kho đích. Chỉ tăng tồn khi hoàn tất nhận. Tạo lần nhận tại kho đích theo thời điểm xác nhận nhận tại kho hiện tại để xét FIFO (DEC-49, DEC-53).
- Khi nhận thiếu, quản lý chi nhánh nhận xác nhận số thực nhận, thất thoát và lý do. Khi hoàn tất: thực nhận + thất thoát = thực gửi. Nếu nhận thừa, chờ đối soát đến khi đúng số gửi. Chưa hoàn tất nhận và không cộng phần thừa vào tồn.
- Đích FK của các mã nhân viên. Cách liên kết lần nhận kho đích với chi tiết chuyển. Cách lưu lịch sử đổi lô trước khi xuất. Cấu trúc tham chiếu chứng từ của BIEN_DONG_KHO.
- Cách lưu số quan sát khi nhận thừa và kết quả đối soát. Lực lượng 0..N và lịch sử ghi nhận, xử lý chênh lệch. Khả năng dư thừa của SoLuongChenhLech. Phân biệt mốc kiểm tra nhận với mốc hoàn tất nếu có chênh lệch.

## Trang 4 · Bán hàng và thanh toán

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| HOA_DON | PK  MaHoaDon; FK  MaChiNhanh; MaNhanVien  [FK dự kiến]; FK  MaKhachHang (NULL); ThoiGianGiaoDich; TongTienHang; SoDiemSuDung; SoTienGiam; SoTienPhaiTra; TrangThai | MaHoaDon | MaChiNhanh → CHI_NHANH.MaChiNhanh; MaNhanVien → TAI_KHOAN.MaNhanVien (dự kiến); MaKhachHang → KHACH_HANG.MaKhachHang |
| CHI_TIET_HOA_DON | PK  MaChiTietHoaDon; FK  MaHoaDon; FK  MaHangHoa; SoLuongBan; DonGiaBan | MaChiTietHoaDon | MaHoaDon → HOA_DON.MaHoaDon; MaHangHoa → HANG_HOA.MaHangHoa |
| THANH_TOAN | PK  MaThanhToan; FK  MaHoaDon; PhuongThucThanhToan; SoTienThanhToan; ThoiGianThanhToan; KetQuaThanhToan | MaThanhToan | MaHoaDon → HOA_DON.MaHoaDon |
| PHAN_BO_BAN_HANG | PK, FK  MaChiTietHoaDon; PK, FK  MaLanNhan; SoLuongPhanBo | (MaChiTietHoaDon, MaLanNhan) | MaChiTietHoaDon → CHI_TIET_HOA_DON.MaChiTietHoaDon; MaLanNhan → TON_KHO.MaLanNhan |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| CHI_NHANH | 1..1 | HOA_DON | 0..N | — |
| TAI_KHOAN (dự kiến) | 1..1 | HOA_DON | 0..N | — |
| KHACH_HANG | 0..1 | HOA_DON | 0..N | — |
| HOA_DON | 1..1 | CHI_TIET_HOA_DON | ?..N | ? |
| HANG_HOA | 1..1 | CHI_TIET_HOA_DON | 0..N | — |
| HOA_DON | 1..1 | THANH_TOAN | 0..N | * |
| CHI_TIET_HOA_DON | 1..1 | PHAN_BO_BAN_HANG | 0..N | — |
| TON_KHO | 1..1 | PHAN_BO_BAN_HANG | 0..N | — |

Ô tham chiếu liên trang theo sơ đồ gồm CHI_NHANH ↗ P1; Nhân viên bán hàng · FK dự kiến P6; KHACH_HANG ↗ P5 · dự kiến; HANG_HOA ↗ P1; TON_KHO ↗ P2.

### Ghi chú từ sơ đồ

- Hóa đơn hoàn tất có ít nhất một dòng hợp lệ. DonGiaBan là giá tại giao dịch. Giá hiện tại thay đổi không làm tính lại hóa đơn cũ. Khách vãng lai không tích hoặc dùng điểm. Một điểm bằng 100 đồng. Điểm dùng không vượt số dư và tiền giảm không vượt giá trị hóa đơn.
- Số lượng bán và phân bổ phải dương. Không vượt tồn có thể bán, loại trừ lô hết hạn và hàng đang vận chuyển. Áp dụng FEFO/FIFO. Khi hoàn tất, mỗi dòng có ít nhất một phân bổ, tổng phân bổ bằng số lượng bán. Lần nhận phải đúng hàng và kho của chi nhánh bán.
- Số tiền phải trả không âm. Khi lớn hơn 0, chỉ xác nhận thành công một lần với tiền mặt hoặc chuyển khoản. Thực trả 0 ghi số tiền 0 và thời điểm xác nhận, không yêu cầu phương thức bằng tiền và không cộng điểm mới. Cách biểu diễn xác nhận 0 đồng còn cần rà soát.
- Xác nhận hóa đơn, cập nhật tồn và điểm trong cùng giao dịch CSDL. Trigger tích điểm theo số tiền thực trả, đúng điều kiện và không cộng trùng. Không giảm tồn hai lần, không xóa vật lý hóa đơn đã phát sinh (BR-05, BR-17, BR-31, BR-35).
- Có thể đã nhận tiền trước khi giao dịch CSDL hoàn tất. Nếu giao dịch hoàn tác, bằng chứng đối soát vẫn phải truy được độc lập: mã đối soát, số tiền, thời gian, nhân viên, phương thức, trạng thái và kết quả xử lý. Nếu CSDL ngừng hoàn toàn, cần bằng chứng bên ngoài trước khi xử lý lại. Tránh thu hoặc hoàn tiền, trừ tồn và cộng điểm trùng.
- Chốt đích FK MaNhanVien và liên kết TAI_KHOAN (P6), KHACH_HANG (P5). Phân biệt lúc lập với lúc hoàn tất hóa đơn, số dòng tối thiểu khi nháp, cách lưu lần thanh toán thất bại và xác nhận 0 đồng. THANH_TOAN chỉ lưu giao dịch nghiệp vụ, cần rà soát riêng cấu trúc đối soát DEC-52.
- Liên kết phân bổ bán với trả hàng và tham chiếu chứng từ của BIEN_DONG_KHO. Kiểm tra khả năng dư thừa của TongTienHang, SoTienGiam, SoTienPhaiTra và tính nhất quán giữa hóa đơn, chi tiết và thanh toán.

## Trang 5 · Khách hàng, điểm thưởng và trả hàng

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| KHACH_HANG | PK  MaKhachHang; HoTen; SoDienThoai  [UNIQUE, NOT NULL]; NgayDangKy; SoDiemHienCo  [DEFAULT 0; không âm] | MaKhachHang | — |
| LICH_SU_DIEM | PK  MaLichSuDiem; FK  MaKhachHang; FK  MaHoaDon  [rà soát bắt buộc]; FK  MaPhieuTra (NULL)  [rà soát theo loại]; LoaiBienDong; SoDiemThayDoi  [số có dấu]; ThoiGianBienDong | MaLichSuDiem | MaKhachHang → KHACH_HANG.MaKhachHang; MaHoaDon → HOA_DON.MaHoaDon; MaPhieuTra → PHIEU_TRA_HANG.MaPhieuTra |
| PHIEU_TRA_HANG | PK  MaPhieuTra; FK  MaHoaDonGoc; MaNhanVienXuLy  [FK dự kiến]; ThoiGianTiepNhan; ThoiGianHoanTat  [NULL khi chưa hoàn tất]; LyDoTraHang; SoTienHoanLai; SoDiemHoanLai; SoDiemThuHoi; TrangThai | MaPhieuTra | MaHoaDonGoc → HOA_DON.MaHoaDon; MaNhanVienXuLy → TAI_KHOAN.MaNhanVien (dự kiến) |
| CHI_TIET_TRA_HANG | PK  MaChiTietTra; FK  MaPhieuTra; FK  MaChiTietHoaDonGoc; SoLuongTra; TinhTrangHangHoa; SoLuongNhapLai | MaChiTietTra | MaPhieuTra → PHIEU_TRA_HANG.MaPhieuTra; MaChiTietHoaDonGoc → CHI_TIET_HOA_DON.MaChiTietHoaDon |
| PHAN_BO_TRA_HANG | PK, FK  MaChiTietTra; PK  MaLanNhanGoc  [FK ghép dự kiến]; MaChiTietHoaDonGoc  [FK ghép dự kiến]; SoLuongTra; SoLuongNhapLai | (MaChiTietTra, MaLanNhanGoc) | MaChiTietTra → CHI_TIET_TRA_HANG.MaChiTietTra; (MaChiTietHoaDonGoc, MaLanNhanGoc) → PHAN_BO_BAN_HANG.(MaChiTietHoaDon, MaLanNhan), dự kiến |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| KHACH_HANG | 1..1 | LICH_SU_DIEM | 0..N | — |
| KHACH_HANG | 0..1 | HOA_DON | 0..N | — |
| HOA_DON | ?..1 | LICH_SU_DIEM | 0..N | ? |
| PHIEU_TRA_HANG | 0..1 | LICH_SU_DIEM | 0..N | ? |
| HOA_DON | 1..1 | PHIEU_TRA_HANG | 0..N | * |
| TAI_KHOAN (dự kiến) | 1..1 | PHIEU_TRA_HANG | ?..N | ? |
| PHIEU_TRA_HANG | 1..1 | CHI_TIET_TRA_HANG | ?..N | ? |
| CHI_TIET_HOA_DON | 1..1 | CHI_TIET_TRA_HANG | ?..N | ? |
| CHI_TIET_TRA_HANG | 1..1 | PHAN_BO_TRA_HANG | ?..N | ? |
| PHAN_BO_BAN_HANG | 1..1 | PHAN_BO_TRA_HANG | ?..N | ? |

Ô tham chiếu liên trang theo sơ đồ gồm HOA_DON ↗ P4; Nhân viên xử lý ↗ P6 (dự kiến); CHI_TIET_HOA_DON ↗ P4; PHAN_BO_BAN_HANG ↗ P4.

### Ghi chú từ sơ đồ

- Số điện thoại duy nhất, điểm dùng chung toàn chuỗi, không hết hạn, mặc định 0 và không âm. Lịch sử dùng số có dấu. Dự kiến: TICH_DIEM, SU_DUNG_DIEM, HOAN_DIEM, THU_HOI_DIEM. Rà soát tham chiếu hóa đơn, phiếu trả theo loại và tính nhất quán của khách hàng.
- Khách vãng lai không tích hoặc dùng điểm. Một điểm quy đổi 100 đồng. Điểm dùng không vượt số dư và tiền giảm không vượt giá trị hóa đơn. Tích phần nguyên của tiền thực trả chia 10.000 bằng Trigger khi đủ điều kiện, thực trả 0 không tích mới. Tránh biến động trùng, đối chiếu lịch sử với số dư.
- Chỉ trả toàn bộ hóa đơn hợp lệ tại chi nhánh đã mua. Hàng còn nguyên vẹn, chưa mở bao bì hoặc có lỗi được xác nhận. Tiếp nhận tối đa 72 giờ từ thanh toán thành công. Với hóa đơn 0 đồng, mốc xác nhận hoàn tất là phương án cần rà soát. Yêu cầu hợp lệ đang chờ đủ điểm có thể hoàn tất sau 72 giờ.
- Tối đa một phiếu trả hoàn tất cho mỗi hóa đơn. Bao phủ mọi dòng bán, tổng trả mỗi dòng bằng lượng bán khi hoàn tất và không vượt lượng đã bán. Phân bổ đúng hàng, lô và phân bổ bán gốc. MaChiTietHoaDonGoc phải khớp giữa chi tiết và phân bổ trả. FK ghép dự kiến (MaChiTietHoaDonGoc, MaLanNhanGoc) trỏ đến PHAN_BO_BAN_HANG trang 4.
- Lượng nhập lại không âm, không vượt lượng trả. Chỉ hàng đủ điều kiện bán mới nhập lại và tạo lần nhận mới tại kho hiện tại (DEC-49, DEC-53). Hoàn đúng tiền thực trả, hoàn điểm đã dùng, thu hồi điểm đã tích. Nếu số dư cộng điểm hoàn không đủ thu hồi, chờ quản lý xử lý.
- Khi hoàn tất, cập nhật nhất quán trong giao dịch CSDL. Không hoàn tiền, hoàn điểm, thu hồi điểm hoặc nhập lại tồn hai lần. Không xóa vật lý giao dịch đã phát sinh. Nếu đã hoàn tiền nhưng giao dịch CSDL bị hoàn tác, giữ bằng chứng đối soát độc lập. Khi CSDL ngừng hoàn toàn, cần bằng chứng bên ngoài. Xác minh lần trước trước khi hoàn tiền lại.
- Đích FK MaNhanVienXuLy, người tiếp nhận và quản lý xử lý ca chờ. Cách bảo đảm chỉ một yêu cầu hoàn tất, số yêu cầu được lưu và cách xử lý yêu cầu thất bại. Tham chiếu chứng từ của LICH_SU_DIEM và BIEN_DONG_KHO. Chốt nguồn mốc 72 giờ cho hóa đơn 0 đồng và cơ chế đối soát hoàn tiền.
- Khóa ghép, phụ thuộc hàm của PHAN_BO_TRA_HANG và liên kết lần nhận mới trong TON_KHO. Rà soát dư thừa số dư với lịch sử điểm và SoLuongNhapLai ở chi tiết với phân bổ. Làm rõ cách ghi nhiều tình trạng hàng trong cùng một dòng trả.

## Trang 6 · Tài khoản, phân quyền và nhật ký

| Thực thể | Thuộc tính theo XML | PK | Đích FK |
| --- | --- | --- | --- |
| TAI_KHOAN | PK  MaNhanVien; HoTen; TenDangNhap  [UNIQUE, NOT NULL]; MatKhauHash  [NOT NULL]; FK  MaVaiTro; FK  MaChiNhanh (NULL); TrangThai | MaNhanVien | MaVaiTro → VAI_TRO.MaVaiTro; MaChiNhanh → CHI_NHANH.MaChiNhanh |
| VAI_TRO | PK  MaVaiTro; TenVaiTro  [UNIQUE, NOT NULL]; MoTa | MaVaiTro | — |
| QUYEN_HAN | PK  MaQuyen; TenQuyen  [UNIQUE, NOT NULL]; MoTa | MaQuyen | — |
| VAI_TRO_QUYEN | PK, FK  MaVaiTro; PK, FK  MaQuyen | (MaVaiTro, MaQuyen) | MaVaiTro → VAI_TRO.MaVaiTro; MaQuyen → QUYEN_HAN.MaQuyen |
| NHAT_KY_HE_THONG | PK  MaNhatKy; MaNhanVien  [FK dự kiến]; ThoiGianThaoTac; LoaiHanhDong; LoaiDoiTuong; MaDoiTuong; DuLieuTruoc; DuLieuSau | MaNhatKy | MaNhanVien → TAI_KHOAN.MaNhanVien (dự kiến) |

| Đầu nguồn | Lực lượng | Đầu đích | Lực lượng | Nhãn |
| --- | --- | --- | --- | --- |
| CHI_NHANH | 0..1 | TAI_KHOAN | 0..N | — |
| VAI_TRO | 1..1 | TAI_KHOAN | 0..N | — |
| VAI_TRO | 1..1 | VAI_TRO_QUYEN | 0..N | — |
| QUYEN_HAN | 1..1 | VAI_TRO_QUYEN | 0..N | — |
| TAI_KHOAN | ?..1 | NHAT_KY_HE_THONG | 0..N | ? |

Ô tham chiếu liên trang theo sơ đồ gồm CHI_NHANH ↗ P1.

### Ghi chú từ sơ đồ

- Mỗi tài khoản có một vai trò chính. Năm vai trò nghiệp vụ: Quản trị viên, Quản lý toàn chuỗi, Quản lý chi nhánh, Nhân viên kho và Nhân viên bán hàng. ACT-03 đến ACT-05 phải thuộc một chi nhánh. Tính bắt buộc của MaChiNhanh theo các vai trò khác còn cần rà soát.
- Tên đăng nhập duy nhất. Từ chối đăng nhập nếu tài khoản khóa hoặc ngừng hoạt động. Băm mật khẩu bằng bcrypt hoặc Argon2. Kiểm tra quyền và phạm vi chi nhánh ở Backend theo PER, không chỉ ẩn nút. PK ghép vai trò–quyền chặn cấp trùng. Không xóa vật lý tài khoản đã có chứng từ hoặc lịch sử cần truy vết.
- Năm vai trò nghiệp vụ được quản lý ở tầng ứng dụng. db_admin, db_app và db_readonly thuộc tầng PostgreSQL. Vai trò nghiệp vụ không tương ứng với từng PostgreSQL login. Ứng dụng dùng quyền tối thiểu và không kết nối bằng tài khoản quản trị.
- Ghi người thực hiện hoặc nguồn thao tác, thời gian, hành động, đối tượng và thay đổi cần thiết. Không ghi mật khẩu gốc, giá trị băm, token hay bí mật vào nhật ký. Người dùng nghiệp vụ không được sửa hoặc xóa nhật ký. JSONB cho dữ liệu trước và sau là lựa chọn vật lý cần rà soát.
- Làm rõ sự kiện tự động, đăng nhập thất bại và thao tác trực tiếp tại CSDL. Xác định cách truyền danh tính vào trigger audit, tham chiếu nhiều loại đối tượng, lọc dữ liệu nhạy cảm và chống sửa trái phép. Đối chiếu lịch sử đổi lô theo DEC-50. Bằng chứng đối soát DEC-52 phải tồn tại độc lập với giao dịch bị hoàn tác.
- Đích tham chiếu đề xuất là TAI_KHOAN.MaNhanVien. Đối chiếu các mã bên trái trước khi cập nhật trang nghiệp vụ. Làm rõ người tiếp nhận và người quản lý xử lý yêu cầu trả hàng đang chờ. Mô hình RBAC và danh sách quyền phải đối chiếu ma trận PER.

## Nhận xét về khóa và quan hệ liên trang

- Cả 32 thực thể có PK thể hiện trong XML. Các tên thực thể thật không trùng. Với LO_HANG, PK ghép (MaHangHoa, MaLo) là phương án dự kiến. HanSuDung có thể NULL đối với hàng không quản lý hạn sử dụng theo ghi chú. VAI_TRO_QUYEN và các thực thể phân bổ là phương án cần rà soát.
- BIEN_DONG_KHO có nhãn FK kho và lô nhưng trang 2 chưa vẽ đường tương ứng. Đích chứng từ và liên kết lần nhận cần thiết kế tiếp.
- Tám thuộc tính nhân viên trên trang 2–5 có cùng đích dự kiến TAI_KHOAN.MaNhanVien ở trang 6. Hai ở trang 2, bốn ở trang 3, một ở trang 4 và một ở trang 5. NHAT_KY_HE_THONG.MaNhanVien là tham chiếu dự kiến riêng trên trang 6 và cần xử lý sự kiện chưa xác định được tác nhân.
- Quan hệ DANH_MUC tự tham chiếu có đầu cha 0..1 và đầu con 0..N. Quy tắc cấm chu trình cần kiểm tra riêng. Quan hệ N:N kho–hàng hóa đi qua lần nhận, lô và hàng hóa. N:N vai trò–quyền đi qua VAI_TRO_QUYEN.
