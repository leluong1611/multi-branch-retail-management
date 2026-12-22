# Chương 03

## 3.1. ERD và lực lượng quan hệ theo schema 021

<img src="ERD-021.webp"><p>Bản kỹ thuật 021 dựng từ metadata [3]. Đối chiếu 144 cột và 39 FK trong ERD-021.md. Bảng lịch sử tách khỏi hàng hiện hành. Bảng kỹ thuật WebComposeMigration được kiểm kê riêng.</p>

**PARTIAL** — Chưa xác nhận tệp ERD gốc do sinh viên tự thiết kế. Phần dưới đối chiếu ảnh với [catalog 021](ERD-021.md) theo yêu cầu K75 trang 10.

<p>Catalog dbo gồm 21 bảng nghiệp vụ, 2 bảng kỹ thuật và 1 bảng lịch sử. Trong 24 bảng có 146 cột, 23 PK, 39 FK, 10 UNIQUE và 4 chỉ mục duy nhất có điều kiện. Bỏ WebComposeMigration còn 23 bảng và 22 PK. HANG_HOA_HISTORY lưu nhiều phiên bản nên không dùng PK của bảng hiện hành [4].</p>
### 3.1.1. CHI_NHANH – KHO_HANG (1–0..1)

PK của `CHI_NHANH` là `MaChiNhanh`, PK của `KHO_HANG` là `MaKho`. FK `KHO_HANG.MaChiNhanh` tham chiếu `CHI_NHANH.MaChiNhanh` và có `NOT NULL`, nên mỗi kho bắt buộc thuộc đúng một chi nhánh. `UNIQUE (MaChiNhanh)` trên bảng kho giới hạn mỗi chi nhánh có tối đa một kho. Chi nhánh có thể chưa có kho (0..1). Muốn bảo đảm mỗi chi nhánh luôn có kho theo đề xuất CBR-02, cần kiểm soát cả quy trình tạo chi nhánh.

### 3.1.2. HOA_DON – CHI_TIET_HOA_DON (1–n)

PK hai bảng lần lượt là `MaHoaDon` và `MaChiTietHoaDon`. FK `CHI_TIET_HOA_DON.MaHoaDon` bắt buộc tham chiếu đúng một hóa đơn. FK `MaHangHoa` bắt buộc tham chiếu `HANG_HOA.MaHangHoa`. Ràng buộc `UNIQUE (MaHoaDon, MaHangHoa)` cho phép nhiều mặt hàng trên một hóa đơn nhưng mỗi mặt hàng chỉ xuất hiện một dòng.

Ở mức FK, một hóa đơn có 0..n dòng, kể cả nháp trống. Khi thanh toán qua `sp_ThanhToanHoaDon`, hóa đơn cần 1..n dòng. Thủ tục từ chối hóa đơn trống với lỗi 51204.

### 3.1.3. KHO_HANG – TON_KHO – HANG_HOA (n–n)

`TON_KHO` có PK ghép **(MaKho, MaHangHoa)**. Hai thành phần đồng thời là FK bắt buộc đến PK `KHO_HANG.MaKho` và `HANG_HOA.MaHangHoa`. Mỗi dòng tồn thuộc đúng một kho và một mặt hàng. Mỗi kho và mỗi mặt hàng có thể tham gia 0..n dòng tồn. Hai quan hệ 1–n này biểu diễn quan hệ n–n giữa kho và hàng.

PK ghép bảo đảm duy nhất từng cặp. Từng mã riêng lẻ được lặp. Một dòng có `SoLuongTon = 0` vẫn biểu diễn một cặp kho và hàng đã được ghi nhận.

### 3.1.4. DANH_MUC tự tham chiếu (1–n)

PK là `MaDanhMuc`. FK `MaDanhMucCha` tham chiếu lại `DANH_MUC.MaDanhMuc` và cho phép NULL. Một danh mục có 0..1 cha, với NULL biểu thị gốc. Cột cha không có UNIQUE nên một danh mục có thể có 0..n con. `CK_DANHMUC_CHA` cấm một danh mục làm cha trực tiếp của chính nó. Để bảo đảm CBR-23 cần kiểm tra thêm chu trình nhiều cấp, chẳng hạn A → B → A.

Đối chiếu [DDL 001](../../../database/sqlserver/migrations/001_foundation.sql), [thủ tục bán hàng 006](../../../database/sqlserver/migrations/006_sales.sql) và [từ điển dữ liệu](04-data-dictionary.csv).

