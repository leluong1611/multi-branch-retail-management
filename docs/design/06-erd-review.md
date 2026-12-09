# Rà soát ERD toàn hệ thống

Đối chiếu sáu trang ERD sơ bộ với [SRS v1.0](../requirements/SRS-v1.0.md), các tài liệu yêu cầu và hai chương báo cáo. Xem [kiểm kê](05-erd-inventory.md) và [ma trận truy vết](07-erd-traceability-matrix.md). Hồ sơ gốc của giảng viên chưa tìm thấy trong repository hoặc thư mục tệp đính kèm của nhiệm vụ, nên chưa đối chiếu được các tiêu chí riêng của giảng viên.

## Kết quả tổng hợp

- **P0** · 8 vấn đề
- **P1** · 24 vấn đề
- **P2** · 10 vấn đề
- **P3** · 3 vấn đề

P0 là nguy cơ sai lệch nghiêm trọng hoặc mâu thuẫn nghiệp vụ. P1 cần giải quyết trước SQL. P2 cần xem khi chuẩn hóa hoặc thiết kế vật lý. P3 liên quan trình bày hoặc tài liệu. Tất cả mục dưới đây đang mở.

## Kiểm tra kỹ thuật và giới hạn

XML hợp lệ và có sáu trang. Draw.io Desktop xuất được cả sáu trang ra SVG. Đã xem từng trang sau khi hiển thị bản xuất trong Edge.

| Trang | Kiểm tra trực quan |
| --- | --- |
| 1 · Dữ liệu nền | Các bảng và đường đệ quy đọc được. Không thấy chữ bị cắt hoặc đường nối che chữ. |
| 2 · Kho | Các tham chiếu liên trang đọc được. Dấu hỏi ở quan hệ chi tiết phân biệt phần cần chốt. Không thấy đường đè lên chữ. |
| 3 · Chuyển kho | Hai vai trò kho nguồn và kho đích nhận diện được. Không thấy chữ bị cắt hoặc đường nối che chữ. |
| 4 · Bán hàng | Đọc được nhãn tham chiếu nhân viên và khách hàng dự kiến. Không thấy chữ bị cắt hoặc đường nối che chữ. |
| 5 · Trả hàng | Đọc được đường nối và ghi chú. Đầu một vạch kèm dấu hỏi ở lịch sử điểm cần cách chú giải rõ hơn. |
| 6 · Tài khoản | Đọc được tham chiếu chi nhánh và bốn vùng thiết kế. Đầu một vạch kèm dấu hỏi ở nhật ký cần thống nhất với chú giải trang 5. |

Đây là kiểm tra mô hình và bản xuất. Các ca DBT trong kế hoạch chưa chạy.

## Các điểm cần giải quyết trước thiết kế quan hệ

- **Truy vết một đơn vị hàng.** Dòng nhập và lần nhận hiện cùng tham chiếu lô nhưng chưa nối với nhau. Phân bổ chuyển xác định lần nhận nguồn. Đường từ dòng chuyển tới lần nhận mới tại đích còn thiếu. Phân bổ bán liên kết lần nhận đã bán. Phân bổ trả dự kiến đối chiếu được phân bổ bán gốc qua FK ghép, nhưng chưa nối tới lần nhận mới do trả. Do đó hai lần nhận cùng lô có thể không phân biệt được nguồn chứng từ dọc toàn chuỗi.
- **DEC-52.** THANH_TOAN ghi nhận lần thử thuộc hóa đơn. NHAT_KY_HE_THONG ghi thao tác và có thể cùng bị hoàn tác. Bằng chứng đối soát độc lập cần truy được tiền nhận hoặc hoàn thật, mã, thời điểm, nhân viên, phương thức, trạng thái và xử lý ngay cả khi giao dịch nghiệp vụ đã rollback. Khi CSDL ngừng hoàn toàn, cần đối chiếu bằng chứng bên ngoài trước khi xử lý lại. Cần trả lời riêng cách chống thu hoặc hoàn trùng và cách chống cập nhật tồn hoặc điểm trùng.
- **Lực lượng và PostgreSQL 17.** FK bắt buộc có thể bảo đảm đích tồn tại. UNIQUE trên FK kho buộc tối đa một kho mỗi chi nhánh, còn yêu cầu mỗi chi nhánh phải có kho cần cơ chế bổ sung. FK ghép đối chiếu đúng cặp khóa nhưng không tự đảm bảo tổng lượng phân bổ, lực lượng theo trạng thái, thứ tự FIFO, hoặc tính nguyên tử khi nhiều thao tác đồng thời. Cần xác định lúc kiểm tra và đơn vị giao dịch cho từng bất biến.
- **Thực thể yếu và phân cấp.** DANH_MUC có nhánh đệ quy với danh mục cha tùy chọn. FK tự tham chiếu không loại được chu trình. LO_HANG phụ thuộc hàng hóa theo khóa ghép dự kiến. Các bảng phân bổ và quyền theo vai trò có khóa nhận dạng từ bảng cha. Cần xác nhận cách phân loại theo yêu cầu giảng viên khi có tài liệu gốc.
- **Phụ thuộc dữ liệu.** Kiểm tra tổng tiền với dòng hóa đơn, số điểm sử dụng với tiền giảm, tiền phải trả với tổng và giảm, số dư điểm với lịch sử, số lượng tồn với nhập/xuất, chênh lệch với lượng gửi/nhận, số lượng nhập lại ở hai mức và mã dòng hóa đơn gốc trong phân bổ trả. Xác định dữ liệu nào là giá trị lịch sử cần lưu, dữ liệu nào tính lại, nguồn nào có thẩm quyền khi hai giá trị lệch, và cơ chế phát hiện lệch.

