# 20C-01 · Truy vấn SQL nâng cao

Chạy trên PostgreSQL 17 sau khi áp dụng migration. Có thể mở từng tệp trong DBeaver và chạy một truy vấn hoặc cả tệp. Các câu lệnh chỉ đọc schema `public`. Báo cáo toàn chuỗi dùng cho phiên có quyền tương ứng với ma trận PER. Khi dùng cho quản lý chi nhánh, ứng dụng phải giới hạn phạm vi theo quyền đã cấp.

| Mã | Mục đích và kỹ thuật | Dữ liệu cần để kiểm tra |
|---|---|---|
| Q01 | Duyệt cây danh mục và đếm mặt hàng trực tiếp bằng CTE đệ quy | Seed cơ bản |
| Q02 | Tìm danh mục có từ 10 mặt hàng đang kinh doanh và xem khoảng giá bằng `GROUP BY` và `HAVING` | Seed cơ bản |
| Q03 | Thống kê tài khoản hoạt động theo vai trò, chi nhánh bằng JOIN ba bảng và `LEFT JOIN` | Seed cơ bản |
| Q04 | Tìm cặp chi nhánh–mặt hàng hoạt động còn thiếu định mức bằng `NOT EXISTS` | Seed kiểm tra trường hợp đủ định mức. Cần trường hợp thiếu để kiểm tra cảnh báo |
| Q05 | Thống kê hồ sơ lô có hạn và không hạn theo danh mục bằng JOIN ba bảng và tổng hợp | Seed cơ bản |
| Q06 | Đối chiếu tồn thực tế, tồn có thể bán và ngưỡng bằng CTE và `FULL JOIN` | Seed kiểm tra định mức chưa có tồn. Cần giao dịch để kiểm tra tồn khác 0 |
| Q07 | Cảnh báo lô còn tồn, sẽ hết hạn trong 7 ngày bằng JOIN và tổng hợp | Lần nhận còn tồn với các hạn khác nhau |
| Q08 | Xếp thứ tự lần nhận theo FEFO/FIFO bằng `row_number()` | Nhiều lần nhận cho cùng kho–hàng |
| Q09 | Theo dõi hàng đã xuất chuyển và chưa xác nhận nhận bằng JOIN kho nguồn, đích | Chuyển kho đã xuất |
| Q10 | Tìm số dư tồn khác sổ biến động bằng `LEFT JOIN` và `HAVING` | Lần nhận và biến động kho |
| Q11 | Tính thực thu, hoàn tiền và doanh thu thuần theo tháng, chi nhánh bằng CTE và `UNION ALL` | Bán, thanh toán và trả hàng |
| Q12 | Xếp ba hạng bán chạy theo lượng bán thuần bằng CTE và `dense_rank()` | Hóa đơn và trả hàng theo dòng |
| Q13 | Xem thời gian tiếp nhận trả hàng và số tiền đã hoàn bằng JOIN và `LEFT JOIN` | Phiếu trả và lần thanh toán thành công |
| Q14 | Phát hiện điểm tích sai so với tiền thực trả bằng `LEFT JOIN` | Hóa đơn thành viên và lịch sử điểm |
| Q15 | Tổng hợp biến động điểm và đối chiếu số dư bằng tổng hợp có `FILTER` | Seed kiểm tra thành viên chưa phát sinh điểm. Cần giao dịch để kiểm tra các loại biến động |
| Q16 | Tìm hàng có giá cao hơn bình quân của các mặt hàng khác cùng danh mục bằng truy vấn con tương quan | Seed cơ bản |
| Q17 | Tính lượng nhập và đơn giá bình quân gia quyền theo nhà cung cấp, mặt hàng bằng JOIN và tổng hợp | Phiếu nhập đã xác nhận |
| Q18 | Truy từ phân bổ bán tới lần nhận, lô và khóa nguồn bằng JOIN nhiều bảng | Hóa đơn có phân bổ tồn |
| Q19 | Liệt kê nghĩa vụ tiền đang chờ đối soát hoặc xác minh | Hồ sơ đối soát |
| Q20 | Đối chiếu lượng gửi với lần đếm chốt hoặc lần đếm gần nhất bằng `LEFT JOIN LATERAL` | Chuyển kho, kiểm đếm và sai lệch |

## Cách đọc kết quả