<p>Hành động FK trong catalog là NO ACTION khi xóa hoặc cập nhật khóa đang được tham chiếu. SQL Server từ chối thao tác làm mất tham chiếu. Tên và cột đích chi tiết có trong hồ sơ 02 [4].</p>

## 3.2. Đối chiếu lược đồ quan hệ với schema 021

[Phiếu kiểm tra từng bảng](Luoc-do-quan-he-021.md) liệt kê đầy đủ thuộc tính, kiểu, NULL, PK, FK, UNIQUE và các chỉ mục duy nhất có điều kiện. Đây là căn cứ vật lý để sinh viên đối chiếu lược đồ tự xây dựng. ERD gốc vẫn **PARTIAL**.

### 3.2.1. Phạm vi đối chiếu

| Phạm vi | Bảng | Cột | PK | FK | UNIQUE | Index duy nhất có lọc |
|---|---:|---:|---:|---:|---:|---:|
| Nghiệp vụ | 21 | 125 | 21 | 38 | 10 | 4 |
| Kỹ thuật kiểm toán trong ERD | 1 | 9 | 1 | 1 | 0 | 0 |
| Lịch sử Temporal trong ERD | 1 | 10 | 0 | 0 | 0 | 0 |
| Tổng ERD | 23 | 144 | 22 | 39 | 10 | 4 |
| Kỹ thuật triển khai ngoài ERD | 1 | 2 | 1 | 0 | 0 | 0 |
| Tổng catalog dbo | 24 | 146 | 23 | 39 | 10 | 4 |

ERD gồm 21 bảng nghiệp vụ, bảng kiểm toán NHAT_KY_HE_THONG và bảng lịch sử HANG_HOA_HISTORY. Bảng lịch sử không có PK. SQL Server quản lý liên kết lịch sử với HANG_HOA bằng Temporal. Catalog Compose bổ sung WebComposeMigration(Name, AppliedAt), với Name là PK và không có FK. Vì vậy catalog tăng một bảng, hai cột và một PK, giữ nguyên 39 FK.

### 3.2.2. Quy tắc chuyển quan hệ

1. **1–1 có phía tùy chọn.** Đặt FK ở phía bắt buộc và thêm UNIQUE để một bản ghi cha có tối đa một bản ghi con. KHO_HANG.MaChiNhanh bắt buộc và duy nhất. Muốn chi nhánh luôn có kho cần kiểm soát cả quy trình tạo chi nhánh.
2. **1–n.** Đặt FK ở phía nhiều. CHI_TIET_HOA_DON.MaHoaDon bắt buộc và được lặp. UNIQUE (MaHoaDon, MaHangHoa) chỉ ngăn lặp cùng mặt hàng trong một hóa đơn. FK không đặt số dòng tối thiểu cho hóa đơn.
3. **n–n.** Tạo bảng liên kết với hai FK. Trong TON_KHO, PK (MaKho, MaHangHoa) bảo đảm duy nhất từng cặp. SoLuongTon mô tả đúng cặp đó. Khi BIEN_DONG_KHO tham chiếu cặp này, hai cột tạo thành một FK ghép, được tính một lần trong 39 FK.
4. **Phân cấp.** Đặt FK trỏ về PK cùng bảng. DANH_MUC.MaDanhMucCha cho phép NULL ở gốc và được lặp giữa các danh mục con. CHECK ngăn tự trỏ trực tiếp. Chu trình nhiều cấp cần được kiểm tra riêng.

## 3.3. Rà soát phụ thuộc hàm và chuẩn hóa

**PARTIAL.** Mục này đối chiếu căn cứ kỹ thuật theo K75 trang 10 và 20. Sinh viên tự lập tập phụ thuộc hàm (FD), chứng minh ít nhất ba bảng và xác nhận phần còn lại. Xem [lược đồ](Luoc-do-quan-he-021.md), [căn cứ BR](04-functional-dependency-evidence.md) và [phiếu tự làm](Tu-chung-minh-3NF.md).

### 3.3.1. Cách đọc kết quả

