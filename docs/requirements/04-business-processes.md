# 4. QUY TRÌNH NGHIỆP VỤ

> Tài liệu Core hiện hành · [ERD Retail Core](../design/Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

Trạng thái: Đã chốt (DEC-17, DEC-18).

## 4.1. Các quy trình

Tên vai trò dưới đây dùng để mô tả công việc, chưa phải danh sách Actor chính thức.

### BP-01 – Quản lý chi nhánh
Quản lý toàn chuỗi nhập thông tin chi nhánh, kiểm tra mã và thông tin, lưu chi nhánh, thiết lập kho riêng và cập nhật trạng thái hoạt động.

### BP-02 – Quản lý hàng hóa
Quản lý toàn chuỗi nhập mã, tên, danh mục, đơn vị tính và giá bán; kiểm tra trùng lặp và lưu vào danh mục chung. Các chi nhánh dùng chung danh mục và giá bán.

### BP-03 – Quản lý nhà cung cấp
Quản lý toàn chuỗi và quản lý chi nhánh thêm, kiểm tra và cập nhật thông tin nhà cung cấp dùng chung. Nhân viên kho chỉ xem thông tin để lập phiếu nhập.

### BP-04 – Nhập kho
Nhân viên kho nhận hàng, lập phiếu nhập, ghi hàng hóa, số lượng, giá nhập, mã lô và hạn sử dụng. Kiểm tra thông tin và hàng thực tế. Nếu hợp lệ thì xác nhận nhập, tăng tồn theo lô; nếu không thì điều chỉnh hoặc từ chối nhập.

### BP-05 – Xuất kho
Nhân viên kho lập phiếu, chọn hàng, lô, số lượng và lý do xuất (ví dụ hàng hỏng, hết hạn). Kiểm tra tồn, xác nhận phiếu, giảm tồn và lưu lịch sử. Từ chối nếu không đủ hàng. Không lập phiếu xuất riêng cho bán hàng hoặc chuyển kho để tránh trừ tồn hai lần.

### BP-06 – Chuyển kho
Lập phiếu ghi chi nhánh gửi, nhận và hàng cần chuyển. Kiểm tra tồn theo lô, xác nhận xuất chuyển và giảm tồn kho gửi. Hàng chuyển sang trạng thái đang vận chuyển. Kho nhận kiểm tra hàng thực tế, xác nhận nhận hàng và tăng tồn khi hoàn tất. Nếu có sai lệch thì ghi nhận và chờ quản lý xử lý. Tổng hàng trong kho và đang vận chuyển được bảo toàn nếu không có hao hụt hay giao dịch khác.

### BP-07 – Bán hàng và thanh toán
Nhân viên lập hóa đơn, kiểm tra tồn và hạn sử dụng, xác định khách thành viên nếu có, kiểm tra điểm khách muốn dùng, tính số tiền thực trả. Nếu thực trả lớn hơn 0, xác nhận thanh toán bằng tiền mặt hoặc chuyển khoản. Nếu thực trả bằng 0, hoàn tất mà không yêu cầu phương thức, không thu tiền và không tích thêm điểm. Khi thành công, ghi hóa đơn, giảm tồn, ghi doanh thu, trừ điểm đã dùng và tích điểm bằng Trigger nếu đủ điều kiện. Các cập nhật CSDL liên quan thực hiện trong cùng giao dịch; nếu lỗi thì hoàn tác.

### BP-08 – Trả hàng và hoàn tiền
Nhân viên tra cứu hóa đơn gốc, kiểm tra thời hạn, điều kiện trả và tình trạng hàng. Lập chứng từ trả toàn bộ hóa đơn tại chi nhánh đã bán. Hoàn tiền thực trả, điều chỉnh doanh thu, hoàn điểm đã dùng và thu hồi điểm đã tích. Chỉ nhập lại hàng đủ điều kiện bán. Nếu không đủ điểm thu hồi thì chuyển quản lý xử lý, chưa hoàn tất trả hàng.

### BP-09 – Quản lý khách hàng thân thiết
Nhân viên tiếp nhận đăng ký, nhập thông tin, kiểm tra trùng lặp và tạo hồ sơ. Khách dùng chung hồ sơ tại mọi chi nhánh, có thể tra cứu lịch sử mua và điểm thưởng.

### BP-10 – Tích điểm thưởng
Khi hóa đơn của khách thành viên được xác nhận thanh toán thành công, Trigger tự động tích điểm theo BR-31 nếu đủ điều kiện, cập nhật số dư và lưu lịch sử gắn với giao dịch. Thực trả bằng 0 không phát sinh điểm mới.

### BP-11 – Sử dụng điểm thưởng
Kiểm tra số dư và số điểm khách muốn dùng, quy đổi thành tiền giảm trừ, tính số tiền còn phải trả. Trừ điểm khi giao dịch hoàn tất và lưu lịch sử sử dụng.

### BP-12 – Kiểm soát tồn kho và hạn sử dụng
Theo dõi tồn theo chi nhánh và lô, so sánh với mức tối thiểu, cảnh báo thiếu hàng và hàng sắp hết hạn. Không bán từ ngày hết hạn ghi trên lô. Khi bán và chuyển kho, ưu tiên lô còn hạn có ngày hết hạn gần nhất (FEFO), cùng hạn thì ưu tiên lô nhập trước. Hàng không có hạn áp dụng FIFO.

### BP-13 – Báo cáo và thống kê
Quản lý chọn loại báo cáo, chi nhánh và thời gian. Hệ thống kiểm tra quyền, truy vấn và hiển thị kết quả.

| Mã | Báo cáo |
|---|---|
| RPT-01 | Doanh thu theo chi nhánh |
| RPT-02 | Doanh thu theo ngày, tháng, năm |
| RPT-03 | Tồn kho từng chi nhánh |
| RPT-04 | Tồn kho toàn chuỗi |
| RPT-05 | Nhập – xuất – tồn |
| RPT-06 | Hàng bán chạy |
| RPT-07 | Hàng sắp hết hạn |
| RPT-08 | Hàng dưới mức tồn tối thiểu |
| RPT-09 | Khách hàng thân thiết và điểm thưởng |
| RPT-10 | Lịch sử chuyển kho |
| RPT-11 | Trả hàng và hoàn tiền |

### BP-14 – Quản lý tài khoản và phân quyền
Quản trị viên tạo tài khoản, gán vai trò và phạm vi chi nhánh. Người dùng đăng nhập; hệ thống xác thực, kiểm tra quyền trước khi thực hiện nghiệp vụ và lưu lịch sử thao tác cần thiết.

### BP-15 – Quản trị và vận hành
Quản trị viên theo dõi CSDL, kiểm tra tính nhất quán giao dịch, phân tích và tối ưu truy vấn, sao lưu, phục hồi và kiểm tra kết nối ứng dụng.

## 4.2. Chính sách nghiệp vụ

| Mã | Nội dung |
|---|---|
| POL-01 | Ưu tiên bán và chuyển lô còn hạn có ngày hết hạn gần nhất. |
| POL-02 | Không bán hàng hết hạn. |
| POL-03 | Cảnh báo hàng sắp hết hạn trước 7 ngày. |
| POL-04 | Mức tồn tối thiểu riêng theo sản phẩm và chi nhánh, so sánh với lượng đủ điều kiện bán, loại trừ hàng hết hạn và đang vận chuyển (DEC-53). |
| POL-05 | Cứ 10.000 đồng thực trả được 1 điểm, làm tròn xuống. |
| POL-06 | 1 điểm sử dụng tương đương 100 đồng. |
| POL-07 | Tích điểm trên số tiền thực trả sau khi dùng điểm. |
| POL-08 | Điểm thưởng không hết hạn. |
| POL-09 | Chỉ trả toàn bộ hóa đơn. Kiểm tra tối đa 72 giờ từ thanh toán thành công khi tiếp nhận yêu cầu hợp lệ. Yêu cầu hợp lệ đang chờ đủ điểm được tiếp tục sau 72 giờ (DEC-51). |
| POL-10 | Có hóa đơn gốc và đáp ứng điều kiện trả hàng. |
| POL-11 | Trả tại chi nhánh đã mua. |
| POL-12 | Chỉ nhập lại hàng đủ điều kiện bán. |
| POL-13 | Nếu nhận hàng không khớp số gửi, ghi nhận sai lệch và chờ quản lý xử lý trước khi hoàn tất phiếu. |
| POL-14 | Khách vãng lai được mua hàng nhưng không tích điểm. |
| POL-15 | Hóa đơn lưu giá bán tại thời điểm mua. |
| POL-16 | Không xóa vật lý dữ liệu đã phát sinh giao dịch. |
| POL-17 | Hóa đơn có số tiền thực trả lớn hơn 0 dùng một phương thức: tiền mặt hoặc chuyển khoản; thực trả 0 không cần phương thức. |
| POL-18 | Số điện thoại khách hàng thân thiết không trùng nhau. |

## 4.3. Quy định bổ sung

- Hàng không có hạn sử dụng được để trống ngày hết hạn.
- Tồn kho không được âm.
- Không dùng điểm vượt số dư hoặc quy đổi vượt giá trị hóa đơn.
- Khi trả hàng, hoàn tiền thực trả và điểm đã dùng, thu hồi điểm đã tích từ hóa đơn.
- Nếu không đủ điểm thu hồi, chuyển quản lý xử lý, chưa hoàn tất trả hàng.
- Hàng đang vận chuyển chưa tính vào tồn có thể bán ở kho nhận.

Ví dụ: hóa đơn 200.000 đồng, dùng 50 điểm tương đương 5.000 đồng. Khách trả 195.000 đồng và được tích 19 điểm nếu đủ điều kiện.

## 4.4. Nội dung cần làm rõ ở các bước sau

Actor đã chốt theo DEC-19. Quyền cụ thể theo 12-permission-matrix.md; ngoại lệ theo đặc tả Use Case và Business Rules.

## 4.5. Bổ sung theo DEC-24 đến DEC-28

- Trả hàng: hàng nguyên vẹn, chưa mở bao bì hoặc có lỗi được xác nhận; giữ các điều kiện POL-09 đến POL-12.
- Thiếu điểm thu hồi: chờ quản lý, chỉ hoàn tất khi đủ điểm.
- Chuyển kho thiếu: quản lý xác nhận hao hụt, ghi lý do và nhập số lượng thực nhận; ghi nhận hao hụt và tăng tồn nhận theo thực nhận khi hoàn tất.
- Hàng không có hạn sử dụng: ưu tiên lô nhập trước (FIFO).
- Đã nhận tiền nhưng giao dịch CSDL thất bại: thông báo, đối chiếu và hoàn lại tiền nếu không thể hoàn tất.

Chi tiết xem [Use Case SRS v1.0](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md). Các chính sách cũ vẫn giữ nguyên.

## 4.6. Bổ sung theo DEC-30 đến DEC-36

- Nhận thừa: ghi sai lệch, chưa hoàn tất đến khi đối chiếu đúng số gửi.
- Lô cùng hạn ưu tiên nhập trước; mỗi mặt hàng thống nhất loại quản lý hạn.
- Khi tiếp nhận yêu cầu trả hàng hợp lệ, kiểm tra tối đa 72 giờ kể từ thanh toán thành công. Kiểm tra số dư cộng điểm được hoàn đủ thu hồi. Yêu cầu hợp lệ đang chờ đủ điểm được tiếp tục sau 72 giờ (DEC-51).
- Không bán từ ngày hết hạn.
- Thực trả 0 vẫn hoàn tất hóa đơn, không thu tiền, không cần phương thức thanh toán (DEC-41), không tích thêm điểm.

Chi tiết tại 10-business-rules.md.

## 4.7. Bổ sung theo DEC-49 đến DEC-53

- Khi hàng nhập từ nhà cung cấp, chuyển đến hoặc trả lại đủ điều kiện bán, ghi nhận lần nhập theo thời điểm xác nhận nhập tại kho hiện tại. Dùng mốc đó cho FIFO và khi FEFO gặp cùng hạn. Truy vết số nhập, xuất, còn lại theo lần nhập (DEC-49).
- Với phiếu chưa xác nhận xuất, có thể điều chỉnh lô có ghi nhận. Kiểm tra lại tồn và FEFO/FIFO trước khi xác nhận xuất. Sau xác nhận, giữ nguyên thông tin thực gửi và ghi sai lệch theo dòng hàng, lô (DEC-50).
- Ghi thời điểm tiếp nhận yêu cầu trả hợp lệ, trạng thái và thời điểm hoàn tất. Yêu cầu đang chờ đủ điểm được tiếp tục sau hạn 72 giờ nếu đã tiếp nhận đúng hạn (DEC-51).
- Khi đã nhận hoặc hoàn tiền, đối chiếu theo BR-28 và DR-19 trước khi xử lý lại nếu có lỗi. Dữ liệu đối chiếu tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Nếu mất kết nối CSDL hoàn toàn, cần bằng chứng bên ngoài (DEC-52).
- Khi cảnh báo dưới ngưỡng, dùng lượng đủ điều kiện bán, loại trừ hàng hết hạn và đang vận chuyển. Báo cáo phân biệt tồn thực tế với tồn có thể bán (DEC-53).