- Q01 duyệt từ các danh mục gốc. Nhóm danh mục tạo vòng và không còn nối với gốc sẽ không xuất hiện trong cây. Kiểm tra toàn vẹn chu trình là một ca kiểm thử riêng.
- Q05 phản ánh hồ sơ lô. Q06–Q08 đọc tồn tại kho theo lần nhận. Q06 giữ cả tồn của hàng ngừng kinh doanh trong cột tồn thực tế và loại khỏi tồn có thể bán. Hàng đang chuyển được theo dõi riêng ở Q09. `DuoiDinhMuc` bằng `NULL` khi chưa đặt ngưỡng.
- Q06–Q08 dùng ngày theo giờ Việt Nam. Q07 lấy từ ngày mai đến hết ngày thứ 7. Q08 đề xuất thứ tự từ ảnh chụp dữ liệu hiện tại. Khi xác nhận bán hoặc xuất chuyển, nghiệp vụ vẫn cần khóa và kiểm lại theo DEC-49 và DEC-50.
- Q11 dùng tiền thực trả của lần thanh toán thành công, gồm xác nhận 0 đồng, và tiền hoàn của phiếu đã hoàn tất có hóa đơn gốc đã thanh toán thành công. Khoản thu và khoản hoàn được ghi vào tháng hoàn tất nghiệp vụ tương ứng theo giờ Việt Nam. Đây là lựa chọn triển khai của báo cáo vì FR-30 chưa xác định kỳ điều chỉnh tiền hoàn. Q12 xếp hạng theo lượng bán thuần toàn kỳ, giữ đồng hạng và đối chiếu dòng trả với cả mã hóa đơn gốc lẫn mã dòng bán.
- Q13 dùng thời điểm tiếp nhận để kiểm tra mốc 72 giờ và để trống kết luận khi thiếu bản ghi thanh toán thành công. Q15 giả thiết số dư đầu kỳ bằng 0 và sổ điểm đầy đủ từ khi đăng ký.
- Q18 cho biết nguồn trực tiếp của lần nhận ở kho nơi bán. Q19 chỉ hiển thị thông tin cần theo dõi và giữ nguyên trạng thái hồ sơ. Q20 phân biệt lần đếm tạm với lần đếm chốt.

## Kết quả kiểm thử

### Chạy lại bộ kiểm thử 20C-01B

Dùng PostgreSQL 17 và một database kiểm thử riêng chỉ có migration cùng bộ seed cơ bản. Chạy từ thư mục gốc repo để `psql` đọc được bốn file truy vấn. Nếu database yêu cầu mật khẩu, nhập trực tiếp khi `psql` hỏi.

```powershell
$env:PGCLIENTENCODING = 'UTF8'
$dbUser = Read-Host 'Tài khoản PostgreSQL'
psql -X -h localhost -p 5432 -U $dbUser -W -d multi_branch_retail_seed_test -f database/checks/query_validation.sql
if ($LASTEXITCODE -ne 0) { throw 'Kiểm thử truy vấn thất bại.' }
```

[query_validation.sql](../checks/query_validation.sql) đọc trực tiếp Q01–Q20, kiểm tra kết quả bằng các điều kiện có giá trị mong đợi và dừng khi gặp lỗi. Mỗi nhóm ca biên có một savepoint. Script hoàn tác dữ liệu giả lập và xác nhận lại trạng thái seed trước khi in dòng hoàn tất. Script từ chối database `multi_branch_retail`.

### Kết quả trên bộ seed cơ bản

Database `multi_branch_retail_seed_test` yêu cầu mật khẩu. Đã chạy cả 20 câu trên cụm PostgreSQL 17.12 tạm riêng, sau khi nạp ba migration và seed 1.470 bản ghi của repository. Cả 20 câu thực thi được trong giao dịch chỉ đọc. Database chính và database kiểm thử đã có trên máy không được dùng để chạy truy vấn.