- **1NF.** Các cột trong 24 bảng có kiểu SQL vô hướng. Dòng hàng, biến động và điểm được tách thành bản ghi. Vẫn cần xác nhận ý nghĩa nguyên tử của các ô văn bản, nhất là dữ liệu audit và liên hệ. Không suy ra 1NF chỉ từ kiểu SQL.
- **Khóa và FD.** Với mỗi bộ K là PK hoặc UNIQUE toàn bảng có các cột NOT NULL, ràng buộc bảo đảm K → mọi cột còn lại trong cùng bảng. Đây là bằng chứng siêu khóa. Muốn xác nhận khóa ứng viên phải chứng minh tối thiểu theo tất cả FD hợp lệ. FK chỉ bảo đảm tham chiếu. Khóa có điều kiện chỉ áp dụng trong tập con thỏa bộ lọc.
- **2NF.** Từ các khóa khai báo, 19 bảng chỉ có định danh đơn và không có thành phần ghép cần tách xét. Bốn bảng có bộ ghép phải xét mọi tập con thực sự với từng thuộc tính không khóa, kể cả khi PK là mã dòng đơn. Bảng lịch sử chưa có khóa khai báo. Cần kiểm tra thêm khóa theo nghiệp vụ và trường hợp thuộc tính hằng.
- **3NF.** Với mỗi FD không tầm thường X → A, kiểm tra X có là siêu khóa hoặc A có thuộc ít nhất một khóa ứng viên. Phải xét cả FD không bắt nguồn từ PK. Quan sát dữ liệu có thể bác bỏ giả thuyết nhưng không đủ xác nhận FD cho mọi trạng thái.

### 3.3.2. Ma trận rà soát 24 bảng

Cột khóa ghi PK trước, UQ toàn bảng sau dấu chấm phẩy. Dấu ngoặc nhóm các thành phần cùng một khóa. Cột cuối ghi điểm cần kiểm tra, không phải kết luận đạt chuẩn.

#### Nghiệp vụ và sổ giao dịch

