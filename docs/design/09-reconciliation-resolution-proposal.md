# Hoàn thiện phương án đối soát DEC-52

> Tài liệu Core hiện hành · [ERD Retail Core](Retail_Core_ERD_DBeaver.webp) · [Tổng hợp Use Case](Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf). Các tham chiếu tới commit 12348b8 lưu căn cứ của phiên bản trước.

Phương án 16A.2 tiến thêm một bước ở mức thiết kế. Mã yêu cầu được cấp trước khi giao nhận tiền, bằng chứng có thể được ghi khi chứng từ chưa tồn tại và khoản hoàn khắc phục có thể truy về lần nhận tiền gốc. Các điểm này cần được chứng minh bằng quy tắc nhận diện nghiệp vụ, bảo vệ bằng chứng và kiểm thử xử lý đồng thời trước khi đóng các vấn đề RV.

## Căn cứ và phạm vi

- DEC-52, DR-19 và BR-28 yêu cầu bằng chứng nhận hoặc hoàn tiền tồn tại độc lập với giao dịch nghiệp vụ bị hoàn tác. Khi CSDL mất kết nối hoàn toàn, phải có bằng chứng ngoài trước khi xử lý lại. Nếu đã nhận tiền và không thể hoàn tất bán, phải hoàn lại tiền. [SRS v1.0](../requirements/SRS-v1.0.md) · [DEC-52](../requirements/00-decisions.md#L65) · [DR-19](../requirements/11-data-requirements.md#L25) · [BR-28](../requirements/10-business-rules.md#L56).
- UC-23 hoàn tất hóa đơn, tồn và điểm cùng giao dịch CSDL. Hóa đơn 0 đồng xác nhận nghiệp vụ mà không giao nhận tiền hoặc phát sinh điểm mới. UC-25 hoàn lại tiền thực trả và thực hiện các cập nhật trả hàng theo quy định. Rollback dữ liệu không đảo ngược việc giao tiền đã xảy ra. Mất phản hồi cũng chưa xác định được giao dịch đã commit hay chưa. [BR-26 đến BR-28](../requirements/10-business-rules.md#L54) · [DR-22](../requirements/11-data-requirements.md#L28) · [UC-23](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L401) · [UC-25](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/09-use-case-specifications.md#L436) · [DBT-32 đến DBT-34](04-database-validation-plan.md#L38).
- Đối chiếu ERD hiện hành và các khoảng trống đã ghi ở nhiệm vụ 15 và 16A. THANH_TOAN ghi kết quả nghiệp vụ, nhật ký audit ghi thao tác, bằng chứng đối soát xác nhận tình trạng tiền thực. Audit cùng giao dịch có thể rollback cùng dữ liệu nghiệp vụ. [ERD](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/erd.drawio) · [Kiểm kê](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/05-erd-inventory.md) · [Rà soát](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md) · [Truy vết](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/07-erd-traceability-matrix.md) · [Báo cáo 16A](08-reconciliation-design-review.md).

## Phương án và 19 thuộc tính dự kiến

Ba mục đánh dấu **Mới** là phần bổ sung do sinh viên đưa ra trong 16A.2. Các khóa và quy tắc dưới đây vẫn là phương án cần xác nhận.

| # | Thuộc tính | Vai trò và nội dung cần kiểm tra |
| ---: | --- | --- |
| 1 | MaDoiSoat | PK dự kiến cho bản ghi. Giá trị nội bộ này có thể cùng tồn tại với mã yêu cầu bên ngoài nếu hai mã có mục đích riêng. |
| 2 | MaYeuCau | **Mới.** UUID dự kiến do ứng dụng cấp trước khi giao nhận tiền. UNIQUE cần đi cùng điều kiện có giá trị và giữ nguyên khi gửi lại. |
| 3 | MaHoaDon | FK tới HOA_DON, có thể NULL lúc chứng từ chưa tồn tại. Chỉ gắn khi xác minh đúng hóa đơn và chi nhánh. |
| 4 | MaPhieuTra | FK tới PHIEU_TRA_HANG, có thể NULL trước khi có chứng từ. Chốt thời điểm bắt buộc gắn đối với hoàn tiền trả hàng. |
| 5 | MaChiNhanh | **Mới.** FK tới CHI_NHANH. Có ích khi chưa có chứng từ để xác định phạm vi xử lý. Cần xác định nguồn tin cậy lúc ghi, rồi đối chiếu khi gắn chứng từ và lần nhận gốc. |
| 6 | MaNhanVien | FK dự kiến tới TAI_KHOAN.MaNhanVien, ghi người giao nhận tiền. Cần phân biệt người thực hiện với người nhập lại JSON. |
| 7 | MaQuanLyXacMinh | FK dự kiến tới TAI_KHOAN.MaNhanVien, có thể NULL trước xác minh. Khi xác minh, kiểm tra vai trò và phạm vi thực tế. |
| 8 | LoaiGiaoDich | Phân biệt nhận tiền bán hàng, hoàn tiền trả hàng và hoàn tiền khắc phục. Chi phối các liên kết cần có. |
| 9 | SoTienGiaoDich | Chưa rõ là số dự kiến hay đã xác nhận. Cần giữ được bằng chứng của cả hai giá trị nếu lệch. |
| 10 | PhuongThucThanhToan | Ghi phương thức liên quan đến hành động tiền. Cần phân biệt phương thức định dùng và phương thức đã xác minh nếu khác. |
| 11 | ThoiGianThucHien | Giờ giao nhận thực tế khi có căn cứ. Có thể chưa biết lúc tạo hoặc lúc kết quả chưa xác định. |
| 12 | TrangThaiTien | Kết quả của từng hành động tiền. Tiền đã nhận vẫn là DA_THUC_HIEN kể cả khi sau đó hoàn bằng một hành động riêng. |
| 13 | TrangThaiNghiepVu | Tiến độ xử lý đối soát. Cần xem riêng trạng thái commit của chứng từ. DA_GIAI_QUYET có thể kết thúc bằng hoàn khắc phục. |
| 14 | BangChungDoiSoat | Bằng chứng hoặc tham chiếu có thể kiểm chứng. Cần chốt cách giữ mã chứng từ dự kiến có cấu trúc, loại bằng chứng, phiên bản và vị trí bản gốc. |
| 15 | ThoiGianXacMinh | Có thể NULL trước khi xác minh. Cần nhất quán với người xác minh và lịch sử xác minh lại. |
| 16 | KetQuaXuLy | Phân biệt nghiệp vụ hoàn tất, đã hoàn khắc phục, xác nhận chưa có giao nhận và còn chờ xác minh. |
| 17 | ThoiGianKhoiTao | Mốc kỹ thuật đề xuất từ 16A, ghi lúc cấp mã hoặc tạo hồ sơ. |
| 18 | ThoiGianCapNhat | Mốc kỹ thuật đề xuất từ 16A, ghi lần đổi gần nhất. Lịch sử sự kiện cần có dấu vết riêng. |
| 19 | MaDoiSoatGoc | **Mới.** FK tự tham chiếu, có thể NULL. Dùng truy khoản hoàn khắc phục về bản ghi nhận tiền ban đầu. |

## Nhận diện, quan hệ và điều kiện liên kết

- **Ba cấp nhận diện.** MaDoiSoat nhận diện bản ghi. MaYeuCau nhận diện một yêu cầu logic qua các lần gửi lại. Từng lần giao nhận tiền cần dấu vết riêng, gồm giao dịch nhận, hoàn trả hàng hoặc hoàn khắc phục. Nếu một yêu cầu có thể phát sinh nhiều lần thử thực sự, phương án 19 thuộc tính chưa xác định từng lần đó rõ ràng. Cần chốt mỗi hồ sơ đại diện một hành động hay nhiều lần thử và cách liên kết mã trên chứng từ thực tế. Việc cấp UUID mới chỉ vì mất phản hồi làm đứt liên kết.
- **Chứng từ có thể đến sau.** Hồ sơ đối soát có 0..1 hóa đơn và 0..1 phiếu trả khi chưa liên kết. Mỗi chứng từ có thể liên quan 0..N hồ sơ. Bằng chứng đã commit riêng phải tồn tại cả khi chứng từ rollback. Lưu định danh hoặc dấu vết nhận diện chứng từ dự kiến trong bằng chứng trước khi gắn FK. Khi chỉ có UUID yêu cầu, cần chỉ rõ căn cứ tìm được chứng từ tương ứng. Nếu nhiều chứng từ cùng khớp, giữ chờ để xác minh. FK tới chi nhánh và tài khoản cũng cần kiểm tra đích đã tồn tại khi nhập từ ngoài.
- **Nhất quán và dư thừa.** Nếu gắn phiếu trả, hóa đơn phải trùng PHIEU_TRA_HANG.MaHoaDonGoc. Chi nhánh phải khớp hóa đơn, phiếu trả theo phạm vi nghiệp vụ và giao dịch gốc nếu có. MaHoaDon có thể suy từ phiếu trả, MaChiNhanh có thể suy từ hóa đơn sau khi gắn FK. Cân nhắc mục đích lưu trước và giá trị cần giữ ở thời điểm giao dịch. FK riêng xác nhận từng đích tồn tại, chưa xác nhận các mã thuộc cùng hồ sơ.
- **Liên kết THANH_TOAN.** Một lần thanh toán nghiệp vụ có thể chưa tồn tại vì rollback hoặc xuất hiện sau đối soát. Cần định nghĩa cách đối chiếu kết quả đã commit theo mã và nội dung nghiệp vụ, nhất là khi một hóa đơn có nhiều lần thử. Chưa chốt đích FK và lực lượng giữa THANH_TOAN và DOI_SOAT_GIAO_DICH.
- **Hoàn khắc phục.** MaDoiSoatGoc phải trỏ đến lần **nhận tiền bán hàng** đã được xác minh, cùng chi nhánh và cùng hóa đơn hoặc dấu vết hóa đơn dự kiến. Không cho tự trỏ hoặc dùng một khoản hoàn làm giao dịch gốc. Kiểm tra số thực nhận và các khoản đã hoàn hoặc đang chờ, đồng thời xác minh nghiệp vụ bán chưa hoàn tất và không thể hoàn tất. MaPhieuTra để NULL vì đây là khắc phục sự cố bán. Hoàn theo UC-25 vẫn cần nhận diện phiếu trả hợp lệ và tiền thực trả. Cần chốt cách phân biệt các loại hoàn cùng liên quan một khoản nhận để tránh hoàn quá số thực nhận.
- **Giới hạn nghiệp vụ.** Một lần thử thất bại đã xác minh không giao tiền có thể có lịch sử riêng. Một lần hoàn đang có kết quả chưa xác định phải khóa đường xử lý lặp ở mức nghiệp vụ cho tới khi làm rõ. Cần quy tắc loại trừ hai lần hoàn thành công cho cùng nghĩa vụ, kể cả khi nhập hai UUID khác nhau. UUID và UNIQUE chỉ nhận biết cùng chuỗi ký tự. Cần nhận diện xung đột theo loại, chứng từ hoặc giao dịch tiền gốc và tình trạng xử lý.

## Xử lý riêng RV-01, RV-02 và RV-03

| Mã và vấn đề ban đầu | Phương án 16A.2 | Mức đáp ứng thiết kế và rủi ro | Việc tiếp theo |
| --- | --- | --- | --- |
| [RV-01](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L39) · Có thể mất dấu nhận tiền sau rollback | Cấp MaYeuCau trước khi thu. Commit riêng yêu cầu và bằng chứng với FK chứng từ tùy chọn. Khi thử lại, tra tiền và commit bằng mã cũ. | Đáp ứng một phần. Bản khởi tạo chỉ ghi dự định. Mất điện sau nhận vẫn có thể thiếu bằng chứng. | 16B rà soát cạnh tranh khi hoàn tất bán và chống trừ tồn, ghi điểm lặp. Triển khai cần kiểm chứng bằng chứng bền vững và phục hồi sau mất phản hồi. |
| [RV-02](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L49) · Có thể mất dấu hoàn tiền sau rollback | Lưu sự kiện hoàn độc lập, phân biệt hoàn trả hàng với hoàn khắc phục. Dùng MaDoiSoatGoc cho hoàn khắc phục. Xác minh hoàn thực trước khi thử lại CSDL. | Đáp ứng một phần. FK phiếu trả có thể chưa gắn, và hai mã khác nhau vẫn có thể cùng định hoàn một khoản gốc. | 16B rà soát cạnh tranh khi hoàn tất trả và cập nhật tồn, điểm. Triển khai cần kiểm chứng giới hạn theo nghĩa vụ hoàn và cách tra lần hoàn đang chờ. |
| [RV-03](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L59) · Thiếu bằng chứng khi PostgreSQL ngừng hoàn toàn | Dừng tiền mới, giữ JSON có mã cùng chứng từ thực tế, xác minh rồi nhập lại và tra trạng thái cũ. | Có phương án ở mức thiết kế. Mất thiết bị, mất điện trước khi tệp được lưu bền vững hoặc chứng từ mâu thuẫn vẫn có thể khiến kết quả chưa rõ. | Triển khai kiểm chứng lưu bền vững, sao lưu và phục hồi, bảo vệ bản gốc, phát hiện nhập lặp và phân quyền xác minh. 16B xem cuộc đua giữa phục hồi và thao tác nghiệp vụ. |

Các phát hiện liên quan từ 16A gồm cạnh tranh và chống ghi lặp [RV-04](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L69), [RV-05](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L79), [RV-06](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L89), [RV-08](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L109), phương thức và lần thử [RV-22](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L249), người thực hiện và chi nhánh [RV-24](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L269), [RV-25](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L279), nguồn audit và bảo vệ dữ liệu [RV-28](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L309), [RV-29](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/design/06-erd-review.md#L319).

## Bằng chứng JSON và quy trình phục hồi

1. Trước khi giao nhận tiền, cấp mã và ghi yêu cầu nếu có thể. Ghi tối thiểu mã yêu cầu, chi nhánh, nhân viên, mã chứng từ dự kiến nếu có, loại, số tiền, phương thức, thời gian và trạng thái tiền thực. Ghi rõ giờ nào là giờ lập tệp, giờ nào là giờ giao tiền đã xác minh. Giữ chứng từ thực tế hoặc dấu vết tham chiếu. JSON khởi tạo chứng minh yêu cầu đã được ghi, chưa xác nhận tiền đã đổi tay.
2. Chọn lưu bền vững với xác nhận ghi xuống thiết bị, quyền đọc và ghi theo vai trò, cùng bản sao bảo vệ khi phù hợp. Giữ bản gốc và ghi bản bổ sung thay vì ghi đè. Có thể đối chiếu danh mục mã, phiên bản và dấu kiểm toàn vẹn được bảo vệ để nhận ra bản mất hoặc bị thay đổi. Dấu kiểm phát hiện thay đổi so với mốc tin cậy, không xác nhận giao nhận tiền. Cần cân nhắc tệp đang ghi dở, thiết bị hỏng và người có quyền sửa cả tệp lẫn danh mục.
3. Khi chưa rõ tiền, đặt CHUA_XAC_DINH, giữ chờ đối soát và đối chiếu với chứng từ thực tế hoặc xác nhận của người có thẩm quyền. Dừng giao dịch tiền mới khi PostgreSQL ngừng hoàn toàn. Khoảng giữa giao nhận và lưu bền vững vẫn có thể mất dữ liệu. Thông báo lỗi hoặc thiếu chứng cứ không đủ để kết luận tiền chưa giao.
4. Sau phục hồi, hạn chế người nhập, đọc lại trạng thái đã commit và đối chiếu mã, nội dung, chi nhánh và chứng từ rồi mới xử lý. Cùng mã, cùng nội dung thì dùng hồ sơ đã có. Cùng mã khác nội dung hoặc khác mã nhưng nghi cùng nghiệp vụ thì giữ dấu vết và chờ xác minh. Tệp phải còn truy xuất được đến khi đối soát hoàn tất. Cần chốt thời hạn lưu sau đóng, trách nhiệm bàn giao, phạm vi sao lưu và cách loại bỏ thông tin nhạy cảm không cần thiết.

## Chống xử lý trùng và thẩm quyền

- Khi thử lại, tra kết quả đã commit theo mã yêu cầu và dấu vết nghiệp vụ. Nếu chứng từ đã hoàn tất nhưng hồ sơ còn chờ, cập nhật kết quả đối soát có căn cứ và trả kết quả cũ. Nếu đã xác minh nghiệp vụ rollback và tiền đã giao, chỉ tiếp tục phần CSDL còn thiếu hoặc hoàn khắc phục khi đủ điều kiện. Khi một kết quả chưa chắc chắn, giữ chờ.
- Phối hợp giao dịch CSDL, kiểm tra trạng thái, khóa bản ghi và ràng buộc duy nhất theo nghiệp vụ. Nếu hai quản lý mở cùng hồ sơ hoặc mở hai hồ sơ khác mã cho cùng một nghĩa vụ, cần một quyết định được phép chốt và người còn lại đọc lại kết quả. Quy tắc còn phải bao quát gián đoạn sau lúc nhận quyền xử lý. Khóa trong CSDL bảo vệ cập nhật và chuyển trạng thái trong CSDL. Giao nhận tiền bên ngoài cần bằng chứng và xác minh riêng, kể cả sau khi khóa đã được giải phóng.
- Nhân viên bán hàng thực hiện UC-23 tại chi nhánh mình và xử lý trả hàng thông thường theo UC-25. Quản lý chi nhánh chỉ xem UC-23 và xử lý ngoại lệ UC-25 trong phạm vi. Quản lý chuỗi chỉ xem hai UC này theo phạm vi đã chốt. Quản trị hệ thống xử lý kỹ thuật, không có quyền thao tác hai UC. [UC-23 và UC-25 trong ma trận](../requirements/12-permission-matrix.md#L31) · [PER-02, PER-04, PER-05, PER-07, PER-12, PER-14 và PER-15](../requirements/12-permission-matrix.md#L43).

### Đề xuất thay đổi đặc tả để duyệt riêng

Cần mô tả quyền tạo hồ sơ sự cố, nhập lại bằng chứng và xem tiến độ cho nhân viên bán hàng, cùng quyền xác minh và quyết định xử lý của quản lý chi nhánh. Quyền quản lý chuỗi xem toàn chuỗi cần giới hạn mức chi tiết bằng chứng. Khi chứng từ chưa gắn FK, kiểm tra MaChiNhanh từ nguồn tin cậy trước khi cấp quyền. Làm rõ người thực hiện tiền, người nhập tệp và người duyệt có cần tách vai trò trong từng ca. Quyền kỹ thuật của quản trị viên tách khỏi xác nhận tiền. Đề xuất này chờ sinh viên xác nhận và rà soát ảnh hưởng tới UC-23, UC-25 và PER trước khi sửa tài liệu nguồn.

## Kịch bản thiết kế

Các bảng ghi kỳ vọng và rủi ro. Các ca chưa được chạy trên ứng dụng hoặc PostgreSQL.

### Đối chiếu 12 ca từ nhiệm vụ 16A

| Ca | Tình huống | Kỳ vọng theo phương án 16A.2 | Rủi ro còn lại |
| --- | --- | --- | --- |
| 01 | Nhận tiền và bán bình thường | Cấp mã trước, commit bằng chứng riêng, cập nhật hóa đơn, tồn, điểm một lần. | Khoảng trống sau nhận và trước ghi bền vững. |
| 02 | Nhận tiền rồi rollback | Bằng chứng còn theo UUID. Xác minh và chỉ chạy phần nghiệp vụ còn thiếu. | Thiếu mã nối hóa đơn dự kiến hoặc tiền chưa được xác nhận. |
| 03 | Hoàn tiền rồi rollback | Giữ bằng chứng hoàn độc lập, gắn phiếu trả khi có và chỉ xử lý phần trả còn thiếu. | Điều kiện điểm có thể thay đổi. Cần giữ dấu vết khoản hoàn đã thực hiện. |
| 04 | PostgreSQL dừng sau nhận tiền | Dừng tiền mới, giữ JSON và chứng từ nhận, tra commit khi phục hồi. | Tệp hoặc chứng từ nhận chưa được lưu. |
| 05 | PostgreSQL dừng sau hoàn tiền | Giữ mã của lần hoàn và bằng chứng ngoài, xác minh trước khi hoàn tất trả. | Phiếu chưa tồn tại hoặc thiếu căn cứ đã hoàn. |
| 06 | Chưa rõ tiền đã giao nhận | Giữ CHUA_XAC_DINH, không làm lại hành động tiền. | Có thể phải chờ do chứng cứ mâu thuẫn hoặc thiếu. |
| 07 | Commit thành công, ứng dụng mất phản hồi | Dùng UUID cũ, đọc kết quả đã commit rồi phản hồi. | Không tìm được commit nếu chưa có liên kết tin cậy. |
| 08 | Nhân viên gửi lại cùng yêu cầu | So nội dung theo mã cũ và dùng kết quả đã có hoặc giữ chờ. | Máy trạm cấp mã mới hoặc sửa nội dung trên cùng mã. |
| 09 | Hai nhân viên cùng xử lý | Chỉ người có quyền và giữ lượt xử lý được chốt. Người còn lại đọc lại trạng thái. | Tiền có thể đã giao ngoài CSDL trước tranh chấp quyền xử lý. |
| 10 | Đã thu tiền nhưng không đủ tồn | Kiểm tra chưa commit, xác minh không thể bán và tạo hành động hoàn riêng. | Trạng thái tồn thay đổi hoặc kết quả hoàn chưa rõ. |
| 11 | Nhập bằng chứng ngoài đã đồng bộ | Cùng mã, cùng nội dung thì dùng hồ sơ cũ. | Hai mã khác nhau có thể chỉ cùng chứng từ thực tế. |
| 12 | Hoàn khắc phục không có phiếu trả | Dùng MaDoiSoatGoc tới lần nhận, kiểm tra khoản tiền và lịch sử xử lý. | Giao dịch gốc chưa liên kết hóa đơn hoặc đã có khoản hoàn chờ. |

### Tám ca bổ sung

| Ca | Tình huống | Kỳ vọng | Rủi ro còn lại |
| --- | --- | --- | --- |
| A1 | Hóa đơn hoặc phiếu trả chưa tồn tại | Ghi và commit bằng chứng độc lập với FK chứng từ NULL. Khi xác minh được đích và chi nhánh thì gắn FK. | Không đủ thông tin để phân biệt hai chứng từ dự kiến. |
| A2 | Cùng nghiệp vụ, UUID khác | Kiểm tra dấu vết chứng từ, loại và hành động tiền gốc trước khi cho thao tác. Giữ chờ nếu nghi trùng. | Hai yêu cầu đồng thời được chấp nhận nếu thiếu kiểm soát ở mức nghiệp vụ. |
| A3 | Mất điện sau giao tiền, trước cập nhật bằng chứng | Khôi phục bản khởi tạo nếu còn, đối chiếu chứng từ thực tế và giữ CHUA_XAC_DINH khi thiếu bằng chứng. | Có thể không còn dấu vết chứng minh giao nhận thực tế. |
| A4 | Hoàn khắc phục không có phiếu trả | Cho phép MaPhieuTra NULL. Xác minh bản ghi nhận gốc, số tiền, chi nhánh, dấu vết hóa đơn và khoản hoàn đang chờ hoặc đã thực hiện. | Lần hoàn trước mất phản hồi, chưa thể xác minh. |
| A5 | Hai quản lý cùng xử lý một hồ sơ | Kiểm tra quyền và trạng thái khi giành lượt xử lý và trước khi chốt. Chỉ một kết quả có hiệu lực. | Quản lý đầu mất kết nối sau hành động ngoài CSDL. |
| A6 | JSON nhập lại nhiều lần | Các lần khớp mã và nội dung trả cùng hồ sơ. Bản chỉnh sửa hoặc mâu thuẫn được giữ để kiểm tra. | Bản sao đổi mã có thể né kiểm tra trùng UUID. |
| A7 | Quản lý chi nhánh khác cố xác minh | Từ chối chốt, ghi dấu vết truy cập cần thiết và giữ trạng thái hồ sơ. | Chi nhánh bị khai sai trong tệp khi chưa có FK chứng từ. |
| A8 | Nghiệp vụ đã commit, đối soát chưa cập nhật | Đọc chứng từ và hiệu ứng đã commit, cập nhật hồ sơ có căn cứ. Không lặp tiền, tồn hoặc điểm. | Truy vấn nhầm giao dịch hoặc nhầm bản ghi cùng hóa đơn nhưng khác lần thử. |

## Việc sinh viên cần xác nhận và chuyển tiếp 16B

- **Nhận diện.** Chốt một MaYeuCau bao trùm hành động nào, mã nào nhận diện từng lần giao tiền và trường hợp nào được phép tạo mã mới. Chốt dữ liệu nhận diện chứng từ dự kiến trước khi gắn FK.
- **Quan hệ.** Chốt điều kiện gắn chứng từ, đích thao tác thanh toán, liệu MaChiNhanh và MaHoaDon giữ vai trò dữ liệu lịch sử hay tham chiếu suy ra, và cách kiểm tra MaDoiSoatGoc hợp lệ.
- **Bằng chứng và quyền.** Chốt định dạng JSON, tiêu chí xác minh với chứng từ thực tế, cách ghi bền vững, xử lý bản trùng hoặc mất, thời hạn lưu và quyền xác minh theo chi nhánh. Làm rõ khi nào hồ sơ được đóng nếu nghiệp vụ không hoàn tất.
- **16B.** Rà soát thứ tự kiểm tra và khóa khi hai tác nhân đồng thời xử lý cùng chứng từ hoặc cùng tồn, đơn vị giao dịch cập nhật tồn và điểm, cách nhận biết hiệu ứng đã commit và cách phục hồi khi mất phản hồi. Ở giai đoạn triển khai, kiểm tra riêng mất điện khi ghi JSON, khôi phục bằng chứng, khả năng lấy lại kết quả commit và ca nhập lặp. Các mục RV vẫn mở.
