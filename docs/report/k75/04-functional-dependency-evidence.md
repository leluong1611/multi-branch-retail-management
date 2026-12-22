> **Căn cứ lịch sử 020.** Khi áp dụng cho 021, bỏ LoaiBienDong khỏi LICH_SU_DIEM. Xem [chương 3](chapter-03.md) và [ERD 021](ERD-021.md).

> Bản trích đối chiếu trước e21b47f. Với ERD, Use Case, Q04 và rubric, dùng kết luận tại [hồ sơ K75](README.md).

# 04 · Căn cứ xác định khóa và phụ thuộc hàm

## Khóa ứng viên có chứng cứ khai báo

Xuất từ các chỉ mục duy nhất đang bật, không lọc, toàn bộ cột NOT NULL. Loại tập có tập con duy nhất đã biết. Mỗi nhóm ngoặc là **một** tập thuộc tính. Đây là các khóa tối thiểu theo ràng buộc tìm thấy, chưa khẳng định đã bao quát khóa ngữ nghĩa. Không dùng việc dữ liệu mẫu không trùng để kết luận. So sánh chuỗi theo collation ở 01.

Nếu K xác định duy nhất một bộ trong quan hệ R ở một thời điểm thì có căn cứ để xét K → các thuộc tính còn lại của R. Hãy kiểm tra tính tối thiểu bằng cách lần lượt bỏ từng thành phần. Khóa ngoại không tự xác định duy nhất dòng con.

| Quan hệ | PK | Khóa thay thế có UQ | Căn cứ thay thế |
| --- | --- | --- | --- |
| BIEN_DONG_KHO | (MaBienDong) | — | — |
| CHENH_LECH_CHUYEN_KHO | (MaChenhLech) | (MaChiTietChuyen) | UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen |
| CHI_NHANH | (MaChiNhanh) | — | — |
| CHI_TIET_CHUYEN_KHO | (MaChiTietChuyen) | (MaPhieuChuyen,MaHangHoa) | UQ_CTCK_HANGHOA |
| CHI_TIET_HOA_DON | (MaChiTietHoaDon) | (MaHoaDon,MaHangHoa) | UQ_CTHD_HANGHOA |
| CHI_TIET_PHIEU_NHAP | (MaChiTietNhap) | — | — |
| CHI_TIET_PHIEU_XUAT | (MaChiTietXuat) | (MaPhieuXuat,MaHangHoa) | UQ_CTPX_HANGHOA |
| DANH_MUC | (MaDanhMuc) | — | — |
| HANG_HOA | (MaHangHoa) | — | — |
| HANG_HOA_HISTORY | — | — | — |
| HOA_DON | (MaHoaDon) | — | — |
| KHACH_HANG | (MaKhachHang) | (SoDienThoai) | UQ_KHACH_HANG_SoDienThoai |
| KHO_HANG | (MaKho) | (MaChiNhanh) | UQ_KHO_HANG_MaChiNhanh |
| LICH_SU_DIEM | (MaLichSuDiem) | (MaHoaDon) | UQ_LICH_SU_DIEM_MaHoaDon |
| NHA_CUNG_CAP | (MaNhaCungCap) | — | — |
| NHAT_KY_HE_THONG | (MaNhatKy) | — | — |
| PHIEU_CHUYEN_KHO | (MaPhieuChuyen) | — | — |
| PHIEU_NHAP | (MaPhieuNhap) | — | — |
| PHIEU_XUAT | (MaPhieuXuat) | — | — |
| TAI_KHOAN | (MaNhanVien) | (TenDangNhap) | UQ_TAI_KHOAN_TenDangNhap |
| THANH_TOAN | (MaThanhToan) | (MaHoaDon) | UQ_THANH_TOAN_MaHoaDon |
| TON_KHO | (MaKho,MaHangHoa) | — | — |
| VAI_TRO | (MaVaiTro) | (TenVaiTro) | UQ_VAI_TRO_TenVaiTro |
| WebComposeMigration | (Name) | — | — |


**23 PK và 10 khóa thay thế.** Đặc biệt, KHO_HANG có hai định danh độc lập do BR-02 giới hạn mỗi chi nhánh tối đa một kho. BR-29 hỗ trợ SoDienThoai của KHACH_HANG. UQ MaHoaDon ở THANH_TOAN và LICH_SU_DIEM phù hợp mô hình một thanh toán và tối đa một lần tích. Không ngoại suy các UQ này sang phiên bản có hoàn tiền hoặc tách thanh toán.

## Các suy luận cần kiểm tra hoặc bác bỏ