| Bảng | PK và UQ đủ điều kiện | Điểm cần kiểm tra về FD và bất thường |
|---|---|---|
| BIEN_DONG_KHO | PK (MaBienDong) | Bốn chỉ mục lọc chỉ duy nhất theo nguồn khi mã tương ứng khác NULL. Không nâng thành khóa toàn bảng. Kiểm tra một dòng chuyển có hai chiều và nguy cơ ghi lặp cùng chiều. |
| CHENH_LECH_CHUYEN_KHO | PK (MaChenhLech); UQ (MaChiTietChuyen) | Không suy số thất thoát từ riêng số kiểm đếm. Cần lượng đã gửi ở bảng khác. Kiểm tra việc sửa chứng từ sau đối chiếu. |
| CHI_NHANH | PK (MaChiNhanh) | Tên không duy nhất. Nhóm theo tên đã từng gộp hai chi nhánh ở Q04. Địa chỉ không xác định điện thoại theo BR hiện có. |
| CHI_TIET_CHUYEN_KHO | PK (MaChiTietChuyen); UQ (MaPhieuChuyen, MaHangHoa) | Xét từng mã phiếu và mã hàng riêng với cả ba số lượng yêu cầu, gửi, nhận. Không giả định lượng gửi luôn quyết định lượng nhận. |
| CHI_TIET_HOA_DON | PK (MaChiTietHoaDon); UQ (MaHoaDon, MaHangHoa) | Thử từng thành phần của cặp UQ với số lượng và đơn giá. CBR-17 giữ giá theo lần bán. Kiểm tra trường hợp cùng hàng khác giá qua thời gian. |
| CHI_TIET_PHIEU_NHAP | PK (MaChiTietNhap) | Không có UQ cho cặp phiếu và hàng. Đừng giả định cặp này xác định giá nhập. Gộp các dòng khác giá sẽ làm mất thông tin. |
| CHI_TIET_PHIEU_XUAT | PK (MaChiTietXuat); UQ (MaPhieuXuat, MaHangHoa) | Xét số lượng xuất khi giữ một mã và thay mã còn lại. Không gán lý do của cả phiếu cho từng dòng. |
| DANH_MUC | PK (MaDanhMuc) | Không có UQ trên tên. Mã cha có thể lặp. Chu trình là vấn đề toàn vẹn phân cấp, không tự chứng minh phụ thuộc bắc cầu giữa các cột. |
| HANG_HOA | PK (MaHangHoa) | BR-03 và CBR-03 nói về mã hàng. MaVach có thể NULL, không có UQ. Kiểm tra giả thuyết danh mục quyết định đơn vị tính và tách cột thời gian hệ thống. |
| HOA_DON | PK (MaHoaDon) | Kiểm tra giả thuyết MaNhanVien → MaChiNhanh qua nhiều thời điểm. Nếu đúng cho mọi hóa đơn, xét chuỗi từ MaHoaDon qua nhân viên. Điều chuyển có thể bác bỏ giả thuyết. |
| KHACH_HANG | PK (MaKhachHang); UQ (SoDienThoai) | CBR-20 yêu cầu điện thoại duy nhất. Cần phân biệt thay số liên hệ với thay danh tính. Số dư phải khớp sổ điểm. |
| KHO_HANG | PK (MaKho); UQ (MaChiNhanh) | MaChiNhanh có UQ bắt buộc. Khi xét MaKho → MaChiNhanh → TenKho phải xét cả khóa thay thế. Không mặc định chuỗi này vi phạm 3NF. |
| LICH_SU_DIEM | PK (MaLichSuDiem); UQ (MaHoaDon) | MaHoaDon duy nhất trong sổ. Đối chiếu khách với hóa đơn. Loại điểm cố định đã được bỏ ở 021. |
| NHA_CUNG_CAP | PK (MaNhaCungCap) | Không có căn cứ để coi điện thoại hay người liên hệ là duy nhất. Xác nhận mỗi ô chỉ giữ một liên hệ theo cách sử dụng. |
| PHIEU_CHUYEN_KHO | PK (MaPhieuChuyen) | Vai trò lập, xuất và nhận có mốc thời gian khác nhau. Chưa có quy tắc toàn kỳ cho phép suy kho từ mã nhân viên. |
| PHIEU_NHAP | PK (MaPhieuNhap) | Kiểm tra giả thuyết nhân viên quyết định kho qua thời gian. Không suy nhà cung cấp từ mã kho. |
| PHIEU_XUAT | PK (MaPhieuXuat) | Không suy kho từ nhân viên chỉ vì cùng chi nhánh lúc kiểm quyền. Kiểm tra lý do xuất có được lưu như một giá trị văn bản hay danh sách. |
| TAI_KHOAN | PK (MaNhanVien); UQ (TenDangNhap) | Tên đăng nhập duy nhất. Một vai trò có thể áp dụng ở nhiều chi nhánh. Không suy MaVaiTro → MaChiNhanh từ một mẫu phân quyền. |
| THANH_TOAN | PK (MaThanhToan); UQ (MaHoaDon) | MaHoaDon là khóa thay thế khi chỉ có một thanh toán mỗi hóa đơn. Phương thức không quyết định số tiền. Nếu tách thanh toán cần xét lại UQ. |
| TON_KHO | PK (MaKho, MaHangHoa) | Xét cả MaKho và MaHangHoa riêng với SoLuongTon. Đối soát theo cặp, không bù trừ sai lệch giữa kho. |
| VAI_TRO | PK (MaVaiTro); UQ (TenVaiTro) | Tên vai trò có UQ. Xét cả hai định danh trước khi nhận xét phụ thuộc qua tên đến mô tả. |

#### Lịch sử Temporal

| Bảng | PK và UQ đủ điều kiện | Điểm cần kiểm tra về FD và bất thường |
|---|---|---|
| HANG_HOA_HISTORY | Chưa có | Không có khóa khai báo. Không tự gán khóa (MaHangHoa, SysStartTime). Kiểm tra định danh phiên bản, kể cả nhiều lần cập nhật trong cùng giao dịch. |

#### Kỹ thuật

| Bảng | PK và UQ đủ điều kiện | Điểm cần kiểm tra về FD và bất thường |
|---|---|---|
| NHAT_KY_HE_THONG | PK (MaNhatKy) | Xác định DuLieuTruoc và DuLieuSau là tài liệu nguyên khối hay nhóm thuộc tính cần truy vấn độc lập. Không suy một đối tượng chỉ có một lần sửa. |
| WebComposeMigration | PK (Name) | Name nhận diện script. Không giả định thời điểm chạy duy nhất. Hai script có thể dùng cùng mốc ghi nhận. |

### 3.3.3. Năm vấn đề cần phân biệt khi xét FD

