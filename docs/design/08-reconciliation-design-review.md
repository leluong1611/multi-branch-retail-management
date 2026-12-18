# Rà soát phương án đối soát giao dịch DEC-52

> Tài liệu Core hiện hành · [ERD Retail Core](Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

**Kết luận: phương án đáp ứng một phần ở mức thiết kế.** Việc tạo mã trước khi giao nhận tiền, lưu bằng chứng trong giao dịch riêng, tạm dừng khi chưa rõ kết quả và kiểm tra trạng thái đã commit trước khi xử lý lại phù hợp với DEC-52. Còn mở cách lưu khi chứng từ chưa commit, cách bảo vệ bằng chứng trong khoảng giữa giao nhận tiền và ghi nhận, và cách chống xử lý trùng khi thử lại hoặc xử lý đồng thời.

## Căn cứ và phạm vi

- DEC-52 yêu cầu ghi mã giao dịch, số tiền, thời gian, nhân viên, phương thức, trạng thái và nội dung xử lý. Bằng chứng phải tồn tại độc lập với giao dịch nghiệp vụ bị rollback. Khi PostgreSQL mất kết nối hoàn toàn, cần bằng chứng bên ngoài trước khi xử lý lại. Phạm vi đồ án dùng tiền mặt hoặc chuyển khoản mô phỏng. [SRS v1.0](../requirements/SRS-v1.0.md) · [DEC-52](../requirements/00-decisions.md#L65) · [DR-19](../requirements/11-data-requirements.md#L25) · [DR-22](../requirements/11-data-requirements.md#L28).
- Bán hàng hoàn tất cùng tồn và điểm. Nếu đã nhận tiền và hết khả năng hoàn tất, phải hoàn tiền. Trả hàng hoàn tiền thực trả và thực hiện các cập nhật liên quan theo điều kiện trả hàng. Hóa đơn 0 đồng có xác nhận nghiệp vụ, không có giao nhận tiền, phương thức hay tích điểm mới. [BR-26 đến BR-28](../requirements/10-business-rules.md#L54) · [BR-35 đến BR-40](../requirements/10-business-rules.md#L68) · [UC-23](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L401) · [UC-25](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L436).
- ERD hiện có HOA_DON và THANH_TOAN ở trang 4, PHIEU_TRA_HANG ở trang 5 và NHAT_KY_HE_THONG ở trang 6. DOI_SOAT_GIAO_DICH là phương án dự kiến. [ERD](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) · [Kiểm kê](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/05-erd-inventory.md) · [Ma trận truy vết](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/07-erd-traceability-matrix.md) · [DBT-32 đến DBT-34](04-database-validation-plan.md#L38).

### Mã rà soát từ nhiệm vụ 15

| Mã | Nội dung liên quan |
| --- | --- |
| [RV-01](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L39) | Bằng chứng nhận tiền sau hoàn tác. |
| [RV-02](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L49) | Bằng chứng hoàn tiền sau hoàn tác, kể cả khi phiếu trả chưa hoàn tất. |
| [RV-03](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L59) | Đối soát khi CSDL ngừng hoàn toàn. |
| [RV-04](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L69) | Cạnh tranh khi tiêu thụ cùng lần nhận, liên quan lúc kiểm tra và hoàn tất bán lại. |
| [RV-05](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L79) | Hoàn tất bán và thu tiền đúng một lần. |
| [RV-06](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L89) | Hoàn tất trả đúng một lần. |
| [RV-08](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L109) | Biến động điểm đúng một lần. |
| [RV-22](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L249) · [RV-24](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L269) · [RV-25](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L279) | Điều kiện phương thức và lần thử thanh toán, FK nhân viên, phạm vi chi nhánh. |
| [RV-28](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L309) · [RV-29](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L319) | Nguồn sự kiện audit, lọc thông tin nhạy cảm và bảo vệ lịch sử. |

RV-01 đến RV-03 là các phát hiện trực tiếp về bằng chứng DEC-52. Các mã còn lại liên quan đến cách xử lý, kiểm soát quyền và lưu dấu vết. Trạng thái của các mục rà soát vẫn mở.

## Kiểm kê DOI_SOAT_GIAO_DICH

| # | Thuộc tính | Nguồn và nội dung cần chốt |
| ---: | --- | --- |
| 1 | MaDoiSoat | Sinh viên chọn, PK dự kiến. Phải giữ cùng mã cho cùng yêu cầu khi gửi lại, kể cả từ giấy hoặc tệp. |
| 2 | MaHoaDon | Sinh viên chọn, FK dự kiến tới HOA_DON. Cần chốt cách ghi tham chiếu khi hóa đơn chưa tồn tại trong dữ liệu đã commit. |
| 3 | MaPhieuTra | Sinh viên chọn, FK dự kiến tới PHIEU_TRA_HANG. Có thể NULL, bắt buộc về nghiệp vụ đối với hoàn tiền trả hàng. Thời điểm áp dụng FK còn mở. |
| 4 | MaNhanVien | Sinh viên chọn, FK dự kiến tới TAI_KHOAN.MaNhanVien. Ghi người thực hiện giao nhận tiền, cần phân biệt với người nhập lại bằng chứng. |
| 5 | MaQuanLyXacMinh | Sinh viên chọn, FK dự kiến tới TAI_KHOAN.MaNhanVien, có thể NULL trước xác minh. Chốt phạm vi chi nhánh và điều kiện bắt buộc. |
| 6 | LoaiGiaoDich | Sinh viên chọn. Phân biệt nhận tiền, hoàn tiền trả hàng và hoàn tiền khắc phục bán hàng. |
| 7 | SoTienGiaoDich | Sinh viên chọn. Cần phân biệt số tiền dự kiến lúc khởi tạo với số thực tế được xác minh khi lệch hoặc chưa biết. |
| 8 | PhuongThucThanhToan | Sinh viên chọn. Cần phân biệt phương thức dự kiến với phương thức xác nhận. Hóa đơn 0 đồng không yêu cầu phương thức. |
| 9 | ThoiGianThucHien | Sinh viên chọn. Là thời điểm giao nhận tiền thật khi xác định được, có thể chưa biết lúc khởi tạo hoặc chờ xác minh. |
| 10 | TrangThaiTien | Sinh viên chọn. Biểu diễn kết quả giao nhận tiền của từng hành động. |
| 11 | TrangThaiNghiepVu | Sinh viên chọn. Biểu diễn tiến độ hoàn tất hoặc xử lý hồ sơ đối soát. Cần phân biệt với kết quả commit quan sát được. |
| 12 | BangChungDoiSoat | Sinh viên chọn. Chốt loại bằng chứng, cách truy xuất, xác minh, bảo vệ bản gốc và xử lý sai khác. |
| 13 | ThoiGianXacMinh | Sinh viên chọn. Có thể thiếu trước xác minh. Cần quy ước nhất quán với người xác minh và lần xác minh lại. |
| 14 | KetQuaXuLy | Sinh viên chọn. Phân biệt các kết quả xử lý và lưu căn cứ đóng hồ sơ. |
| 15 | ThoiGianKhoiTao | Bổ sung kỹ thuật đề xuất. Ghi lúc tạo yêu cầu và cấp mã. |
| 16 | ThoiGianCapNhat | Bổ sung kỹ thuật đề xuất. Ghi lần cập nhật gần nhất. Lịch sử các lần xác minh vẫn cần được rà soát riêng. |

### Khóa và lực lượng dự kiến

- Một hóa đơn hoặc phiếu trả có thể có **0..N** bản ghi đối soát. Khi liên kết được xác lập, mỗi bản ghi thuộc một hóa đơn. Phiếu trả là **0..1** theo loại giao dịch, bắt buộc đối với hoàn tiền trả hàng. Hoàn tiền khắc phục bán hàng gắn với giao dịch nhận tiền gốc và không có phiếu trả. Cần chốt cách nhận diện giao dịch gốc khi có nhiều lần thử.
- Nếu có cả hai mã chứng từ, PHIEU_TRA_HANG.MaHoaDonGoc phải trùng MaHoaDon của đối soát. Hai FK riêng chỉ kiểm tra từng đích tồn tại. Với hoàn tiền trả hàng có thể suy ra hóa đơn từ phiếu trả, trong khi nhận tiền và hoàn tiền khắc phục vẫn cần đường đến hóa đơn. Sinh viên cần xác định lý do lưu cả hai và cách kiểm tra nhất quán.
- Giao dịch lưu độc lập không dựa được vào phiếu trả hoặc hóa đơn còn chưa commit trong giao dịch khác. FK có thể khiến việc ghi bằng chứng phải chờ hoặc thất bại. FK kiểm tra muộn trong cùng giao dịch vẫn không cho phép commit bằng chứng với đích chưa tồn tại. Cần cân nhắc chứng từ có định danh đã commit trước khi giao nhận tiền hoặc ghi bằng chứng bằng mã nghiệp vụ ổn định và gắn FK khi chứng từ tồn tại. Nguyên tắc là vẫn ghi được bằng chứng đúng thời điểm, kể cả khi chứng từ cuối cùng không hình thành.
- MaDoiSoat duy nhất chỉ chống gửi trùng cùng mã. Hai mã khác nhau vẫn có thể được cấp cho cùng một hành động thực tế. Cần nhận diện yêu cầu trước khi thao tác tiền, thử lại bằng mã cũ, so khớp số tiền, loại và chứng từ. Cùng mã với nội dung khác phải dừng để xác minh. Giới hạn chỉ một xác nhận bán thành công và chỉ một phiếu trả hoàn tất cần được bảo đảm cả khi có nhiều mã đối soát.
- THANH_TOAN biểu diễn lần thử và kết quả nghiệp vụ của hóa đơn. DOI_SOAT_GIAO_DICH biểu diễn yêu cầu và bằng chứng tiền thực. Cần xác định một lần thử nối với lần nhận tiền nào, xử lý trường hợp không có THANH_TOAN do rollback, và cách nối hoàn tiền khắc phục với lần nhận đã xác minh. Đích FK và lực lượng giữa hai thực thể chưa chốt. MaNhanVien và MaQuanLyXacMinh cùng tham chiếu tài khoản nhưng đại diện hai vai trò khác nhau.

## Trạng thái, tổ hợp và điều kiện chuyển

Ba thông tin cần đọc riêng: tiền thực đã giao hay chưa, giao dịch PostgreSQL đã commit hay chưa, và hồ sơ đối soát còn mở hay đã đóng. NHAT_KY_HE_THONG chứng minh thao tác nào được ghi nhận. Bằng chứng độc lập ghi sự kiện tiền, có thể tồn tại khi bút toán nghiệp vụ và audit trong cùng giao dịch bị rollback.

| TrangThaiTien | Nghĩa và chuyển trạng thái dự kiến |
| --- | --- |
| CHUA_THUC_HIEN | Mới khởi tạo hoặc đã xác minh chưa có tiền giao nhận. Khi bắt đầu thực hiện mà chưa xác minh kết quả, dùng CHUA_XAC_DINH. |
| DA_THUC_HIEN | Có căn cứ xác nhận hành động tiền đã xảy ra. Hoàn tiền khắc phục là hành động riêng có mã riêng. Bản ghi nhận tiền ban đầu vẫn giữ trạng thái này. |
| CHUA_XAC_DINH | Có khả năng tiền đã giao nhận và chưa có xác nhận đủ tin cậy. Chỉ chuyển khi có căn cứ. Tạm dừng lặp thao tác tiền. |
| THAT_BAI | Lần thực hiện thất bại và đã xác minh không có tiền giao nhận. Lỗi kết nối hoặc mất phản hồi đơn thuần chưa đủ để gán trạng thái này. |

| TrangThaiNghiepVu | Tổ hợp và bước tiếp theo dự kiến |
| --- | --- |
| CHUA_XU_LY | Sau khởi tạo. Tiền có thể chưa thực hiện hoặc đã nhận và đang chờ bước ghi nghiệp vụ. |
| DANG_XU_LY | Một người xử lý yêu cầu. Với nghiệp vụ có tiền, xác minh kết quả tiền trước khi ghi hoàn tất. Mất phản hồi hoặc hết thời hạn xử lý phải kiểm tra trạng thái đã commit. |
| HOAN_TAT | Kiểm chứng giao dịch nghiệp vụ đã commit và các cập nhật liên quan đã thực hiện. Với hành động có tiền, kết quả tiền phải được xác minh. |
| CHO_DOI_SOAT | Tiền chưa xác định, commit chưa xác định, hoặc tiền đã giao nhận mà nghiệp vụ chưa hoàn tất. Không thử lại động tác tiền trong lúc chờ. |
| DA_GIAI_QUYET | Hồ sơ có kết quả và căn cứ đóng. Có thể nghiệp vụ đã hoàn tất, đã hoàn tiền khắc phục, hoặc xác nhận chưa có giao nhận tiền. Trạng thái chứng từ vẫn xem riêng. |

Đây là các tổ hợp để sinh viên rà soát, còn thiếu quy tắc chuyển đầy đủ và cách lưu kết quả commit xác minh được nếu một trường TrangThaiNghiepVu đang gánh cả hai mục đích. KetQuaXuLy cần phân biệt **hoàn tất nghiệp vụ còn thiếu**, **hoàn tiền khắc phục đã xác minh**, **xác nhận chưa phát sinh giao dịch tiền** và **chờ xác minh thêm**. Kết quả chờ là kết quả tạm thời và giữ hồ sơ mở. Hoàn tiền khắc phục chưa xác minh cũng giữ hồ sơ mở.

## Luồng xử lý và bằng chứng

1. **Khởi tạo.** Kiểm tra quyền, chứng từ, số tiền dự kiến. Cấp mã ổn định trước giao nhận tiền và lưu yêu cầu bằng giao dịch riêng khi PostgreSQL hoạt động. Nếu không lưu được yêu cầu ban đầu, tạm dừng tiền mới. Hóa đơn 0 đồng đi theo luồng xác nhận nghiệp vụ của UC-23.
2. **Ghi giao nhận tiền.** Dùng cùng mã để ghi số tiền thực, thời điểm, phương thức, tác nhân và bằng chứng. Commit riêng để chứng cứ đã ghi tồn tại qua rollback nghiệp vụ. Bản ghi khởi tạo chỉ chứng minh ý định. Có khoảng trống giữa lúc tiền thực đã giao và lúc ghi nhận được commit, kể cả khi đã cấp mã.
3. **Hoàn tất nghiệp vụ.** Kiểm tra lại điều kiện, gồm tồn có thể bán, điểm và trạng thái chứng từ. Ghi các hiệu ứng nghiệp vụ trong cùng giao dịch. Phối hợp quyền xử lý một yêu cầu và kiểm soát cạnh tranh ở chứng từ, tồn và điểm để hai người hay hai mã khác nhau không hoàn tất lặp.
4. **Mất phản hồi hoặc lỗi.** Đọc trạng thái đã commit theo mã yêu cầu, chứng từ và các hiệu ứng liên quan ngay khi có thể. Nếu đã commit, trả kết quả đã có. Nếu xác minh rollback nhưng tiền đã giao, chỉ thử lại phần nghiệp vụ đủ điều kiện. Nếu bán không thể hoàn tất, hoàn lại tiền theo BR-28 bằng hành động riêng và xác minh kết quả. Nếu một trong hai kết quả chưa rõ, giữ chờ đối soát.
5. **PostgreSQL ngừng hoàn toàn.** Tạm dừng giao nhận tiền mới. Với giao dịch đã xảy ra hoặc chưa rõ, giữ phiếu giấy hoặc tệp cục bộ có cùng mã, số tiền, phương thức, thời điểm, người giao nhận và tình trạng đã xác minh hay chưa. Khi phục hồi, kiểm tra trạng thái cũ và mã đã nhập, quản lý xác minh trước khi cho xử lý tiếp. Nếu thông tin mâu thuẫn hoặc bản gốc thất lạc, giữ hồ sơ mở.
6. **Bảo vệ bằng chứng ngoài CSDL.** Dùng quyển phiếu đánh số và giữ bản gốc có kiểm soát, hoặc tệp giới hạn quyền ghi và truy cập. Ghi người lập, người bàn giao và người nhập lại. Giữ bản sao được bảo vệ theo quy trình đã thống nhất. Nếu nhập lại cùng mã và nội dung, dùng bản đã có. Nếu cùng mã khác nội dung hoặc khác mã nhưng nghi cùng giao dịch, giữ hai dấu vết để xác minh. Không lưu mật khẩu, token hay thông tin tài chính không cần thiết. Cần xác nhận cách cấp mã duy nhất khi mất kết nối, thời hạn giữ và người chịu trách nhiệm. Phương án chỉ phục vụ lưu bằng chứng sự cố, ngoài phạm vi bán hàng offline và kết nối ngân hàng thật.

## Phân quyền

| Vai trò | Căn cứ hiện có và phần đề xuất cần xác nhận |
| --- | --- |
| Nhân viên bán hàng (ACT-05) | Lập, thanh toán và xử lý trả hàng thông thường trong phạm vi theo PER-02, PER-07, PER-12. Quyền tạo hồ sơ sự cố và nhập bằng chứng với mã cũ là chi tiết cần rà soát. |
| Quản lý chi nhánh (ACT-03) | Phạm vi chi nhánh và ngoại lệ trả hàng theo PER-05, PER-12. Quyền duyệt đối soát nhận tiền, hoàn tiền khắc phục, đồng bộ bằng chứng ngoài CSDL và cần người xác minh khác người thực hiện là đề xuất. |
| Quản lý chuỗi (ACT-02) | Phạm vi xem nghiệp vụ toàn chuỗi theo PER-04. Quyền xem hồ sơ mới và mức truy cập bằng chứng cần xác nhận, kể cả giới hạn lịch sử hóa đơn theo PER-13. |
| Quản trị hệ thống (ACT-01) | Xử lý kỹ thuật trong phạm vi vai trò. PER-03 quy định quản trị tài khoản. Đề xuất tách xử lý kỹ thuật khỏi xác nhận tiền và quyết định đóng hồ sơ. |
| Áp dụng chung | Kiểm tra quyền tại Backend theo PER-14 và audit thao tác quan trọng theo PER-15. Khi thiếu FK chứng từ, cần xác minh chi nhánh bằng nguồn tin cậy trước khi cấp quyền thao tác. Cách xác minh chi nhánh và quyền trên tệp hoặc phiếu ngoài CSDL còn mở. |

Căn cứ phân quyền hiện hành và vai trò tác nhân. [Ma trận PER](../requirements/12-permission-matrix.md#L42) · [Actor](../requirements/05-actors.md).

Ở UC-23, ACT-05 được thực hiện, ACT-02 và ACT-03 chỉ xem. Ở UC-25, ACT-05 và ACT-03 được thực hiện theo phạm vi thông thường và ngoại lệ, còn ACT-02 chỉ xem. ACT-01 và ACT-04 không được cấp quyền ở hai dòng này. Vì vậy quyền quản lý chi nhánh xác minh và chốt đối soát sự cố bán hàng cần được xác nhận riêng. [UC-23 và UC-25 trong ma trận](../requirements/12-permission-matrix.md#L31).

## Mười hai kịch bản rà soát thiết kế

Các trạng thái dưới đây mô tả thời điểm cần can thiệp và kết quả sau xử lý. Đây là phân tích trên tài liệu, chưa chạy các ca kiểm thử.

| # | Điều kiện ban đầu | Sự cố | Dữ liệu cần lưu | Trạng thái tiền | Trạng thái nghiệp vụ | Hướng xử lý | Kết quả mong đợi | Rủi ro còn lại |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Hóa đơn hợp lệ, thực trả dương và đủ tồn | Luồng bình thường | Mã, hóa đơn, nhân viên, số, phương thức, giờ và bằng chứng nhận tiền | DA_THUC_HIEN | DANG_XU_LY → HOAN_TAT | Ghi bằng chứng riêng rồi xác nhận hóa đơn, tồn và điểm trong giao dịch nghiệp vụ | Một lần nhận tiền và một lần hoàn tất | Tiền đã nhận nhưng tiến trình dừng trước ghi bằng chứng |
| 2 | Tiền đã nhận, có bằng chứng | Giao dịch bán rollback | Kết quả tiền, mã yêu cầu và căn cứ rollback | DA_THUC_HIEN | CHO_DOI_SOAT → HOAN_TAT nếu đủ điều kiện | Xác minh không có commit, chỉ thử lại phần nghiệp vụ | Không thu lần hai, tồn và điểm cập nhật đúng một lần | Bằng chứng chưa commit hoặc mã trỏ nhầm hóa đơn |
| 3 | Yêu cầu trả hợp lệ, đã hoàn tiền | Giao dịch trả rollback | Mã hoàn, hóa đơn, phiếu nếu có, tiền, giờ, người, bằng chứng và trạng thái commit | DA_THUC_HIEN | CHO_DOI_SOAT → HOAN_TAT nếu đủ điều kiện | Xác minh hoàn tiền và trạng thái cũ, tiếp tục phần trả hàng còn thiếu | Không hoàn trùng, nhập lại và điểm đúng một lần | Phiếu chưa commit hoặc điều kiện điểm thay đổi trước khi thử lại |
| 4 | Đã nhận tiền trước lúc mất kết nối | PostgreSQL ngừng hoàn toàn | Phiếu hoặc tệp ngoài CSDL có mã, số, phương thức, giờ, tác nhân và dấu vết nhận tiền | DA_THUC_HIEN nếu có căn cứ, nếu chưa thì CHUA_XAC_DINH | CHO_DOI_SOAT | Dừng tiền mới, xác minh và kiểm tra hóa đơn đã commit khi hệ thống phục hồi | Tiếp tục hoặc hoàn theo BR-28 trên cùng hồ sơ | Phiếu mất hoặc ứng dụng chưa báo kết quả commit |
| 5 | Đã hoàn tiền trước lúc mất kết nối | PostgreSQL ngừng hoàn toàn | Mã hoàn, hóa đơn gốc, phiếu nếu có, số, phương thức, giờ, tác nhân và chứng cứ ngoài | DA_THUC_HIEN nếu có căn cứ, nếu chưa thì CHUA_XAC_DINH | CHO_DOI_SOAT | Dừng thao tác hoàn lại, xác minh bằng chứng rồi so với dữ liệu đã commit | Khi đủ điều kiện chỉ hoàn tất phần còn thiếu | Bằng chứng ngoài CSDL khó gắn với chứng từ chưa commit |
| 6 | Đã cấp mã và bắt đầu giao nhận | Chưa biết tiền có thực sự đổi tay | Mã, dữ liệu dự kiến, thời điểm báo sự cố và bằng chứng hiện có | CHUA_XAC_DINH | CHO_DOI_SOAT | Xác minh tiền và nghiệp vụ riêng, giữ chờ nếu thiếu bằng chứng | Không tự thu hoặc hoàn lại | Kết quả có thể tiếp tục không xác định |
| 7 | PostgreSQL đã commit | Ứng dụng mất kết nối trước phản hồi | Mã, mã chứng từ, trạng thái hoàn tất và tham chiếu hiệu ứng | Giữ trạng thái tiền đã xác minh | HOAN_TAT sau khi kiểm chứng commit | Đọc kết quả bền vững và trả trạng thái đã có | Tồn, tiền và điểm không bị lặp | Không có liên kết đủ chính xác để tìm commit |
| 8 | Nhân viên đã gửi yêu cầu | Gửi lại cùng yêu cầu | Mã ổn định, nội dung ban đầu, kết quả nếu có | Giữ trạng thái hiện tại | Giữ trạng thái hiện tại | So khớp mã và nội dung, trả kết quả hoặc chờ; lệch nội dung thì xác minh | Một yêu cầu nghiệp vụ được nhận diện xuyên lần gửi | Máy khách cấp mã mới hoặc cùng mã bị dùng cho nội dung khác |
| 9 | Một hồ sơ chờ đang mở | Hai nhân viên cùng xử lý | Mã, người xử lý, thời điểm, dấu vết chuyển trạng thái và kết quả cuối | Giữ trạng thái đã xác minh | CHO_DOI_SOAT → DANG_XU_LY cho một người | Bảo đảm chỉ một người có quyền chốt lúc đó, người còn lại đọc kết quả và kiểm tra quyền | Một quyết định, một tập hiệu ứng | Người đang xử lý mất kết nối khi tiền chưa rõ kết quả |
| 10 | Đã nhận tiền | Không còn đủ tồn để hoàn tất bán | Bằng chứng nhận, lý do không thể bán, mã và bằng chứng hoàn khắc phục | Nhận DA_THUC_HIEN, hoàn theo hồ sơ riêng | CHO_DOI_SOAT → DA_GIAI_QUYET sau xác minh hoàn | Kiểm tra hóa đơn chưa commit và thực hiện hoàn tiền riêng theo BR-28 | Hóa đơn không hoàn tất, tồn và điểm không đổi, tiền hoàn một lần | Hoàn tiền rồi mất dấu kết quả hoặc tồn đổi trong lúc đối chiếu |
| 11 | Bằng chứng ngoài CSDL đã đồng bộ | Nhập lại cùng bằng chứng | Mã gốc, thông tin đối chiếu nội dung, người và giờ nhập | Giữ trạng thái hiện tại | Giữ trạng thái hiện tại | Trùng mã và nội dung thì dùng bản cũ, khác nội dung thì chuyển xác minh | Không phát sinh bản xử lý thứ hai hoặc ghi đè chứng cứ | Cùng giao dịch bị ghi dưới hai mã giấy hoặc tệp |
| 12 | Bán lỗi sau nhận tiền, xác minh chưa commit và không thể hoàn tất | Cần hoàn tiền khắc phục, không có phiếu trả | Mã hoàn riêng, liên kết lần nhận gốc và hóa đơn, số, giờ, phương thức, người và căn cứ | DA_THUC_HIEN khi xác minh được hoàn | DA_GIAI_QUYET khi hoàn đã xác minh | Đối chiếu lần nhận rồi lưu hành động hoàn theo loại khắc phục. MaPhieuTra để trống | Hồ sơ được đóng, hóa đơn vẫn chưa hoàn tất | FK hóa đơn chưa có đích hoặc nhiều lần hoàn cùng trỏ một lần nhận |

## Quyết định sinh viên cần thực hiện

1. Chứng từ nào có định danh đã commit trước giao nhận tiền? Nếu chưa có, dùng mã nào để giữ và đối chiếu bằng chứng rồi gắn FK sau?
2. Một mã đại diện cho yêu cầu, lần giao nhận tiền hay cả hai? Cách nào nhận diện cùng hành động dưới hai mã và liên kết lần hoàn khắc phục với lần nhận gốc?
3. Tìm bằng chứng commit và điều phối hai người cùng xử lý bằng thông tin nào? Điều gì chứng minh tồn và điểm đã được cập nhật cho đúng chứng từ?
4. Bằng chứng nào đủ xác nhận đã hoặc chưa giao tiền? Ai có quyền xác minh, nhập lại hoặc đóng hồ sơ? Phạm vi chi nhánh lấy từ đâu khi chứng từ chưa tồn tại?
5. Nếu tiến trình dừng sau giao tiền nhưng trước lúc lưu, giấy hoặc tệp nào còn truy được? Ai chịu trách nhiệm bảo quản, đối chiếu bản trùng và xử lý bản mâu thuẫn?

Phương án phù hợp với hướng xử lý DEC-52 nếu chứng minh được bằng chứng độc lập ở thời điểm cần thiết, nối được với trạng thái đã commit, quy định rõ ngoại lệ chưa xác định và chặn được xử lý trùng. Hiện các điểm này còn mở. Mười hai kịch bản nêu kết quả kỳ vọng để sinh viên kiểm tra sau khi chốt thiết kế.