| Giả thuyết | Căn cứ và hướng tự kiểm |
|---|---|
| MaVach hoặc TenHangHoa là khóa | BR-03 chỉ nói mã hàng. Không có UQ tương ứng. Yêu cầu quy tắc về mã vạch trước khi thêm FD |
| Mã phiếu nhập và mã hàng xác định giá nhập | Chưa có căn cứ. 003 cho thêm dòng, tổng hợp theo mã hàng trước khi tăng tồn. Thử xét hai dòng cùng hàng khác giá. Không sao chép UQ từ phiếu xuất |
| MaHoaDon xác định MaKhachHang trong sổ điểm | Có UQ ở sổ, nhưng tính nhất quán khách của sổ với khách của hóa đơn là điều kiện liên bảng. Xem trigger 007 |
| MaNhanVien xác định MaChiNhanh trên mọi hóa đơn lịch sử | Bảng tài khoản lưu phân công hiện tại. 015 cho cập nhật. Phải hỏi về điều chuyển nhân viên và thời điểm lập chứng từ |
| MaHangHoa xác định DonGiaBan của mọi lần bán | Giá danh mục thay đổi. Đơn giá được chụp theo dòng, không suy FD này từ giá hiện tại |
| MaHangHoa và SysStartTime là khóa lịch sử | Không có PK/UQ trên HANG_HOA_HISTORY. Không đặt khóa giả định vì mốc thời gian trông khác nhau trong mẫu |
| Một mã chi tiết nguồn xác định mọi biến động kho | UX lọc chỉ xét nguồn đang có giá trị. Với chuyển phải thêm LoaiBienDong. Cần phát biểu điều kiện của từng tập con trước khi viết FD |
| Mọi chi nhánh có đúng một kho | Đây còn là điều kiện tồn tại. FD về tính duy nhất không thay thế quy tắc bắt buộc tham gia |

## Trích quy tắc SRS và đối chiếu triển khai

[BR gốc](../../requirements/10-business-rules.md) ở dưới giữ nguyên mã để tự đối chiếu. Không chuyển quy tắc thời gian, điều kiện tổng, quyền hoặc rollback thành FD chỉ vì chúng được gọi là BR.