Căn cứ gồm [BR nguồn](../../requirements/10-business-rules.md), [CBR dự thảo](../../requirements/17-core-business-rules-proposal.md), [DDL 001](../../../database/sqlserver/migrations/001_foundation.sql) và [từ điển 021](04-data-dictionary.csv). Các tình huống dưới đây là phản ví dụ giả định để xem điều gì có thể xảy ra theo ràng buộc. Không coi chúng là dữ liệu đã quan sát hay kết quả chạy thử. Mọi phương án thay đổi đều là đề xuất.

#### 1. LICH_SU_DIEM và thuộc tính hằng

- **Căn cứ 020.** CK_LSD_LOAI và NOT NULL giới hạn LoaiBienDong ở TICH_DIEM theo phép so sánh SQL. DEFAULT cấp giá trị khi bỏ qua cột. BR-30/31/35 quy định tích điểm. Đổi điểm ngoài Core.
- **FD.** Hai hóa đơn có thể cùng loại điểm nên ∅ không là siêu khóa. Với miền nghiệp vụ chỉ có một nhãn, ∅ → LoaiBienDong và nhãn này không thuộc khóa tối thiểu. Đây là vi phạm 3NF khi xét FD vế trái rỗng. Collation không phân biệt hoa thường có thể cho phép các cách ghi khác nhau.
- **Quyết định 021.** [Migration](../../../src/Retail.Web/Data/Sql/021_loyalty_normalization.sql) kiểm tra từng giá trị theo byte trước khi bỏ DEFAULT, CHECK và cột. Nếu gặp giá trị khác, dừng với 53122. Không thay số tiền, số điểm, khách, hóa đơn hay thời điểm. Cột loại ở BIEN_DONG_KHO vẫn cần thiết.
- **Ảnh hưởng.** Trigger 007 đã ghi theo danh sách cột tường minh. EF bỏ ánh xạ cũ. API, Q19 và báo cáo dùng số điểm. Truy vấn ngoài dự án gọi tên cột cũ phải chuyển sang danh sách cột mới. Nếu cần hiển thị, có thể chiếu nhãn cố định ở tầng đọc. FD hằng này không còn trong bảng 021. Sinh viên vẫn tự xét các FD khác.

#### 2. HANG_HOA ở một thời điểm

**Giữ Temporal cho DT02.** Đánh giá 3NF nghiệp vụ trên tám thuộc tính tại cùng thời điểm. PERIOD thuộc cơ chế hệ thống, trình bày riêng khi đánh giá bảng vật lý. Không tự miễn tiêu chí cho cột kỹ thuật.

- **Căn cứ.** BR-03/04, BR-25 và DDL 001 dòng 66–71. Tách phép chiếu nghiệp vụ gồm MaHangHoa, TenHangHoa, MaDanhMuc, DonViTinh, GiaBan, LoaiQuanLyHSD, TrangThai, MaVach khỏi SysStartTime và SysEndTime do SQL Server sinh. Ở một thời điểm cố định, PK bảo đảm một dòng hiện hành cho mỗi mã tồn tại.
- **FD và phản ví dụ.** Giả thuyết MaDanhMuc → GiaBan bị bác bỏ bởi hai hàng cùng danh mục giá 10.000 và 15.000 đồng. BR-04 yêu cầu cùng giá giữa chi nhánh cho một mặt hàng. Hai hàng có thể cùng thiếu mã vạch. Cùng mã đổi giá giữa hai thời điểm không bác bỏ FD tại một thời điểm cố định.
- **Kết luận kỹ thuật.** Chưa thấy BR buộc một thuộc tính ngoài khóa quyết định thuộc tính ngoài khóa khác trong phần nghiệp vụ. Vẫn cần sinh viên xét đầy đủ FD. Trong tập chỉ gồm bản hiện hành khi SYSTEM_VERSIONING bật, SysEndTime là mốc mở cố định, nên ∅ → SysEndTime có cùng cảnh báo như mục 1 nếu xét toàn bộ cột vật lý. Bản dựng AS OF quá khứ có thể có thời điểm kết thúc hữu hạn.
- **Đề xuất và ảnh hưởng.** Trình bày cả hai phạm vi và giữ PERIOD. Có thể dùng phép chiếu khi đọc nghiệp vụ. Bỏ cột thời gian sẽ đòi hỏi xử lý versioning, bảng lịch sử, truy vấn AS OF và EF. Không đề xuất làm mất khả năng tra giá DT02.

#### 3. HANG_HOA_HISTORY và định danh phiên bản

