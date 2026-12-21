# Rà soát phụ thuộc hàm toàn catalog 021

**PARTIAL.** Bảng dùng ràng buộc từ [lược đồ](Luoc-do-quan-he-021.md), [quy tắc](04-functional-dependency-evidence.md) và phân tích tại [chương 3](chapter-03.md). Với mỗi K ghi dưới đây, FD có căn cứ là K → R − K. Chỉ lấy PK hoặc UQ không lọc, bắt buộc và không chứa khóa khác. Đây là các khóa ứng viên có căn cứ SQL, chưa loại trừ khóa nghiệp vụ khác hoặc FD chưa khai báo. Không suy 3NF chỉ từ PK.

| Quan hệ | K cần xét | Kiểm tra 2NF | Rủi ro 1NF, FD và nhất quán cần phản biện |
|---|---|---|---|
|BIEN_DONG_KHO|PK MaBienDong|Khóa đơn, kiểm tra ∅|Bốn UQ lọc chỉ có hiệu lực khi có mã nguồn. Không suy ra một khóa toàn bảng từ mã dòng chuyển. Đối chiếu chiều và dấu.|
|CHENH_LECH_CHUYEN_KHO|PK MaChenhLech · UQ MaChiTietChuyen|Khóa đơn, kiểm tra ∅|Với cùng dòng chuyển, kiểm tra sự khác nhau giữa số đếm và số gửi. Tránh sao chép các thuộc tính phiếu vào dòng xử lý.|
|CHI_NHANH|PK MaChiNhanh|Khóa đơn, kiểm tra ∅|Tên có thể trùng giữa hai mã. Q04 cần nhóm cả mã, không suy ngược mã từ tên.|
|CHI_TIET_CHUYEN_KHO|PK MaChiTietChuyen · UQ MaPhieuChuyen,MaHangHoa|Thử cả hai thành phần và ∅|Thử từng phần của cặp phiếu và hàng. Số gửi, nhận là dữ liệu theo dòng, kiểm tra lệch khi nhận một phần.|
|CHI_TIET_HOA_DON|PK MaChiTietHoaDon · UQ MaHoaDon,MaHangHoa|Thử cả hai thành phần và ∅|Thử từng phần của khóa thay thế nghiệp vụ. Phân biệt đơn giá chốt với giá hiện hành.|
|CHI_TIET_PHIEU_NHAP|PK MaChiTietNhap|Khóa đơn, kiểm tra ∅|Không tự đặt UQ phiếu và hàng. Các dòng cùng hàng có thể có giá vốn khác nhau.|
|CHI_TIET_PHIEU_XUAT|PK MaChiTietXuat · UQ MaPhieuXuat,MaHangHoa|Thử cả hai thành phần và ∅|Kiểm tra số lượng riêng theo phiếu và theo hàng. Không kéo kho của phiếu xuống chi tiết.|
|DANH_MUC|PK MaDanhMuc|Khóa đơn, kiểm tra ∅|FK cha không chứng minh tên duy nhất. Chu trình là lỗi toàn vẹn, không phải bằng chứng FD.|
|HANG_HOA|PK MaHangHoa|Khóa đơn, kiểm tra ∅|Xét tám thuộc tính nghiệp vụ ở một thời điểm. Kiểm tra mã vạch tùy chọn và hằng SysEndTime riêng.|
|HANG_HOA_HISTORY|Chưa đủ căn cứ|Thiếu khóa|Không có PK, UQ. Thời điểm bắt đầu có thể trùng giữa các thay đổi trong một giao dịch. Chưa xác định khóa phiên bản.|
|HOA_DON|PK MaHoaDon|Khóa đơn, kiểm tra ∅|Thử nhân viên chuyển chi nhánh sau bán. Không suy chi nhánh hóa đơn từ tài khoản hiện tại.|
|KHACH_HANG|PK MaKhachHang · UQ SoDienThoai|Khóa đơn, kiểm tra ∅|Điện thoại có UQ. Số dư cần đối soát lịch sử, không tự suy ra FD giữa tên và điện thoại.|
|KHO_HANG|PK MaKho · UQ MaChiNhanh|Khóa đơn, kiểm tra ∅|Phân biệt hai định danh thật với tên kho. Không nhân bản địa chỉ chi nhánh.|
|LICH_SU_DIEM|PK MaLichSuDiem · UQ MaHoaDon|Khóa đơn, kiểm tra ∅|021 bỏ LoaiBienDong hằng. Kiểm tra nhất quán giữa khách trên hóa đơn và dòng tích điểm. UQ hóa đơn giới hạn một dòng.|
|NHAT_KY_HE_THONG|PK MaNhatKy|Khóa đơn, kiểm tra ∅|Kiểm tra 1NF của ảnh trước, sau theo miền tài liệu hay tập giá trị phải truy vấn riêng. Mã đối tượng có thể lặp.|
|NHA_CUNG_CAP|PK MaNhaCungCap|Khóa đơn, kiểm tra ∅|Tên, địa chỉ và điện thoại không được mặc định là định danh chỉ vì mẫu hiện tại khác nhau.|
|PHIEU_CHUYEN_KHO|PK MaPhieuChuyen|Khóa đơn, kiểm tra ∅|Kho gửi, đích là hai vai trò. Người lập không xác định phiếu. Phân biệt trạng thái hiện thời và các mốc nghiệp vụ.|
|PHIEU_NHAP|PK MaPhieuNhap|Khóa đơn, kiểm tra ∅|Không suy kho hoặc nhà cung cấp từ người lập. Thử hai phiếu của cùng nhân viên.|
|PHIEU_XUAT|PK MaPhieuXuat|Khóa đơn, kiểm tra ∅|Kiểm tra kho và người lập theo thời điểm. Tránh lặp lý do xuất trên từng dòng.|
|TAI_KHOAN|PK MaNhanVien · UQ TenDangNhap|Khóa đơn, kiểm tra ∅|Vai trò không xác định chi nhánh. Không lưu tên vai trò lặp ở tài khoản.|
|THANH_TOAN|PK MaThanhToan · UQ MaHoaDon|Khóa đơn, kiểm tra ∅|UQ hóa đơn áp dụng mô hình một thanh toán. Không áp dụng cho đề xuất tách thanh toán.|
|TON_KHO|PK MaKho,MaHangHoa|Thử cả hai thành phần và ∅|Thử mọi tập con thực sự của cặp kho và hàng. Đối chiếu số dư với sổ có dấu theo cùng kỳ.|
|VAI_TRO|PK MaVaiTro · UQ TenVaiTro|Khóa đơn, kiểm tra ∅|Tên có UQ. Phân biệt khóa thay thế với phụ thuộc bắc cầu qua thuộc tính không khóa.|
|WebComposeMigration|PK Name|Khóa đơn, kiểm tra ∅|Tên script định danh bản ghi triển khai. Không suy tên từ thời điểm, nhiều script có thể chạy gần nhau.|

1. Kiểm tra giá trị đơn theo miền, nhóm lặp và NULL. Xét riêng nhật ký, kiểu văn bản có cấu trúc và lịch sử.
2. Bốn bảng có khóa ứng viên ghép cần xét cả khi đã có PK đơn. Hằng có thể tạo FD với vế trái rỗng. Phân biệt phép chiếu nghiệp vụ với cột PERIOD do hệ thống duy trì.
3. Với mỗi X → A không tầm thường, kiểm tra X⁺ có phủ R hoặc A có thuộc một khóa ứng viên. Nếu chưa đủ BR thì giữ mở. Tổng tiền, tồn và điểm có thể lệch giữa các bảng mà không chứng minh được vi phạm 3NF trong một bảng.
4. Đối chiếu FD liên bảng với giao dịch, snapshot và thay đổi theo thời gian trước khi đề nghị tách bảng. Không đề xuất sửa schema chỉ dựa trên vài dòng ví dụ.