| BR gốc | Nội dung đã ghi trong SRS | UC |
| --- | --- | --- |
| BR-01 | Mã chi nhánh duy nhất. | UC-07 |
| BR-02 | Mỗi chi nhánh có một kho riêng. | UC-07 |
| BR-03 | Mã hàng hóa duy nhất toàn chuỗi. | UC-09 |
| BR-04 | Giá bán thống nhất toàn chuỗi. | UC-10 |
| BR-05 | Không xóa vật lý dữ liệu đã phát sinh giao dịch. | UC-07, UC-09, UC-11 |
| BR-06 | Tồn kho không âm. | UC-15, UC-16, UC-19, UC-23 |
| BR-07 | Quản lý tồn theo chi nhánh, hàng hóa và lô. Mã lô duy nhất trong phạm vi từng hàng hóa. Phân biệt các lần nhập cùng lô và truy vết được số lượng nhập, xuất, còn lại theo từng lần nhập tại kho (DEC-49). | UC-12, UC-15, UC-16, UC-19, UC-20, UC-21, UC-23, UC-25 |
| BR-08 | Không bán từ ngày hết hạn ghi trên lô. | UC-22, UC-23 |
| BR-09 | Khi bán và chuyển kho, FEFO ưu tiên lô còn hạn có hạn gần nhất. Nếu cùng hạn, xét FIFO theo BR-10 (DEC-49). | UC-19, UC-23 |
| BR-10 | Hàng không có hạn để trống ngày hết hạn và áp dụng FIFO. Mỗi mặt hàng thống nhất một loại quản lý hạn. FIFO dựa trên thời điểm xác nhận nhập tại kho hiện tại. Hàng chuyển đến và hàng trả được nhập lại dùng thời điểm xác nhận nhập tại kho đó (DEC-49). | UC-15, UC-19, UC-20, UC-21, UC-23, UC-25 |
| BR-11 | Cảnh báo hàng sắp hết hạn trước 7 ngày. | UC-14 |
| BR-12 | Cảnh báo khi số lượng đủ điều kiện bán thấp hơn mức tồn tối thiểu của hàng tại chi nhánh. Loại trừ hàng hết hạn và hàng đang vận chuyển. Báo cáo phân biệt tồn thực tế với tồn có thể bán (DEC-53). | UC-13, UC-14, UC-30 |
| BR-13 | Số lượng nhập, xuất lớn hơn 0. | UC-15, UC-16 |
| BR-14 | Chỉ tăng tồn khi xác nhận nhập thành công. | UC-15 |
| BR-15 | Chỉ giảm tồn khi xác nhận xuất thành công và đủ tồn. | UC-16 |
| BR-16 | Phiếu xuất có lý do. | UC-16 |
| BR-17 | Không lập thêm phiếu xuất để trừ tồn lần nữa cho bán hàng hoặc chuyển kho. | UC-16, UC-19, UC-23 |
| BR-18 | Chi nhánh gửi và nhận khác nhau. | UC-18 |
| BR-19 | Chỉ xuất chuyển phiếu đã lập, chưa xác nhận xuất và đủ tồn. Cho phép điều chỉnh lô trước khi xác nhận xuất và phải ghi nhận việc thay đổi, kể cả khi hệ thống đề xuất lô khác. Kiểm tra lại tồn và FEFO/FIFO trước khi xác nhận. Giữ nguyên thông tin thực gửi sau xác nhận (DEC-50). | UC-18, UC-19 |
| BR-20 | Xác nhận xuất chuyển giảm tồn gửi tương ứng. | UC-19 |
| BR-21 | Chỉ tăng tồn nhận khi hoàn tất xác nhận nhận hàng. | UC-20, UC-21 |
| BR-22 | Hàng đang vận chuyển không tính vào tồn có thể bán ở kho nhận. | UC-19, UC-20 |
| BR-23 | Ghi sai lệch theo từng dòng hàng và lô. Nhận thiếu: quản lý chi nhánh nhận xác nhận hao hụt, ghi lý do và số thực nhận trước khi hoàn tất. Nhận thừa: ghi sai lệch, chưa hoàn tất đến khi đối chiếu đúng số gửi (DEC-50). | UC-20, UC-21 |
| BR-24 | Số lượng bán lớn hơn 0 và không vượt tồn có thể bán. | UC-22, UC-23 |
| BR-25 | Hóa đơn lưu giá bán tại thời điểm mua. | UC-22, UC-23 |
| BR-26 | Khi thực trả lớn hơn 0, hóa đơn dùng một phương thức là tiền mặt hoặc chuyển khoản. Khi thực trả bằng 0, hóa đơn được hoàn tất mà không yêu cầu phương thức, không thu tiền và không tích thêm điểm (DEC-41). | UC-23 |
| BR-27 | Không xác nhận thanh toán thành công nhiều lần cho một hóa đơn. | UC-23 |
| BR-28 | Khi lỗi xảy ra sau nhận tiền hoặc hoàn tiền, thông báo và đối chiếu trước khi xử lý lại. Nếu đã nhận tiền và không thể hoàn tất bán hàng, hoàn lại tiền. Dữ liệu đối chiếu phải tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Nếu CSDL mất kết nối hoàn toàn, phải có bằng chứng đối chiếu bên ngoài trước khi xử lý lại. Ngăn thu tiền, hoàn tiền, trừ tồn hoặc cộng điểm trùng. Không tích hợp ngân hàng thật (DEC-52). | UC-23, UC-25 |
| BR-29 | Số điện thoại thành viên không trùng. | UC-26 |
| BR-30 | Chỉ thành viên được tích và dùng điểm. | UC-23, UC-27 |
| BR-31 | Cứ 10.000 đồng thực trả sau giảm điểm được 1 điểm, làm tròn xuống. | UC-23 |
| BR-32 | 1 điểm sử dụng bằng 100 đồng. | UC-27 |
| BR-33 | Điểm không hết hạn. | UC-28 |
| BR-34 | Điểm dùng không vượt số dư; tiền giảm không vượt giá trị hóa đơn. | UC-27 |
| BR-35 | Điểm chỉ cập nhật khi giao dịch thành công; tích bằng Trigger, không tích trùng hóa đơn. | UC-23, UC-27 |
| BR-36 | Chỉ trả toàn bộ hóa đơn, có hóa đơn gốc và tại chi nhánh đã mua. Kiểm tra giới hạn tối đa 72 giờ từ thanh toán thành công tại thời điểm tiếp nhận yêu cầu hợp lệ. Yêu cầu hợp lệ đang chờ đủ điểm thu hồi có thể tiếp tục sau 72 giờ (DEC-51). | UC-25 |
| BR-37 | Hàng còn nguyên vẹn, chưa mở bao bì hoặc có lỗi được xác nhận. | UC-25 |
| BR-38 | Chỉ nhập lại tồn có thể bán đối với hàng đủ điều kiện bán. | UC-25 |
| BR-39 | Hoàn tiền thực trả, hoàn điểm đã dùng, thu hồi điểm đã tích. Kiểm tra số dư hiện tại cộng điểm được hoàn đủ thu hồi; nếu thiếu, chờ quản lý và chưa hoàn tất. | UC-25 |
| BR-40 | Mỗi hóa đơn chỉ hoàn tất trả hàng một lần. | UC-25 |