- **Căn cứ.** DDL 001 gắn HISTORY_TABLE với HANG_HOA. [Kiểm kê 021](01-current-schema.md) không ghi PK hoặc UQ cho bảng lịch sử. BR-03 xác định mã hàng nghiệp vụ. BR-25 yêu cầu bảo toàn giá trên hóa đơn.
- **FD và phản ví dụ.** Cùng mã có thể có nhiều giá qua các kỳ. Nếu một giao dịch cập nhật cùng hàng nhiều lần, mốc hệ thống dựa trên giờ bắt đầu giao dịch. Có thể phát sinh nhiều phiên bản trung gian độ dài 0 trùng mã và mốc bắt đầu, thậm chí trùng cả hai mốc nhưng khác giá. Vì thế không được mặc định (MaHangHoa, SysStartTime) hoặc bộ thêm SysEndTime xác định duy nhất phiên bản. AS OF không cho thấy các khoảng rỗng này.
- **Kết luận kỹ thuật.** Chưa đủ căn cứ xác lập khóa ứng viên cho từng dòng lịch sử. Thiếu PK khai báo không tự chứng minh vi phạm 3NF. Không áp khóa bảng hiện hành sang lịch sử hoặc suy UNIQUE từ dữ liệu mẫu.
- **Đề xuất và ảnh hưởng.** Giữ bảng lịch sử do hệ thống quản lý. Nếu cần phân biệt mọi lần chỉnh sửa, rà khả năng truy vết bằng MaNhatKy trước khi đề xuất nhật ký sự kiện riêng. Không áp PK trực tiếp cho history table của Temporal. Thay đổi cấu trúc có thể ảnh hưởng tương thích phiên bản, lưu trữ và truy vấn thời gian.

#### 4. HOA_DON và điều chuyển nhân viên

- **Căn cứ.** CBR-24 về phạm vi truy cập. [SQL 006](../../../database/sqlserver/migrations/006_sales.sql) dòng 9–11 lấy chi nhánh lúc lập, dòng 20 và 34 kiểm tra lại khi thêm dòng hoặc thanh toán. [SQL 015](../../../src/Retail.Web/Data/Sql/015_web_master_data.sql) dòng 82 cho phép thay đổi chi nhánh tài khoản và ghi audit.
- **FD và phản ví dụ.** Xét MaHoaDon → MaNhanVien → MaChiNhanh. Nhân viên E lập H1 ở A, chuyển sang B rồi lập H2 ở B. H1 và H2 cùng nhân viên nhưng khác chi nhánh. Trong TAI_KHOAN hiện hành, mã nhân viên vẫn xác định phân công hiện tại. Ghép thêm ThoiGianLap không tự tạo bằng chứng về lịch phân công khi chưa có ràng buộc hiệu lực theo thời gian.
- **Kết luận kỹ thuật.** SQL hiện có không bảo đảm MaNhanVien → MaChiNhanh trên toàn bộ HOA_DON. Không đủ căn cứ kết luận có phụ thuộc bắc cầu theo chuỗi này. Nếu quy định cấm điều chuyển suốt đời được xác nhận thì cần xét lại. Hóa đơn nháp ở A có nguy cơ bị từ chối khi E đã chuyển sang B.
- **Đề xuất và ảnh hưởng.** Giữ chi nhánh trên chứng từ. Đề nghị quy định cách xử lý nháp trước khi điều chuyển. Bỏ cột và nối sang tài khoản hiện tại có thể gán sai doanh thu Q04, sai kho và phạm vi đọc. Nếu cần lịch phân công chính thức, phải thiết kế quy tắc khoảng hiệu lực và chuyển đổi dữ liệu sau phê duyệt.

#### 5. Phụ thuộc bộ phận trên các bộ khóa ghép

DDL 001 có một PK ghép và ba UQ ghép toàn bảng, các cột thành phần đều bắt buộc. Với mỗi cặp (P, H), H là MaHangHoa, xét P → A, H → A và trường hợp ∅ → A nếu A là hằng. Mỗi ví dụ gồm hai phép thử độc lập. Giữ P đổi H, rồi giữ H đổi P. Các số là tình huống giả định ở những chứng từ hợp lệ có đủ tồn.

