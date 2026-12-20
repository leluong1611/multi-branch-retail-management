> **Căn cứ lịch sử 020.** Khi áp dụng cho 021, bỏ LoaiBienDong khỏi LICH_SU_DIEM. Xem [chương 3](chapter-03.md) và [ERD 021](ERD-021.md).

> Bản trích đối chiếu trước e21b47f. Với ERD, Use Case, Q04 và rubric, dùng kết luận tại [hồ sơ K75](README.md).

# 05 · Phiếu tự rà soát chuẩn hóa

**PARTIAL.** Chưa có bài chứng minh 3NF cho toàn bộ quan hệ Core. Tệp 01 trích lược đồ đang chạy, 04 trích bằng chứng về khóa. Sinh viên tự chọn tập FD, tính bao đóng và lập kết luận. Không lấy sự tồn tại của khóa thay thế tự tăng làm bằng chứng 3NF.

## Bốn trường hợp dễ nhầm

| Cụm | Dữ liệu gốc hoặc snapshot | Dẫn xuất và dư thừa có chủ đích | Kiểm tra tính nhất quán |
|---|---|---|---|
| Tồn kho | Sổ BIEN_DONG_KHO có lượng tăng giảm có dấu và nguồn chứng từ | TON_KHO.SoLuongTon là số dư lưu sẵn theo kho–hàng, dùng để kiểm tra và cập nhật khi tranh chấp | Tồn cuối bằng tồn đầu cộng biến động cùng phạm vi và kỳ. Không cộng trùng tồn đầu nếu đã có bút toán mở sổ. Hàng đang đi chưa tăng kho đích. Xem 003–006, CK_TKHO_SOLUONG |
| Tổng hóa đơn | SoLuongBan và DonGiaBan chụp trên dòng khi thêm hàng ở 006 L21. Số tiền thanh toán là sự kiện thực trả | HOA_DON không có cột tổng. fn_TongTienHoaDon tính tổng tích số lượng × đơn giá. Thanh toán lưu giá trị được đối chiếu khi chốt | 006 L37–44 so tổng với tham số, ghi tiền, giảm tồn và hoàn tất cùng giao dịch. Dòng nháp chưa có thanh toán là hợp lệ. Không nối tổng tiền với nhiều dòng rồi cộng lặp |
| Điểm | LICH_SU_DIEM ghi tăng theo hóa đơn thành viên | KHACH_HANG.SoDiemHienCo là số dư vật chất hóa. Mỗi hóa đơn đủ điều kiện đóng góp phần nguyên của tiền thực trả chia 10.000 | 007 L7–13 xét chuyển trạng thái và tiền từ 10.000. Đối chiếu theo từng khách, tính làm tròn từng hóa đơn, cộng số dư đầu kỳ nếu có. Không giả định đã triển khai đổi điểm |
| Lịch sử giá | GiaBan là giá hiện hành. DonGiaBan giữ sự kiện bán. HANG_HOA_HISTORY lưu phiên bản **cả dòng** | Temporal lưu phiên bản theo khoảng UTC nửa mở. Nhật ký giá lưu trước và sau phục vụ audit, có thể khác số phiên bản | 008 fn_GiaTaiThoiDiem. Kiểm thử ở hồ sơ 16 cho thấy giá danh mục 4.500 → 5.500, dòng bán vẫn 4.500. Phân biệt lúc thêm dòng, lúc hoàn tất và thời gian hệ thống |

Số dư lưu sẵn cần cơ chế đồng bộ và có nguy cơ sai lệch. Muốn kết luận vi phạm 3NF phải chỉ ra FD không thỏa điều kiện **trong một quan hệ**. Bằng nhau giữa tổng dẫn xuất và một cột ở bảng khác chưa đủ.

## Mẫu làm việc sinh viên tự điền

1. Chép chính xác R và miền thuộc tính từ 01. Đánh dấu cột có NULL và giả định về ngữ nghĩa, thời điểm. Kiểm tra tính nguyên tử của miền dữ liệu, nhất là JSON audit. Không tự tách JSON khi chưa biết mục đích.
2. Viết mỗi giả thiết X → A kèm BR hoặc ràng buộc nguồn. Tìm hai bộ hợp lệ cùng X khác A để thử bác bỏ. Nếu chưa bác bỏ được bằng dữ liệu, vẫn cần chứng cứ nghiệp vụ.
3. Tính X⁺ bằng cách bổ sung vế phải khi đã chứa toàn bộ vế trái cho đến khi ổn định. Kiểm tra mọi khóa ứng viên và thuộc tính nguyên tố thuộc ít nhất một khóa.
4. Rà 2NF với tất cả khóa ghép, kể cả khóa thay thế khi PK là một cột. Với mỗi FD không tầm thường X → A trong tập cần kiểm tra, 3NF đòi X là siêu khóa hoặc A là thuộc tính nguyên tố. Kiểm tra cả hệ quả bắc cầu.
5. Nếu phát hiện bất thường, sinh viên nêu phản ví dụ, đề xuất cách xử lý và tự kiểm tra nối không mất thông tin, bảo toàn phụ thuộc. Không áp dụng thay đổi lên database.

| Quan hệ gợi ý | Câu hỏi bảo vệ | FD, bao đóng và kết luận của sinh viên |
|---|---|---|
| TON_KHO | Bỏ MaKho hoặc MaHangHoa còn xác định đúng số dư không? | … |
| CHI_TIET_HOA_DON | Xét riêng từng phần của cặp UQ, đơn giá phụ thuộc vào thời điểm nào? | … |
| KHO_HANG | Hai định danh có làm thay đổi tập thuộc tính nguyên tố không? | … |
| CHI_TIET_PHIEU_NHAP | Vì sao nhóm theo hàng khi nhập không có nghĩa cặp đó là khóa? | … |
| LICH_SU_DIEM | Liên kết khách–hóa đơn nằm trong quan hệ nào và ai kiểm tra? | … |

Đọc thêm [đối chiếu sổ](../../../src/Retail.Web/docs/demo/03-demo-validation.md), [giao dịch](chapter-06.md), [temporal](evidence/price.txt). Các tài liệu report-evidence có tại workspace và gói minh chứng cũ.