## Dự thảo Core và dấu vết thực thi

Nguồn [17](../../requirements/17-core-business-rules-proposal.md). Tên viết tắt 003–020 tra trong 01. Liên kết đến mã chỉ là điểm kiểm tra, không thay bản phê duyệt.

| Mã tạm | Quy tắc đề xuất | Nguồn | Căn cứ kiểm tra |
| --- | --- | --- | --- |
| CBR-01 | Mã chi nhánh duy nhất | BR-01 | CHI_NHANH PK |
| CBR-02 | Mỗi chi nhánh một kho | BR-02 | KHO_HANG UQ + 015 tạo cùng kho |
| CBR-03 | Mã hàng duy nhất toàn chuỗi | BR-03 | HANG_HOA PK |
| CBR-04 | Giá chung toàn chuỗi, tra được lịch sử giá bằng temporal table | BR-04, yêu cầu DT02 | HANG_HOA.GiaBan, 008 AS OF |
| CBR-05 | Không xóa vật lý dữ liệu đã phát sinh giao dịch | BR-05 | TrangThai ở dữ liệu nền, 015. Không suy ra mọi DELETE bị cấm |
| CBR-06 | Tồn không âm kể cả truy cập đồng thời | BR-06 | CK_TKHO_SOLUONG + cập nhật có điều kiện 004–006 |
| CBR-07 | Tồn theo kho và hàng hóa; lịch sử biến động truy vết chứng từ | BR-07 (sửa) | TON_KHO PK ghép và FK sổ về chứng từ |
| CBR-08 | Số lượng nhập xuất chuyển bán là số nguyên dương | BR-13,24 | Kiểu int và CHECK của bốn bảng chi tiết |
| CBR-09 | Chỉ tăng tồn khi xác nhận nhập thành công | BR-14 | 003 xác nhận nhập |
| CBR-10 | Chỉ giảm tồn khi xác nhận xuất thành công và đủ tồn | BR-15 | 004 xác nhận xuất |
| CBR-11 | Phiếu xuất có lý do; không trừ tồn lần nữa cho bán hoặc chuyển | BR-16,17 | CK_PX_LYDO và các luồng 004–006 |
| CBR-12 | Kho gửi và nhận khác nhau | BR-18 | CK_PCK_KHO |
| CBR-13 | Chỉ xuất chuyển phiếu đã lập, đủ tồn; đóng băng số thực gửi khi xác nhận | BR-19,20 (sửa) | 005 sp_XuatChuyen |
| CBR-14 | Chỉ tăng tồn nhận khi xác nhận nhận thành công; hàng đang chuyển không tính tồn bán tại nơi nhận | BR-21,22 | 005 sp_NhanChuyen |
| CBR-15 | Sai lệch phải được ghi nhận và đối chiếu; không tự cộng vượt số gửi; chưa chốt xử lý thiếu | BR-23 (sửa) | 005 sp_KiemDemChuyen và sp_XuLyChenhLechChuyen, chính sách còn chờ duyệt |
| CBR-16 | Bán không vượt tồn khả dụng | BR-24 | 006 L40–41 |
| CBR-17 | Hóa đơn lưu đơn giá tại lúc mua | BR-25 | 006 L21 và CHI_TIET_HOA_DON.DonGiaBan |
| CBR-18 | Một phương thức thanh toán giả lập tiền mặt hoặc chuyển khoản; tổng tiền dương | BR-26 (sửa) | UQ hóa đơn, CK_TT_PHUONGTHUC, CK_TT_SOTIEN |
| CBR-19 | Hoàn tất hóa đơn, giảm tồn và tích điểm nguyên tử; không hoàn tất trùng; lỗi rollback toàn bộ | BR-27,28 (sửa) | 006 và trigger 007 |
| CBR-20 | Điện thoại thành viên duy nhất | BR-29 | UQ KHACH_HANG.SoDienThoai |
| CBR-21 | Chỉ thành viên tích điểm, mỗi 10.000 đồng thực trả được 1 điểm làm tròn xuống | BR-30,31 (sửa) | 007 L10–13, chỉ ghi khi được ít nhất 1 điểm |
| CBR-22 | Điểm không hết hạn; trigger tích đúng một lần khi bán thành công | BR-33,35 | 007 và UQ LICH_SU_DIEM.MaHoaDon. Không có cột hết hạn |
| CBR-23 | Danh mục cha con không tạo chu trình | FR-03, DEC-43 | 015 L107–120 |
| CBR-24 | Người dùng chỉ thao tác trong vai trò và phạm vi chi nhánh được cấp | FR-34,35 | 015, 018, 019, Authorize phía web |
