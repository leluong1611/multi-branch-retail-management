> Bản trích đối chiếu trước e21b47f. Với ERD, Use Case, Q04 và rubric, dùng kết luận tại [hồ sơ K75](README.md).

# 08 · Đối chiếu SRS v1.0, đề xuất Core và hệ thống

[SRS v1.0](../../requirements/SRS-v1.0.md) ghi chờ review. [08](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/08-use-case-list.md) ghi DEC-22 chốt danh sách 30 UC và [10](../../requirements/10-business-rules.md) ghi DEC-29–36 chốt BR. Phân biệt trạng thái của từng tài liệu. Các tệp [16](../../requirements/16-core-scope-proposal.md), [17](../../requirements/17-core-business-rules-proposal.md), [18](../../requirements/18-core-data-review.md), [19](../../requirements/19-core-permission-matrix.md) và [20](https://github.com/leluong1611/multi-branch-retail-management/blob/12348b8249ba57fa175d4cc8ff955920528b8dd7/docs/requirements/20-core-use-case-specifications.md) đều là đề xuất, không tự thay thế SRS.

## 30 UC nguồn

24 UC có ánh xạ sang 18 CORE theo tài liệu 16, hai chuyển thành yêu cầu kỹ thuật và bốn ngoài Core. “Có ánh xạ” không chứng minh mọi nhánh ngoại lệ đã đạt. ACT và FR theo 08, mô tả chênh lệch theo đối chiếu 01–05 và mã ở bảng tiếp theo.

| UC | Tên gốc | ACT | FR | Đích dự thảo | Thực trạng hoặc khác biệt |
| --- | --- | --- | --- | --- | --- |
| UC-01 | Đăng nhập | Tất cả | FR-33 | CORE-01 | Giữ xác thực |
| UC-02 | Đăng xuất | Tất cả | FR-33 | CORE-02 | Giữ đăng xuất |
| UC-03 | Quản lý tài khoản | ACT-01 | FR-34 | CORE-03 | Gộp với gán vai trò |
| UC-04 | Phân quyền người dùng | ACT-01 | FR-34, FR-35 | CORE-03 | Gán vai trò cố định, không quản trị ma trận QUYEN_HAN |
| UC-05 | Tra cứu nhật ký hệ thống | ACT-01 | FR-35 | Kỹ thuật | Audit kỹ thuật, chưa chứng minh tra cứu toàn bộ theo UC |
| UC-06 | Sao lưu và phục hồi CSDL | ACT-01 | FR-36 | Kỹ thuật | Có minh chứng phục hồi riêng, không có màn hình riêng |
| UC-07 | Quản lý chi nhánh | ACT-02 | FR-01, FR-02 | CORE-04 | Tạo cùng kho |
| UC-08 | Quản lý danh mục hàng hóa | ACT-02 | FR-03 | CORE-05 | Giữ phân cấp và kiểm soát chu trình |
| UC-09 | Quản lý hàng hóa | ACT-02 | FR-04 | CORE-06 | Còn cờ HSD nhưng không có LO_HANG |
| UC-10 | Cập nhật giá bán | ACT-02 | FR-05 | CORE-06 | Giá chung và temporal, phân biệt giá bán đã lưu |
| UC-11 | Quản lý nhà cung cấp | ACT-02, ACT-03 | FR-10 | CORE-07 | Giữ dữ liệu nhà cung cấp |
| UC-12 | Tra cứu tồn kho | ACT-02, ACT-03, ACT-04 | FR-06, FR-07 | CORE-08 | Tồn theo kho–hàng, không theo lô |
| UC-13 | Thiết lập mức tồn tối thiểu | ACT-02, ACT-03 | FR-08 | Ngoài Core | Không có DINH_MUC_TON_KHO |
| UC-14 | Kiểm tra cảnh báo tồn kho và hạn sử dụng | ACT-02, ACT-03, ACT-04 | FR-08, FR-09 | Ngoài Core | Không có đầy đủ cảnh báo theo ngưỡng và hạn dùng |
| UC-15 | Nhập kho | ACT-04 | FR-11, FR-12 | CORE-09 | Không ghi lô, hạn dùng |
| UC-16 | Xuất kho | ACT-04 | FR-14, FR-15 | CORE-10 | Không phân bổ FEFO/FIFO |
| UC-17 | Tra cứu lịch sử nhập, xuất kho | ACT-02, ACT-03, ACT-04 | FR-13, FR-16 | CORE-08 | Sổ tham chiếu dòng trực tiếp |
| UC-18 | Lập phiếu chuyển kho | ACT-04 | FR-17 | CORE-11 | Không chuyển theo lô |
| UC-19 | Xác nhận xuất chuyển | ACT-04 | FR-18 | CORE-12 | Trừ nguồn lúc xác nhận xuất |
| UC-20 | Xác nhận nhận hàng | ACT-04 | FR-19 | CORE-13 | Tăng đích khi xác nhận nhận |
| UC-21 | Theo dõi và xử lý sai lệch chuyển kho | ACT-03, ACT-04 | FR-20 | CORE-13 | Gộp xử lý chênh lệch, không có lịch sử nhiều lần kiểm đếm |
| UC-22 | Lập hóa đơn bán hàng | ACT-05 | FR-21 | CORE-14 | Không phân bổ lô và không dùng điểm giảm giá |
| UC-23 | Thanh toán hóa đơn | ACT-05 | FR-22, FR-27 | CORE-14 | Thanh toán giả lập, không luồng đối soát bên ngoài |
| UC-24 | Tra cứu hóa đơn | ACT-02, ACT-03, ACT-05 | FR-23 | CORE-15 | Tra cứu chứng từ theo phạm vi |
| UC-25 | Trả hàng và hoàn tiền | ACT-05, ACT-03 | FR-24 | Ngoài Core | Không có phiếu trả, hoàn tiền, hoàn hoặc thu hồi điểm |
| UC-26 | Quản lý khách hàng thân thiết | ACT-05 | FR-25, FR-26 | CORE-16 | Hồ sơ khách chung toàn chuỗi |
| UC-27 | Sử dụng điểm thưởng | ACT-05 | FR-28 | Ngoài Core | Không có sử dụng điểm |
| UC-28 | Tra cứu điểm thưởng | ACT-02, ACT-03, ACT-05 | FR-29 | CORE-16 | Tra cứu tích điểm, chưa có tiêu điểm |
| UC-29 | Xem báo cáo bán hàng | ACT-02, ACT-03 | FR-30, FR-32 | CORE-17 | Không có chỉ tiêu trả hàng, hoàn tiền |
| UC-30 | Xem báo cáo kho hàng | ACT-02, ACT-03 | FR-31 | CORE-18 | Không có báo cáo theo lô, hạn dùng và ngưỡng cũ |

## 18 nghiệp vụ Core

Quyền theo thứ tự ACT-01 quản trị, ACT-02 quản lý chuỗi, ACT-03 quản lý chi nhánh, ACT-04 kho, ACT-05 bán hàng. 1 thực hiện, 2 xem, 0 không quyền theo **dự thảo** 19. Đọc giới hạn chi tiết trước khi thử. Mã nguồn chỉ là điểm vào, không phải kết quả kiểm thử từng ô. Số SQL tra trong 01.

| Mã | Tên theo 20 | Nguồn 16 | Ma trận 19 | Controller | Căn cứ bổ sung |
| --- | --- | --- | --- | --- | --- |
| CORE-01 | Đăng nhập | UC-01 | 1/1/1/1/1 | [AccountController.cs](../../../src/Retail.Web/Controllers/AccountController.cs) | 013, 018 · xác thực và phiên |
| CORE-02 | Đăng xuất | UC-02 | 1/1/1/1/1 | [AccountController.cs](../../../src/Retail.Web/Controllers/AccountController.cs) | Đăng xuất, hủy cookie |
| CORE-03 | Tài khoản và vai trò | UC-03, UC-04 | 1/0/0/0/0 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015, 019 · vai trò cố định và đổi mật khẩu |
| CORE-04 | Chi nhánh | UC-07 | 0/1/2/0/0 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015 · thêm kho cùng chi nhánh |
| CORE-05 | Danh mục | UC-08 | 0/1/2/2/2 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015 · kiểm tra chu trình |
| CORE-06 | Hàng hóa và giá | UC-09, UC-10 | 0/1/2/2/2 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015, 020, 008 · đổi giá và AS OF |
| CORE-07 | Nhà cung cấp | UC-11 | 0/1/1/2/0 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015 · phạm vi quản lý |
| CORE-08 | Tồn và lịch sử kho | UC-12, UC-17 | 0/1/1/1/2 | [InventoryController.cs](../../../src/Retail.Web/Controllers/InventoryController.cs) | 016 · tồn và sổ, không lô |
| CORE-09 | Nhập kho | UC-15 | 0/2/2/1/0 | [WarehouseController.cs](../../../src/Retail.Web/Controllers/WarehouseController.cs) | 003 · xác nhận nhập |
| CORE-10 | Xuất kho | UC-16 | 0/2/2/1/0 | [WarehouseController.cs](../../../src/Retail.Web/Controllers/WarehouseController.cs) | 004 · xác nhận xuất |
| CORE-11 | Lập phiếu chuyển | UC-18 | 0/2/2/1/0 | [TransfersController.cs](../../../src/Retail.Web/Controllers/TransfersController.cs) | 005, 018 · lập phiếu và dòng |
| CORE-12 | Xuất chuyển | UC-19 | 0/2/2/1/0 | [TransfersController.cs](../../../src/Retail.Web/Controllers/TransfersController.cs) | 005 · xuất chuyển |
| CORE-13 | Nhận hàng và sai lệch | UC-20, UC-21 (rút gọn) | 0/2/1/1/0 | [TransfersController.cs](../../../src/Retail.Web/Controllers/TransfersController.cs) | 005 · nhận, đếm và chốt sai lệch |
| CORE-14 | Lập và thanh toán hóa đơn | UC-22, UC-23 | 0/2/2/0/1 | [SalesController.cs](../../../src/Retail.Web/Controllers/SalesController.cs) | 006, 007 · tiền giả lập, cộng điểm |
| CORE-15 | Tra hóa đơn | UC-24 | 0/1/1/0/1 | [SalesController.cs](../../../src/Retail.Web/Controllers/SalesController.cs) | 014 · tra cứu dòng bán |
| CORE-16 | Khách hàng và điểm | UC-26, UC-28 | 0/1/1/0/1 | [MasterDataController.cs](../../../src/Retail.Web/Controllers/MasterDataController.cs) | 015 · khách và điểm, không tiêu điểm |
| CORE-17 | Báo cáo bán | UC-29 | 0/1/1/0/0 | [ReportsController.cs](../../../src/Retail.Web/Controllers/ReportsController.cs) | 008, 016, 017 · doanh thu và báo cáo |
| CORE-18 | Báo cáo kho | UC-30 | 0/1/1/0/0 | [InventoryController.cs](../../../src/Retail.Web/Controllers/InventoryController.cs) | 016, 017 · nhập xuất tồn và hàng đang chuyển |


Phải kiểm tra riêng lịch sử giá giới hạn ACT-02, ACT-05 chỉ xem tồn có thể bán qua luồng bán, ACT-04 tiếp nhận hàng còn ACT-03 xử lý sai lệch, ACT-05 không tự điều chỉnh điểm. InventoryController giới hạn VT02/03/04, không suy ra ACT-05 được xem cả sổ kho. Xem kiểm tra quyền (hồ sơ cũ, xem [ma trận](README.md)), [phân quyền SRS](../../requirements/12-permission-matrix.md) và [kiểm thử HTTP](../../../src/Retail.Web/tests/http-smoke.ps1).

## Khác biệt quy tắc và dữ liệu

- FR-06/07/11/12/14/15/17–20 và BR-07–12. Không có lô, hạn theo lô, phân bổ FEFO/FIFO hoặc truy vết từng lần nhận. DR-04 đề nghị bỏ cờ loại HSD có điều kiện, nhưng HANG_HOA vẫn có LoaiQuanLyHSD. Cần ghi nhận chênh lệch này ngay cả khi chấp thuận bỏ lô.
- FR-08/09 và UC-13/14. Hiển thị chỉ số tồn thấp không thay thế cấu hình định mức hoặc cảnh báo hết hạn. Xác nhận lại DBT-26–35 theo [kế hoạch](../../design/04-database-validation-plan.md).
- BR-18–23, DR-14–16, TC-21. Mã SQL xử lý thiếu/thừa có giới hạn nhận. Cần chốt ai chịu trách nhiệm phần vượt, ghi chứng cứ và có bắt buộc theo dõi từng lần kiểm đếm hay không.
- FR-22 và BR-26–28. Giả lập thanh toán tại chỗ, không có bảng DOI_SOAT_GIAO_DICH. Rollback SQL không hoàn tác một khoản tiền thật bên ngoài.
- FR-24/28, BR-30–40. Còn tích điểm, không tiêu điểm, trả hàng hoặc hoàn tiền. Các nội dung BR-32,34,36–40 chưa được thực hiện theo SRS. FR-30/31 giảm phạm vi chỉ tiêu báo cáo. Không tự hủy PER-12.
- FR-35/36. Có audit và khôi phục kỹ thuật. Quyền đọc nhật ký cho người vận hành và bằng chứng đủ luồng UC-05/06 cần xem riêng.
- NFR-10 và TN-10. Hồ sơ nền PostgreSQL khác công nghệ triển khai thực tế. NFR-08/09 nên đọc đo web (hồ sơ cũ, xem [ma trận](README.md)) đúng phạm vi, không thay bằng thời gian truy vấn.

### Theo dõi đủ DR-01 đến DR-24

Bảng này chép hướng xử lý đề xuất từ 18 để đối chiếu, không phải quyết định duyệt. So với [DR gốc](../../requirements/11-data-requirements.md) và [chênh ERD](02-entity-relationship-inventory.md).

| Nguồn | Đề xuất 18 | Nội dung cần kiểm tra |
| --- | --- | --- |
| DR-01,02 | Giữ | Chi nhánh và kho riêng |
| DR-03 | Giữ | Danh mục cha con, không chu trình |
| DR-04 | Sửa | Hàng hóa, đơn vị, giá chung, trạng thái, lịch sử giá temporal; bỏ loại quản lý hạn nếu được phép |
| DR-05 | Giữ | Nhà cung cấp |
| DR-06 | Đề xuất bỏ | Lô và hạn dùng, phụ thuộc hướng dẫn riêng |
| DR-07 | Sửa | Tồn theo kho và hàng hóa, không âm |
| DR-08 | Đề xuất bỏ | Ngưỡng cảnh báo |
| DR-09 | Sửa | Biến động tồn, chứng từ, thời gian, không cần truy lần nhập nếu bỏ lô |
| DR-10,11 | Giữ và sửa chi tiết | Phiếu nhập, hàng, lượng, giá nhập, người và thời điểm xác nhận |
| DR-12,13 | Giữ và sửa chi tiết | Phiếu xuất, lý do, hàng, lượng |
| DR-14,15 | Giữ và sửa chi tiết | Kho gửi nhận, trạng thái, người xác nhận, số gửi nhận |
| DR-16 | Đơn giản hóa có điều kiện | Sai lệch và bằng chứng xử lý; không bỏ kiểm soát |
| DR-17,18 | Sửa | Hóa đơn, đơn giá lúc mua, số lượng, tổng tiền; bỏ giảm điểm và phân bổ lô nếu được phép |
| DR-19 | Sửa | Thanh toán giả lập, một phương thức, thời điểm và trạng thái; không thu tiền thật ngoài giao dịch |
| DR-20,21 | Giữ và sửa | Khách hàng, số dư và lịch sử tích điểm, chống tích trùng |
| DR-22 | Đề xuất bỏ | Trả hàng và hoàn tiền |
| DR-23 | Giữ | Tài khoản, mật khẩu băm, vai trò, phạm vi chi nhánh |
| DR-24 | Giữ kỹ thuật | Nhật ký audit |

## Kiểm tra các tiêu chí SRS dễ bị bỏ sót

Căn cứ [07](../../requirements/07-non-functional-requirements.md), [14](../../requirements/14-acceptance-criteria.md), tổng hợp cũ (hồ sơ cũ, xem [ma trận](README.md)) và chứng cứ mới hơn ở [release](../../release-readiness/00-release-summary.md). Trạng thái ban đầu của báo cáo 18 không được dùng để phủ nhận ca Docker đã chạy sau đó.

| Mã | Nhận xét học thuật |
|---|---|
| TC-12,14–16,18–22,30 | Không đủ trường để tái dựng lô, thứ tự FIFO từng lần nhập, hạn 7 ngày hoặc từ chối hàng hết hạn. Cờ LoaiQuanLyHSD không giải quyết các ca này |
| TC-21 | Đề gốc nội bộ yêu cầu truy dòng và lô, gửi 30 nhận 28, thừa chưa hoàn tất. Fixture 3/2/4 kiểm cùng ý tưởng ở quy mô khác. CORE-13 cho đối chiếu về đúng lượng gửi. 005 từ chối số chốt vượt số gửi và khi đếm thừa buộc chốt đúng số gửi. Cần hỏi về chứng cứ xử lý vật lý phần dư |
| TC-23,25,27,29 | Không hỗ trợ thanh toán bằng 0 do giảm điểm, trả toàn bộ trong cửa sổ 72 giờ, đổi 50 điểm thành 5.000 đồng hoặc báo cáo trả hàng. Không dùng ca bán thường để đánh dấu các ca này PASS |
| NFR-01–03 | Kiểm kê constraint và [18 phép đối chiếu dữ liệu](../../../src/Retail.Web/docs/demo/03-demo-validation.md) có bằng chứng. NFR-02 còn trả hàng, NFR-03 còn cạnh tranh điểm ngoài bài tranh tồn. Không tổng quát hóa một ca đồng thời |
| NFR-04–07 | Có kiểm tra quyền và mật khẩu băm. Xem audit (hồ sơ cũ, xem [ma trận](README.md)). NFR-07 nhắc GRANT và REVOKE. 47 quyền hiện hành không chứng minh lịch sử thu hồi. Không cấp hoặc thu hồi để bổ sung bằng chứng |
| NFR-08/09 | Mục tiêu nội bộ tra cứu 2 giây, báo cáo 5 giây. Đo trên 5116 (hồ sơ cũ, xem [ma trận](README.md)) ghi trung vị tra HH001 343 ms, doanh thu 596 ms. Chưa bao quát mọi tra cứu, không dùng một mẫu cho toàn hệ thống |
| NFR-10/11 | Có 5 index, 3 so sánh plan. Cần làm rõ công cụ đo. Có thử xóa và phục hồi fixture riêng, phục hồi demo được kiểm tra riêng. Không nói đã xóa giao dịch trên demo |
| NFR-12/13 | UI (hồ sơ cũ, xem [ma trận](README.md)) và README có sẵn. Chưa thấy bằng chứng người độc lập tự cài theo README |
| NFR-14/15 | Docker clone sạch chạy qua Start-RetailCore.ps1 tạo cấu hình trước khi gọi Compose. Không khẳng định lệnh Compose trần hoạt động khi thiếu cấu hình. Có 28 ca container so với mốc nội bộ 15, cần chỉ rõ ca vi phạm trong tests/Retail.SqlTests/business-cases.sql |