| Bảng, căn cứ và P | A cần xét riêng | Phản ví dụ cho từng phía | Nhận định và ảnh hưởng nếu tách sai |
|---|---|---|---|
| TON_KHO, PK_TONKHO, BR-06 và CBR-07. P = MaKho | SoLuongTon | K1 có H1, H2 lần lượt 2 và 5. H1 ở K1, K2 lần lượt 2 và 8. | Chưa thấy FD buộc số dư theo một mã. Lưu riêng theo kho hoặc hàng làm mất chiều còn lại, ảnh hưởng Q18 và cập nhật tồn. |
| CHI_TIET_HOA_DON, UQ_CTHD_HANGHOA, BR-24/25. P = MaHoaDon | SoLuongBan, DonGiaBan | Một hóa đơn có hai hàng với (1, 10.000) và (2, 15.000). Cùng H1 ở hai lần bán trước và sau đổi giá có (1, 10.000) và (3, 12.000). | Không suy giá chứng từ từ mã hàng hiện tại. Chuyển giá sang danh mục sẽ làm sai hóa đơn cũ. |
| CHI_TIET_PHIEU_XUAT, UQ_CTPX_HANGHOA, BR-13/15. P = MaPhieuXuat | SoLuongXuat | Một phiếu xuất H1 và H2 số lượng 1 và 4. Hai phiếu khác nhau xuất H1 số lượng 1 và 3. | Chưa có quy tắc cố định số lượng theo phiếu hoặc hàng. Đưa lượng lên đầu phiếu làm mất căn cứ trừ tồn theo hàng. |
| CHI_TIET_CHUYEN_KHO, UQ_CTCK_HANGHOA, BR-19–21. P = MaPhieuChuyen | SoLuongYeuCau, SoLuongThucGui, SoLuongThucNhan | Một phiếu có hai hàng với bộ (2,2,2) và (5,5,5). Cùng H1 ở hai phiếu có (2,2,2) và (7,7,7). | Không suy riêng từng lượng từ một mã. Gộp ba lượng hoặc đưa lên đầu phiếu làm mất đối chiếu theo hàng và theo giai đoạn. |

**Giới hạn và đề xuất.** Các ví dụ cho thấy từng mã riêng có thể lặp với giá trị khác nhau. Chúng không thay thế việc lập F, xét khóa khác theo BR và chứng minh 2NF. Giữ cấu trúc hiện tại khi chưa có FD bổ sung. Không bỏ UQ chỉ vì đã có PK mã dòng. UX_BDK_CHUYEN trên (MaChiTietChuyen, LoaiBienDong) chỉ áp dụng khi MaChiTietChuyen khác NULL. Phạm vi lọc này không tạo khóa ghép cho toàn bộ BIEN_DONG_KHO. Cặp phiếu nhập và hàng cũng chưa có UQ. Nếu phát hiện khóa ghép nghiệp vụ khác, cần bổ sung phép xét từng tập con.

## 3.4. Dữ liệu lưu sẵn và cơ chế nhất quán

### 3.4.1. Số dư và chứng từ

| Dữ liệu | Lý do và cách duy trì | Bất thường cần phát hiện |
|---|---|---|
| TON_KHO.SoLuongTon | Tránh cộng toàn bộ sổ mỗi lần bán. Các luồng nhập, xuất, chuyển và bán trong 003–006 cập nhật số dư cùng biến động trong giao dịch. Khi xuất, điều kiện đủ tồn và kiểm tra số dòng ngăn ghi thiếu một phần. | Ghi trực tiếp số dư, ghi trùng nguồn hoặc thiếu biến động làm lệch sổ. Q18 đối chiếu từng cặp kho, hàng với tổng biến động có dấu. |
| KHACH_HANG.SoDiemHienCo | Theo dự thảo CBR-21/22, trigger trg_HoaDon_TichDiem ghi sổ và cộng điểm khi hóa đơn thành viên đủ điều kiện hoàn tất. UQ trên LICH_SU_DIEM.MaHoaDon giới hạn một dòng điểm mỗi hóa đơn. | UQ không bảo đảm đúng khách hoặc đủ điểm. Q19 so số dư với tổng thay đổi. Kiểm tra thêm khách trên hóa đơn và sổ, kể cả khi tổng khớp. |
| HANG_HOA.GiaBan và HANG_HOA_HISTORY | SQL Server lưu phiên bản theo thời gian hệ thống. FOR SYSTEM_TIME AS OF dùng UTC. Trigger audit ghi dấu thay đổi phục vụ truy vết. | Dùng giờ địa phương như UTC có thể đọc sai phiên bản. Không lấy mã hàng làm định danh duy nhất cho các phiên bản. |
| CHI_TIET_HOA_DON.DonGiaBan | Thủ tục thêm dòng trong 006 sao chép giá lúc thêm hàng. Tổng hóa đơn tính từ tổng SoLuongBan × DonGiaBan. THANH_TOAN lưu số tiền giao dịch và thủ tục đối chiếu khi chốt. | Tính lại bằng giá danh mục hôm nay sẽ làm sai chứng từ. Cần xác nhận chính sách nếu đổi giá giữa lúc thêm dòng và thanh toán. |

