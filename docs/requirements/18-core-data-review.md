# Rà soát yêu cầu dữ liệu tinh gọn

Dự thảo rà soát DR-01–24 từ 11-data-requirements.md theo 16-core-scope-proposal.md và 17-core-business-rules-proposal.md. Không phải ERD hay thiết kế bảng đã chốt.

| DR nguồn | Hướng xử lý | Nội dung cần bảo toàn |
|---|---|---|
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

## Điều kiện rà soát ERD do sinh viên thiết kế
- Kiểm tra mọi quan hệ phụ thuộc đến lô, phân bổ, trả hàng, đối soát và ngưỡng trước khi đề nghị bỏ bảng; không DROP trên CSDL cũ.
- Bảo toàn truy vết chứng từ, khóa ngoại, quan hệ 1–1, 1–n, n–n và phân cấp; chứng minh 3NF theo yêu cầu.
- Phân biệt bảng nghiệp vụ với bảng lịch sử temporal và bảng kỹ thuật. Không ép số lượng bảng để đạt mục tiêu 20–23.
- Kiểm tra chuyển thiếu/thừa và tính nguyên tử của bán hàng, nhập xuất chuyển kho, tích điểm.
- Nếu quản lý hạn dùng là yêu cầu bắt buộc, giữ DR-06 và các phụ thuộc cần thiết; sửa lại đề xuất UC/BR tương ứng.
- Chưa đối chiếu hướng dẫn riêng mục 5, chưa sửa schema, chưa chạy kiểm thử. SRS v1.0 vẫn nguyên trạng.