| Truy vấn | Kết quả trên seed cơ bản |
|---|---|
| Q01–Q03 | Q01 có 10 danh mục, gồm 3 danh mục gốc và 100 mặt hàng trực tiếp cộng qua các cấp. Q02 có 7 danh mục. Q03 có 17 nhóm với tổng 30 tài khoản. |
| Q04–Q05 | Q04 không thấy cặp thiếu định mức. Q05 có 9 nhóm, tổng 300 hồ sơ lô và 270 lô có hạn. |
| Q06 | 500 cặp có định mức. Tồn thực tế và tồn có thể bán đều bằng 0, nên cả 500 cặp dưới ngưỡng. |
| Q07–Q14 | Không có dòng vì seed cơ bản chưa có tồn theo lần nhận, chuyển kho, bán hay trả hàng. |
| Q15–Q16 | Q15 trả 500 thành viên, không có biến động điểm hoặc lệch số dư. Q16 trả 41 mặt hàng. |
| Q17–Q20 | Không có dòng vì seed cơ bản chưa có giao dịch liên quan. |

### Kết quả ca biên của 20C-01B

Đã chạy `query_validation.sql` hai lần liên tiếp bằng `psql` trên cụm PostgreSQL 17.12 tạm. Mỗi lượt đạt **32/32 điều kiện**, gồm 11 điều kiện trên seed và 21 điều kiện với dữ liệu giả lập. Cả hai lượt đều xác nhận hoàn tác.

| Ca | Kết quả quan sát |
|---|---|
| Q01, Q04, Q16 | Truy vấn đối chứng phát hiện chu trình hai danh mục tách gốc. Q01 kết thúc và chỉ duyệt cây nối với gốc. Q04 tìm 5 cặp thiếu định mức. Q16 loại mặt hàng duy nhất trong danh mục do không có giá đối chiếu. |
| Q06–Q08 | Tồn 20 và tồn có thể bán 18 khi 2 đơn vị hết hạn hôm nay. Cảnh báo chọn ngày thứ 1 và 7, loại ngày 0 và 8. FEFO dùng mã lần nhận để phá hòa khi hạn và thời điểm nhận trùng nhau. Hàng không có hạn được xếp FIFO. |
| Q06, Q09, Q10, Q20 | Kho chưa nhận không có tồn. Kho đã nhận hoàn tất có 1 đơn vị và bị loại khỏi báo cáo đang chuyển. Chỉ còn 3 đơn vị đang chuyển. Q10 đối chiếu đúng biến động có dấu và phát hiện lần nhận thiếu bút toán trong ca riêng. Q20 chọn đúng lần đếm đã chốt dù có lần mới hơn và dùng lần mới nhất khi chưa chốt. |
| Q11–Q13 | Hai tháng lần lượt có doanh thu thuần 33.400 và −13.400 đồng. Hóa đơn nhiều dòng và lần thanh toán thất bại không làm nhân doanh thu. Đã thử dùng điểm, thanh toán 0 đồng, trả toàn bộ và dữ liệu liên kết sai chủ ý. Q12 còn 3 đơn vị bán thuần. Q13 phân biệt đúng tiếp nhận tại 72 giờ, trễ 1 giây và thiếu mốc thanh toán. |
| Q14–Q15 | Q14 phát hiện thiếu điểm tích trên hóa đơn có giảm điểm và hết báo lệch khi ghi đúng. Hóa đơn 0 đồng không phát sinh điểm tích. Q15 đối chiếu 3 điểm tích, 2 điểm dùng, 1 điểm hoàn và 1 điểm thu hồi, còn 1 điểm và không lệch sổ. |
| Q17–Q19 | Q17 cho giá bình quân gia quyền 12 trên 20 đơn vị với hai mức giá. Migration từ chối dòng nhập 0 đơn vị. Q18 trả 4 phân bổ và không ghép nhầm hai mặt hàng trùng mã lô. Q19 chọn đúng ba hồ sơ cần xử lý theo trạng thái tiền và trạng thái nghiệp vụ. |

Kết quả rỗng trên seed cơ bản chỉ xác nhận truy vấn thực thi được trong tình huống chưa phát sinh giao dịch. Chưa kiểm thử với dữ liệu giao dịch quy mô lớn, hiệu năng, tải đồng thời hoặc quyền truy cập theo từng vai trò. Chưa chạy lại bộ kiểm thử trên database kiểm thử có sẵn của sinh viên.

Đối chiếu lược đồ và nghiệp vụ tại [migration](../migrations/), [từ điển dữ liệu](../../docs/design/14-data-dictionary.md), [SRS v1.0](../../docs/requirements/SRS-v1.0.md) và [Business Rules](../../docs/requirements/10-business-rules.md).