### 3.4.2. Đánh đổi và giới hạn

Tính lại tồn và điểm từ sổ mỗi lần đọc giảm số bản lưu nhưng tăng công tổng hợp. Giữ số dư làm tăng trách nhiệm đồng bộ khi ghi. Đơn giá trên chứng từ là sự kiện quá khứ, không phải bản sao cần đồng bộ với giá hiện hành. Chênh lệch giữa hai bảng là vấn đề nhất quán liên bảng. Muốn kết luận vi phạm dạng chuẩn phải chỉ ra FD trong một quan hệ.

Minh chứng đã lưu gồm [xuất kho đồng thời](outbound.txt), [hoàn tác](evidence/rollback.txt) và [hai mốc giá](evidence/price.txt). Giá danh mục từ 4.500 lên 5.500 đồng trong khi dòng bán giữ 4.500 đồng. Q18 và Q19 trong [bộ truy vấn](../../../database/sqlserver/migrations/008_business_queries.sql) so khớp tổng, không chứng minh từng sự kiện đều hợp lệ. Nếu phát hiện lệch, truy nguyên chứng từ trước khi đề xuất điều chỉnh.

### 3.4.3. Đối chiếu chương 3 với K75

Căn cứ trang in 10, 13, 17 và 20 của hướng dẫn K75. Các trạng thái dưới đây dùng để theo dõi hồ sơ, chưa quy đổi thành điểm.

| Tiêu chí | Minh chứng và giới hạn | Trạng thái |
|---|---|---|
| ERD ≥ 10 thực thể, quan hệ 1–1, 1–n, n–n, phân cấp | 3.1, [ERD](ERD-021.md). Có 23 bảng hiển thị, phía chi nhánh cho phép 0..1 kho. Chưa xác nhận ERD khái niệm gốc do sinh viên tự làm. | PARTIAL |
| Chuyển quan hệ và lược đồ vật lý ≥ 12 bảng | 3.2, [phiếu cấu trúc](Luoc-do-quan-he-021.md), [DDL](../../../database/sqlserver/migrations/001_foundation.sql). Catalog 24 bảng, PK, FK NO ACTION khi DELETE và UPDATE, UNIQUE, CHECK, NOT NULL, DEFAULT. [Nhật ký thử](outbound.txt) ghi chuỗi script đến 021. | PASS kiểm kê vật lý |
| Mọi bảng ≥ 3NF và chứng minh FD ít nhất ba bảng | 3.3, [phiếu tự làm](Tu-chung-minh-3NF.md). Đã bỏ cột hằng của sổ điểm. Cần chốt phạm vi Temporal và nộp lập luận cá nhân. | PARTIAL |
| Dữ liệu lưu sẵn, lý do và cơ chế nhất quán | 3.4.1–2, Q18–19, trigger, giao dịch và giá chứng từ. Có mô tả đánh đổi, không dùng để miễn chứng minh FD. | PASS tài liệu |
| Từ điển mọi cột | [CSV](04-data-dictionary.csv) và [catalog](01-current-schema.md). 146 cột, kiểu, ràng buộc, ý nghĩa, ví dụ. | PASS kiểm kê |
| Phương án đã loại và yêu cầu DT02 | 3.3.3 và 3.4.2 phân tích tác động khi thay khóa, bỏ chi nhánh hoặc dựng giá từ danh mục. Chương 6 trình bày cạnh tranh và AS OF. | PASS phân tích |
| Quy định tác giả | [Khai báo](Thanh-vien-AI.md). Tệp dựng từ metadata chỉ để đối chiếu. Sinh viên tự xác nhận nguồn và bảo vệ lập luận. | PARTIAL |