## Danh mục vấn đề

### RV-01 · Bằng chứng nhận tiền sau hoàn tác

**P0 · Đang mở** · P4 THANH_TOAN

- Hiện trạng · Bản ghi nghiệp vụ có thể hoàn tác cùng hóa đơn.
- Nguyên nhân · Chưa có nơi hoặc mã đối soát độc lập.
- Hậu quả · Mất dấu tiền đã nhận, có thể thu lại.
- Câu hỏi cho sinh viên · Bằng chứng nào vẫn truy được khi giao dịch bán thất bại?
- Căn cứ · [DEC-52](../requirements/00-decisions.md#L65) [BR-28](../requirements/10-business-rules.md#L56) [DBT-32](04-database-validation-plan.md#L38).

### RV-02 · Bằng chứng hoàn tiền sau hoàn tác

**P0 · Đang mở** · P5 PHIEU_TRA_HANG

- Hiện trạng · Chỉ có số tiền hoàn và trạng thái nghiệp vụ.
- Nguyên nhân · Chưa có dấu vết độc lập cho lần hoàn tiền thực tế.
- Hậu quả · Có thể hoàn tiền hai lần.
- Câu hỏi cho sinh viên · Lần hoàn tiền thực tế được nhận diện và xác minh thế nào trước khi thử lại?
- Căn cứ · [DEC-52](../requirements/00-decisions.md#L65) [UC-25](../requirements/09-use-case-specifications.md#L436) [DBT-33](04-database-validation-plan.md#L39).

### RV-03 · Đối soát khi CSDL ngừng hoàn toàn

**P0 · Đang mở** · P4 P5

- Hiện trạng · Yêu cầu bằng chứng ngoài CSDL chỉ có trong ghi chú.
- Nguyên nhân · Chưa xác định kênh giữ và nhập lại bằng chứng.
- Hậu quả · Không thể đối chiếu an toàn khi phục hồi.
- Câu hỏi cho sinh viên · Nguồn bằng chứng bên ngoài giữ các trường nào và ai xác nhận?
- Căn cứ · [DEC-52](../requirements/00-decisions.md#L65) [DBT-34](04-database-validation-plan.md#L40).

### RV-04 · Cạnh tranh khi tiêu thụ cùng lần nhận

**P0 · Đang mở** · P2 TON_KHO, P3/P4 phân bổ

- Hiện trạng · Có số tồn và lượng phân bổ, quy tắc kiểm tra ghi bằng chữ.
- Nguyên nhân · Chưa có cơ chế đồng bộ giữa bán, xuất và chuyển kho.
- Hậu quả · Hai giao dịch có thể cùng dùng một lượng tồn.
- Câu hỏi cho sinh viên · Cả ba nghiệp vụ sẽ kiểm tra và cập nhật dưới cùng điều kiện cạnh tranh thế nào?
- Căn cứ · [BR-06](../requirements/10-business-rules.md#L19) [BR-24](../requirements/10-business-rules.md#L52) [NFR-03](../requirements/07-non-functional-requirements.md#L13) [DBT-23](04-database-validation-plan.md#L29).

### RV-05 · Hoàn tất bán và thu tiền đúng một lần

**P0 · Đang mở** · P4 HOA_DON, THANH_TOAN

- Hiện trạng · Một hóa đơn có thể có nhiều bản ghi thử; trạng thái và kết quả chưa kèm điều kiện duy nhất.
- Nguyên nhân · Chưa có nhận diện lần thử lại và trạng thái hoàn tất chuẩn.
- Hậu quả · Thu tiền, trừ tồn hoặc hoàn tất lặp.
- Câu hỏi cho sinh viên · Khóa sự kiện hoặc điều kiện trạng thái nào phân biệt thử lại với giao dịch mới?
- Căn cứ · [BR-27](../requirements/10-business-rules.md#L55) [BR-28](../requirements/10-business-rules.md#L56) [UC-23](../requirements/09-use-case-specifications.md#L401) [DBT-16](04-database-validation-plan.md#L22).

### RV-06 · Hoàn tất trả đúng một lần

**P0 · Đang mở** · P5 PHIEU_TRA_HANG

- Hiện trạng · 1:N dự kiến, ghi chú chỉ một phiếu hoàn tất.
- Nguyên nhân · FK 1:N không giới hạn số hàng cùng trạng thái hoàn tất.
- Hậu quả · Hoàn tiền, trả điểm hoặc nhập lại trùng.
- Câu hỏi cho sinh viên · Cho phép lưu bao nhiêu yêu cầu lỗi và kiểm soát một lần hoàn tất khi chạy đồng thời thế nào?
- Căn cứ · [BR-40](../requirements/10-business-rules.md#L78) [UC-25](../requirements/09-use-case-specifications.md#L436) [DBT-22](04-database-validation-plan.md#L28).

### RV-07 · Chuyển kho giảm và tăng tồn đúng một lần

**P0 · Đang mở** · P3 PHIEU_CHUYEN_KHO

- Hiện trạng · Có trạng thái và mốc xuất, nhận, ghi chú chống lặp.
- Nguyên nhân · Chưa chốt chuyển trạng thái và nhận diện cập nhật đã thực hiện.
- Hậu quả · Xác nhận lại làm lệch hai kho.
- Câu hỏi cho sinh viên · Bằng chứng nào chứng minh cùng phiếu đã giảm nguồn và tăng đích đúng một lần?
- Căn cứ · [BR-19](../requirements/10-business-rules.md#L42) [BR-20](../requirements/10-business-rules.md#L43) [BR-21](../requirements/10-business-rules.md#L44) [UC-20](../requirements/09-use-case-specifications.md#L343).

### RV-08 · Biến động điểm đúng một lần

**P0 · Đang mở** · P5 LICH_SU_DIEM, KHACH_HANG

- Hiện trạng · PK chỉ nhận diện bản ghi, số dư lưu riêng.
- Nguyên nhân · Chưa có định danh sự kiện theo loại và chứng từ, chưa có cơ chế khi thao tác đồng thời.
- Hậu quả · Điểm cộng, trừ hoặc thu hồi trùng, có thể sai số dư.
- Câu hỏi cho sinh viên · Điều gì bảo đảm số dư và lịch sử cùng đổi đúng một lần cho mỗi nghiệp vụ?
- Căn cứ · [BR-35](../requirements/10-business-rules.md#L68) [BR-39](../requirements/10-business-rules.md#L77) [DBT-16](04-database-validation-plan.md#L22).

### RV-09 · Nguồn lần nhận từ phiếu nhập

**P1 · Đang mở** · P2 CHI_TIET_PHIEU_NHAP, TON_KHO

- Hiện trạng · Cùng lô và có giờ xác nhận, thiếu tham chiếu lần nhận giữa hai khối.
- Nguyên nhân · Mã lô không nhận diện được lần nhập.
- Hậu quả · Không truy được lượng còn lại về phiếu nhập.
- Câu hỏi cho sinh viên · Một dòng nhập có thể tạo bao nhiêu lần nhận và lần nhận trỏ về đâu?
- Căn cứ · [DR-11](../requirements/11-data-requirements.md#L17) [DEC-49](../requirements/00-decisions.md#L62) [DBT-27](04-database-validation-plan.md#L33).

### RV-10 · Nguồn lần nhận tại kho đích

**P1 · Đang mở** · P2 TON_KHO, P3 CHI_TIET_CHUYEN_KHO

- Hiện trạng · Phân bổ hiện chỉ trỏ về lần nhận kho nguồn.
- Nguyên nhân · Chưa nối dòng chuyển đến lần nhận mới.
- Hậu quả · Đứt đường truy vết sau chuyển kho.
- Câu hỏi cho sinh viên · Dùng chứng từ nào để truy lần nhận mới về các lần nhận nguồn?
- Căn cứ · [BR-21](../requirements/10-business-rules.md#L44) [DEC-49](../requirements/00-decisions.md#L62) [DBT-28](04-database-validation-plan.md#L34).

### RV-11 · Nguồn lần nhận sau trả hàng

**P1 · Đang mở** · P2 TON_KHO, P5 PHAN_BO_TRA_HANG

- Hiện trạng · Tham chiếu lần nhận gốc thông qua phân bổ bán, chưa nối lần nhận mới.
- Nguyên nhân · Hai lần nhận có vai trò khác nhau chưa được nối.
- Hậu quả · Không truy được lượng nhập lại và thứ tự FIFO mới.
- Câu hỏi cho sinh viên · Sơ đồ chỉ ra lần nhận gốc và lần nhận mới ở đâu?
- Căn cứ · [DR-22](../requirements/11-data-requirements.md#L28) [DEC-49](../requirements/00-decisions.md#L62) [DBT-28](04-database-validation-plan.md#L34).

### RV-12 · Đích chứng từ biến động kho

**P1 · Đang mở** · P2 BIEN_DONG_KHO

- Hiện trạng · Chứng từ chỉ là nhãn chưa chốt; MaKho và cặp lô có nhãn FK mà không có đường nối.
- Nguyên nhân · Chưa xác định tham chiếu theo loại chứng từ và đến lần nhận.
- Hậu quả · Có thể có biến động mồ côi hoặc không định vị đúng lần nhận.
- Câu hỏi cho sinh viên · Cần tham chiếu chứng từ, dòng nguồn và lần nhận nào theo từng loại biến động?
- Căn cứ · [DR-09](../requirements/11-data-requirements.md#L15) [DEC-49](../requirements/00-decisions.md#L62).

### RV-13 · Lịch sử điều chỉnh lô chuyển

**P1 · Đang mở** · P3 CHI_TIET_CHUYEN_KHO

- Hiện trạng · Một cặp khóa lô hiện tại trên dòng.
- Nguyên nhân · Chưa có cách lưu trước/sau và người thay đổi.
- Hậu quả · Mất lịch sử hoặc thay được lô đã thực gửi.
- Câu hỏi cho sinh viên · Ghi ở đâu lô cũ, lô mới, thời điểm và người đổi trước khi khóa thực gửi?
- Căn cứ · [DEC-50](../requirements/00-decisions.md#L63) [BR-19](../requirements/10-business-rules.md#L42) [DBT-29](04-database-validation-plan.md#L35).

### RV-14 · Nhận thừa và số cuối đối soát

**P1 · Đang mở** · P3 CHENH_LECH_CHUYEN_KHO

- Hiện trạng · Có chênh lệch và thực nhận, chưa tách số quan sát và số đã duyệt.
- Nguyên nhân · Cùng trường số lượng có thể bị dùng cho hai ý nghĩa.
- Hậu quả · Có thể nhập thừa hoặc ghi đè bằng chứng.
- Câu hỏi cho sinh viên · Giữ số đếm ban đầu và số được duyệt cuối ở đâu?
- Căn cứ · [BR-23](../requirements/10-business-rules.md#L46) [DEC-50](../requirements/00-decisions.md#L63) [DBT-12](04-database-validation-plan.md#L18).

### RV-15 · Mốc kiểm tra và hoàn tất chuyển

**P1 · Đang mở** · P3 PHIEU_CHUYEN_KHO

- Hiện trạng · Chỉ có ThoiGianNhan và ThoiGianXuLy.
- Nguyên nhân · Mốc nhận ban đầu và lúc hoàn tất chưa được phân vai.
- Hậu quả · FIFO có thể lấy sai thời điểm.
- Câu hỏi cho sinh viên · Nếu kiểm tra hôm nay và xử lý ngày mai, mốc nào đưa vào TON_KHO?
- Căn cứ · [DR-14](../requirements/11-data-requirements.md#L20) [UC-20](../requirements/09-use-case-specifications.md#L343) [UC-21](../requirements/09-use-case-specifications.md#L362) [DEC-49](../requirements/00-decisions.md#L62).

### RV-16 · Lực lượng và lịch sử chênh lệch

**P1 · Đang mở** · P3 CHENH_LECH_CHUYEN_KHO

- Hiện trạng · Quan hệ 0..N là dự kiến, có trạng thái và người xử lý.
- Nguyên nhân · Chưa rõ nhiều lần ghi hay một ghi nhận có nhiều lần xử lý.
- Hậu quả · Tính hao hụt nhiều lần hoặc không biết quyết định cuối.
- Câu hỏi cho sinh viên · Trường hợp kiểm đếm lại được ghi mới hay cập nhật, và xác định bản hiệu lực thế nào?
- Căn cứ · [DR-16](../requirements/11-data-requirements.md#L22) [UC-21](../requirements/09-use-case-specifications.md#L362).

### RV-17 · Tối thiểu phụ thuộc trạng thái chứng từ

**P1 · Đang mở** · P2–P5 phiếu, hóa đơn, chi tiết và phân bổ

- Hiện trạng · Một số đầu nhiều ghi ?, tối thiểu khi hoàn tất ghi chú.
- Nguyên nhân · FK từ chi tiết không buộc cha phải có dòng.
- Hậu quả · Chứng từ rỗng có thể được xác nhận.
- Câu hỏi cho sinh viên · Trạng thái nào cho phép rỗng và lúc nào buộc kiểm tra chi tiết/phân bổ?
- Căn cứ · [UC-15](../requirements/09-use-case-specifications.md#L250) [UC-19](../requirements/09-use-case-specifications.md#L324) [UC-23](../requirements/09-use-case-specifications.md#L401) [UC-25](../requirements/09-use-case-specifications.md#L436).

### RV-18 · Tính tương thích giữa phân bổ và chứng từ

**P1 · Đang mở** · P2–P5 các thực thể phân bổ

- Hiện trạng · FK kiểm tra sự tồn tại riêng của lần nhận và dòng.
- Nguyên nhân · Chưa biểu diễn bảo đảm cùng kho, hàng, lô và tổng lượng.
- Hậu quả · Lấy nhầm kho/lô hoặc tổng phân bổ sai.
- Câu hỏi cho sinh viên · Dựa vào trường nào để kiểm tra mỗi phân bổ và tổng trước khi xác nhận?
- Căn cứ · [DR-13](../requirements/11-data-requirements.md#L19) [DR-18](../requirements/11-data-requirements.md#L24) [BR-24](../requirements/10-business-rules.md#L52) [DEC-49](../requirements/00-decisions.md#L62).

### RV-19 · Danh tính dòng bán gốc khi trả

**P1 · Đang mở** · P5 CHI_TIET_TRA_HANG, PHAN_BO_TRA_HANG

- Hiện trạng · FK ghép đến phân bổ bán có đủ hai thành phần dự kiến, nhưng FK phiếu và FK dòng bán độc lập.
- Nguyên nhân · Chưa bảo đảm dòng bán thuộc đúng hóa đơn gốc và mã dòng lặp ở phân bổ khớp.
- Hậu quả · Có thể hoàn nhầm lô hoặc dòng thuộc hóa đơn khác.
- Câu hỏi cho sinh viên · Làm sao kiểm tra đồng thời hóa đơn, dòng bán và phân bổ bán gốc?
- Căn cứ · [DR-22](../requirements/11-data-requirements.md#L28) [BR-36](../requirements/10-business-rules.md#L74).

### RV-20 · Nguồn thời điểm hóa đơn 0 đồng

**P1 · Đang mở** · P4 HOA_DON, THANH_TOAN; P5 PHIEU_TRA_HANG

- Hiện trạng · Có ThoiGianGiaoDich và ThoiGianThanhToan, chưa chốt mốc hoàn tất không thu tiền.
- Nguyên nhân · Chưa định danh mốc xác nhận chuẩn cho hóa đơn 0 đồng.
- Hậu quả · Áp dụng sai thời hạn trả.
- Câu hỏi cho sinh viên · Mốc nào là căn cứ 72 giờ khi phương thức thanh toán trống?
- Căn cứ · [DR-19](../requirements/11-data-requirements.md#L25) [BR-26](../requirements/10-business-rules.md#L54) [BR-36](../requirements/10-business-rules.md#L74) [DEC-51](../requirements/00-decisions.md#L64).

### RV-21 · Danh nghĩa các mốc bán và xuất kho

**P1 · Đang mở** · P2 PHIEU_XUAT; P4 HOA_DON

- Hiện trạng · ThoiGianXuat và ThoiGianGiaoDich chưa tách nghĩa lập/xác nhận. DR-12 chỉ ghi thời gian.
- Nguyên nhân · Chứng từ có nhiều bước, đặc tả không chỉ định hết cột.
- Hậu quả · Báo cáo và audit có thể dùng sai mốc.
- Câu hỏi cho sinh viên · Mỗi mốc hiện có đại diện sự kiện nào, có cần lưu riêng lúc lập không?
- Căn cứ · [DR-12](../requirements/11-data-requirements.md#L18) [DR-17](../requirements/11-data-requirements.md#L23) [UC-16](../requirements/09-use-case-specifications.md#L271) [UC-22](../requirements/09-use-case-specifications.md#L381) [UC-23](../requirements/09-use-case-specifications.md#L401).

### RV-22 · Điều kiện phương thức và lần thử thanh toán

**P1 · Đang mở** · P4 THANH_TOAN

- Hiện trạng · PhuongThucThanhToan chưa ghi điều kiện tùy chọn trên dòng, nhiều lần thử là dự kiến.
- Nguyên nhân · Chưa định nghĩa các kết quả và trường bắt buộc theo kết quả.
- Hậu quả · Có thể buộc chọn phương thức cho 0 đồng hoặc lẫn lần thất bại.
- Câu hỏi cho sinh viên · Trường nào bắt buộc khi thực trả 0, khi thất bại, khi thành công?
- Căn cứ · [DR-19](../requirements/11-data-requirements.md#L25) [BR-26](../requirements/10-business-rules.md#L54) [BR-27](../requirements/10-business-rules.md#L55).

### RV-23 · Tham chiếu chứng từ theo loại điểm

**P1 · Đang mở** · P5 LICH_SU_DIEM

- Hiện trạng · MaHoaDon có dấu ?, MaPhieuTra cho phép NULL và phụ thuộc loại.
- Nguyên nhân · Chưa chốt loại nào cần hóa đơn, loại nào cần phiếu trả; UC-28 còn nói đến điều chỉnh.
- Hậu quả · Điểm có thể gắn sai chứng từ hoặc sai khách.
- Câu hỏi cho sinh viên · Bốn loại biến động dự kiến đủ chưa, và mỗi loại cần những tham chiếu nào?
- Căn cứ · [DR-21](../requirements/11-data-requirements.md#L27) [BR-35](../requirements/10-business-rules.md#L68) [BR-39](../requirements/10-business-rules.md#L77) [UC-28](../requirements/09-use-case-specifications.md#L493).

### RV-24 · FK nhân viên và người thực hiện

**P1 · Đang mở** · P2–P6 TAI_KHOAN và chứng từ

- Hiện trạng · 8 vị trí FK nghiệp vụ ở P2–P5 cùng đề xuất TAI_KHOAN.MaNhanVien; chưa chốt điều kiện theo trạng thái.
- Nguyên nhân · Nhiều tên theo vai trò, tiếp nhận và quản lý có thể là hai người.
- Hậu quả · Mất dấu người thao tác hoặc chấp nhận sai phạm vi.
- Câu hỏi cho sinh viên · Đích, tính bắt buộc và quyền của từng vai trò trên chứng từ là gì?
- Căn cứ · [DR-23](../requirements/11-data-requirements.md#L29) [DEC-38](../requirements/00-decisions.md#L51) [PER-09](../requirements/12-permission-matrix.md#L50) [PER-10](../requirements/12-permission-matrix.md#L51) [PER-12](../requirements/12-permission-matrix.md#L53).

### RV-25 · Phạm vi chi nhánh theo vai trò

**P1 · Đang mở** · P6 TAI_KHOAN

- Hiện trạng · MaChiNhanh cho NULL tổng quát; ghi chú ACT-03 đến ACT-05 bắt buộc.
- Nguyên nhân · FK tùy chọn không tự áp dụng điều kiện theo vai trò.
- Hậu quả · Tài khoản chi nhánh có thể tồn tại thiếu phạm vi.
- Câu hỏi cho sinh viên · Vai trò kỹ thuật và quản lý toàn chuỗi được gán chi nhánh khi nào?
- Căn cứ · [PER-02](../requirements/12-permission-matrix.md#L43) [PER-04](../requirements/12-permission-matrix.md#L45) [PER-05](../requirements/12-permission-matrix.md#L46) [NFR-04](../requirements/07-non-functional-requirements.md#L19).

### RV-26 · Bảo vệ danh mục khỏi vòng lặp

**P1 · Đang mở** · P1 DANH_MUC

- Hiện trạng · Có FK tự tham chiếu 0..1 cha, 0..N con.
- Nguyên nhân · FK tự tham chiếu chỉ kiểm tra cha tồn tại.
- Hậu quả · Vòng nhiều cấp làm sai duyệt danh mục.
- Câu hỏi cho sinh viên · Thiết kế sẽ phát hiện chu trình dài hơn hai nút ở đâu?
- Căn cứ · [DR-03](../requirements/11-data-requirements.md#L9) [DEC-43](../requirements/00-decisions.md#L56) [DBT-04](04-database-validation-plan.md#L10).

### RV-27 · Tính bắt buộc hai phía chi nhánh–kho

**P1 · Đang mở** · P1 CHI_NHANH, KHO_HANG

- Hiện trạng · 1..1 hai đầu; FK UNIQUE, NOT NULL nằm ở kho.
- Nguyên nhân · Ràng buộc phía kho chỉ ngăn kho thứ hai và kho không chủ.
- Hậu quả · Chi nhánh vẫn có thể được tạo mà chưa có kho.
- Câu hỏi cho sinh viên · Quy trình nào đảm bảo tạo chi nhánh và kho cùng thành công?
- Căn cứ · [BR-02](../requirements/10-business-rules.md#L10) [UC-07](../requirements/09-use-case-specifications.md#L110) [DBT-02](04-database-validation-plan.md#L8).

### RV-28 · Nguồn sự kiện và đích đối tượng audit

**P1 · Đang mở** · P6 NHAT_KY_HE_THONG

- Hiện trạng · Đầu tài khoản ?, cặp LoaiDoiTuong/MaDoiTuong, chưa có mô hình nguồn khác.
- Nguyên nhân · Thiếu quy ước cho trigger, thao tác trực tiếp và đăng nhập lỗi.
- Hậu quả · Nhật ký mất người/nguồn hoặc chỉ sai đối tượng.
- Câu hỏi cho sinh viên · Ghi nguồn nào khi không biết người dùng, và trigger nhận danh tính ứng dụng ra sao?
- Căn cứ · [DR-24](../requirements/11-data-requirements.md#L30) [PER-15](../requirements/12-permission-matrix.md#L56) [UC-05](../requirements/09-use-case-specifications.md#L77).

### RV-29 · Lọc bí mật và bảo vệ lịch sử

**P1 · Đang mở** · P6 NHAT_KY_HE_THONG

- Hiện trạng · Có dữ liệu trước/sau, chính sách bảo vệ chỉ là ghi chú.
- Nguyên nhân · Chưa có cơ chế loại trường nhạy cảm và cấm sửa/xóa.
- Hậu quả · Lộ thông tin xác thực hoặc sửa được dấu vết.
- Câu hỏi cho sinh viên · Chọn tập trường nào được ghi và ai được đọc, ghi, sửa hoặc xóa?
- Căn cứ · [DR-24](../requirements/11-data-requirements.md#L30) [NFR-05](../requirements/07-non-functional-requirements.md#L20) [NFR-06](../requirements/07-non-functional-requirements.md#L21) [PER-15](../requirements/12-permission-matrix.md#L56).

### RV-30 · Trả hàng có tình trạng hỗn hợp

**P1 · Đang mở** · P5 CHI_TIET_TRA_HANG

- Hiện trạng · Một TinhTrangHangHoa cho mỗi dòng, có lượng nhập lại.
- Nguyên nhân · Chưa rõ cách phân chia các phần có tình trạng khác nhau.
- Hậu quả · Có thể nhập lại hàng không đủ điều kiện.
- Câu hỏi cho sinh viên · Nếu cùng dòng có hàng nguyên và hàng lỗi, làm sao ghi lượng tương ứng?
- Căn cứ · [DR-22](../requirements/11-data-requirements.md#L28) [BR-37](../requirements/10-business-rules.md#L75) [BR-38](../requirements/10-business-rules.md#L76).

### RV-31 · Điều kiện tồn có thể bán và ngưỡng cảnh báo

**P1 · Đang mở** · P1 LO_HANG, P2 TON_KHO, DINH_MUC_TON_KHO

- Hiện trạng · Có hạn, lượng tồn theo lần nhận và ngưỡng; chưa có cách tổng hợp tồn có thể bán.
- Nguyên nhân · Cần phân biệt tồn vật lý, hạn tại ngày đánh giá và hàng đang chuyển.
- Hậu quả · Cảnh báo hoặc quyết định bán sai.
- Câu hỏi cho sinh viên · Dữ liệu nào được cộng để tính tồn vật lý, lượng bán được và lượng đang chuyển?
- Căn cứ · [BR-08](../requirements/10-business-rules.md#L21) [BR-11](../requirements/10-business-rules.md#L24) [BR-12](../requirements/10-business-rules.md#L25) [DEC-53](../requirements/00-decisions.md#L66) [DBT-35](04-database-validation-plan.md#L41).

### RV-32 · Giá trị số lượng và hạn theo loại hàng

**P1 · Đang mở** · P1 LO_HANG, P2–P5 số lượng giao dịch

- Hiện trạng · Có thuộc tính và chú thích NULL HSD; kiểu và ràng buộc số chưa chốt.
- Nguyên nhân · Chưa xác định điều kiện xuyên thực thể và ngoại lệ số 0.
- Hậu quả · Có thể lưu số lẻ, lượng âm hoặc hạn không hợp lệ.
- Câu hỏi cho sinh viên · Trường số nào dương, không âm, có dấu, và khi nào HSD bắt buộc?
- Căn cứ · [DR-06](../requirements/11-data-requirements.md#L12) [BR-10](../requirements/10-business-rules.md#L23) [BR-13](../requirements/10-business-rules.md#L31) [DEC-44](../requirements/00-decisions.md#L57).

### RV-33 · Tổng tiền hàng và đơn giá lịch sử

**P2 · Đang mở** · P4 HOA_DON, CHI_TIET_HOA_DON

- Hiện trạng · TongTienHang có thể tính từ lượng và giá tại giao dịch.
- Nguyên nhân · Tổng và thành phần cùng lưu.
- Hậu quả · Tổng lệch các dòng.
- Câu hỏi cho sinh viên · Tổng là dữ liệu chụp tại thời điểm nào, và được đối chiếu lại ra sao?
- Căn cứ · [DR-17](../requirements/11-data-requirements.md#L23) [DR-18](../requirements/11-data-requirements.md#L24) [BR-25](../requirements/10-business-rules.md#L53).

### RV-34 · Tiền giảm theo điểm sử dụng

**P2 · Đang mở** · P4 HOA_DON

- Hiện trạng · Cùng lưu SoDiemSuDung và SoTienGiam.
- Nguyên nhân · Tiền giảm có thể suy ra từ số điểm theo quy tắc đã chốt.
- Hậu quả · Giảm tiền sai nếu cập nhật lệch.
- Câu hỏi cho sinh viên · Có cần lưu giá trị lịch sử độc lập hay có thể tính lại theo tỷ lệ đã chốt?
- Căn cứ · [BR-32](../requirements/10-business-rules.md#L65) [BR-34](../requirements/10-business-rules.md#L67).

### RV-35 · Thực trả và tiền thanh toán

**P2 · Đang mở** · P4 HOA_DON, THANH_TOAN

- Hiện trạng · SoTienPhaiTra cùng tồn tại với tổng, giảm và số tiền thanh toán.
- Nguyên nhân · Số dự kiến và số nhận được dễ bị coi là một.
- Hậu quả · Sai đối chiếu nếu nhầm lần thất bại với lần thành công.
- Câu hỏi cho sinh viên · Giá trị nào là nghĩa vụ phải trả, giá trị nào là tiền thực tế và kiểm tra khớp khi nào?
- Căn cứ · [DR-17](../requirements/11-data-requirements.md#L23) [DR-19](../requirements/11-data-requirements.md#L25) [BR-26](../requirements/10-business-rules.md#L54).

### RV-36 · Số dư và lịch sử điểm

**P2 · Đang mở** · P5 KHACH_HANG, LICH_SU_DIEM

- Hiện trạng · Số dư hiện tại và biến động có dấu cùng lưu.
- Nguyên nhân · Số dư có thể suy ra từ biến động nếu lịch sử đầy đủ.
- Hậu quả · Hiển thị lệch và thu hồi sai.
- Câu hỏi cho sinh viên · Thông tin nào là nguồn đối chiếu trong ca phát hiện lệch?
- Căn cứ · [DR-20](../requirements/11-data-requirements.md#L26) [DR-21](../requirements/11-data-requirements.md#L27) [BR-35](../requirements/10-business-rules.md#L68).

### RV-37 · Số tồn theo lần nhận và phân bổ

**P2 · Đang mở** · P2 TON_KHO; P2–P5 phân bổ

- Hiện trạng · SoLuongNhan và SoLuongTon được lưu cùng lịch sử lượng xuất.
- Nguyên nhân · Số tồn có thể phụ thuộc vào các lần nhập và xuất đã xác nhận.
- Hậu quả · Số còn lại lệch lịch sử.
- Câu hỏi cho sinh viên · Có cần lưu số tồn hiện tại và kiểm chứng nó như thế nào?
- Căn cứ · [DR-07](../requirements/11-data-requirements.md#L13) [DR-09](../requirements/11-data-requirements.md#L15) [DEC-49](../requirements/00-decisions.md#L62).

### RV-38 · Số chênh lệch có thể dẫn xuất

**P2 · Đang mở** · P3 CHENH_LECH_CHUYEN_KHO

- Hiện trạng · Lưu SoLuongChenhLech cùng số gửi/nhận ở chi tiết.
- Nguyên nhân · Chênh lệch có thể tính, tùy ý nghĩa số quan sát và số cuối.
- Hậu quả · Hai cách tính ra hai số.
- Câu hỏi cho sinh viên · Đây là số tại thời điểm kiểm đếm hay số sau duyệt, có cần giữ ảnh chụp lịch sử không?
- Căn cứ · [DR-15](../requirements/11-data-requirements.md#L21) [DR-16](../requirements/11-data-requirements.md#L22) [BR-23](../requirements/10-business-rules.md#L46).

### RV-39 · Lượng nhập lại ở hai cấp

**P2 · Đang mở** · P5 CHI_TIET_TRA_HANG, PHAN_BO_TRA_HANG

- Hiện trạng · SoLuongNhapLai xuất hiện ở cả chi tiết và phân bổ.
- Nguyên nhân · Tổng ở chi tiết có thể suy ra từ các phân bổ.
- Hậu quả · Nhập tồn khác với chứng từ.
- Câu hỏi cho sinh viên · Tổng lưu ở cấp nào và đọc lại cấp kia thế nào?
- Căn cứ · [DR-22](../requirements/11-data-requirements.md#L28) [BR-38](../requirements/10-business-rules.md#L76).

### RV-40 · Mã dòng bán gốc lặp trong phân bổ trả

**P2 · Đang mở** · P5 PHAN_BO_TRA_HANG

- Hiện trạng · MaChiTietHoaDonGoc đã có ở chi tiết cha và trong FK ghép của phân bổ.
- Nguyên nhân · Có thể phụ thuộc vào MaChiTietTra, đồng thời đang phục vụ tham chiếu.
- Hậu quả · Hai giá trị có thể lệch.
- Câu hỏi cho sinh viên · Có thể chứng minh trường lặp cần thiết hay giảm lặp mà vẫn truy được phân bổ gốc?
- Căn cứ · [DR-22](../requirements/11-data-requirements.md#L28).

### RV-41 · Các khóa và dữ liệu mô tả lặp

**P2 · Đang mở** · P2–P5 TON_KHO, phiếu, chi tiết

- Hiện trạng · Kho và lô lặp trong tồn, biến động, chứng từ; khách và chứng từ lặp trong lịch sử điểm.
- Nguyên nhân · Một số lặp là FK hoặc ảnh chụp có chủ đích; ý nghĩa chưa phân loại.
- Hậu quả · Có thể cập nhật một chỗ mà bỏ sót chỗ khác.
- Câu hỏi cho sinh viên · Thuộc tính nào nhận diện đối tượng, thuộc tính nào là ảnh chụp, thuộc tính nào suy ra từ cha?
- Căn cứ · [DR-07](../requirements/11-data-requirements.md#L13) [DR-09](../requirements/11-data-requirements.md#L15) [DR-21](../requirements/11-data-requirements.md#L27).

### RV-42 · Tài khoản ứng dụng và tầng PostgreSQL

**P2 · Đang mở** · P6 VAI_TRO, QUYEN_HAN

- Hiện trạng · Có mô hình RBAC dự kiến; vai trò PostgreSQL chỉ có ghi chú.
- Nguyên nhân · Chưa có ma trận vai trò–quyền chi tiết và phân quyền vật lý.
- Hậu quả · Tài khoản ứng dụng có thể rộng quyền hơn dự kiến.
- Câu hỏi cho sinh viên · Đối chiếu quyền xem/thao tác với PER và cách tách khỏi quyền CSDL thế nào?
- Căn cứ · [DEC-45](../requirements/00-decisions.md#L58) [PER-14](../requirements/12-permission-matrix.md#L55) [NFR-07](../requirements/07-non-functional-requirements.md#L22).

### RV-43 · Quan hệ khách hàng–hóa đơn thể hiện hai lần

**P3 · Đang mở** · P4, P5

- Hiện trạng · Hai đường nối cùng 0..1 khách và 0..N hóa đơn theo hướng đọc thực thể.
- Nguyên nhân · Cùng liên kết được hiển thị từ hai trang.
- Hậu quả · Đếm thành hai quan hệ logic hoặc sửa một phía.
- Câu hỏi cho sinh viên · Trang nào giữ bản chính và trang kia dẫn chiếu ra sao?
- Căn cứ · [DR-17](../requirements/11-data-requirements.md#L23) [DR-20](../requirements/11-data-requirements.md#L26).

### RV-44 · Chú giải ký pháp chưa thống nhất giữa các trang

**P3 · Đang mở** · P1, P5, P6

- Hiện trạng · Trang 1 có mẫu bốn lực lượng; trang sau dùng một vạch, ? và * theo chú giải cục bộ.
- Nguyên nhân · Dấu hỏi nằm giữa đường nên cần đọc kèm ghi chú mới biết đầu nào mở.
- Hậu quả · Nhầm một vạch với đúng 1 hoặc coi * là lực lượng chuẩn.
- Câu hỏi cho sinh viên · Ghi chú trực tiếp cạnh đầu còn mở hoặc thống nhất chú giải thế nào?
- Căn cứ · [DR-21](../requirements/11-data-requirements.md#L27) [DR-24](../requirements/11-data-requirements.md#L30).

### RV-45 · Tài liệu giảng viên và báo cáo chưa đủ bằng chứng

**P3 · Đang mở** · P1–P6, workbook và báo cáo

- Hiện trạng · Chưa tìm thấy đề/slide gốc trong phạm vi truy cập. Báo cáo hiện có chương 1–2.
- Nguyên nhân · Yêu cầu kỹ thuật được nhắc qua tài liệu nội bộ.
- Hậu quả · Không thể xác nhận thực thể yếu, số lượng bảng hay sản phẩm nộp theo đề gốc.
- Câu hỏi cho sinh viên · Xin đối chiếu đề gốc và xác nhận phân cấp DANH_MUC có đáp ứng yêu cầu mô hình của đề không?
- Căn cứ · [DEC-48](../requirements/00-decisions.md#L61).
