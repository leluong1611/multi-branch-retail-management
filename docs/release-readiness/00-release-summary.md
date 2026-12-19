# Retail Core 020 · Bàn giao sau đồng bộ ngày 15/12/2026

[Nhánh simplify/core-system](https://github.com/leluong1611/multi-branch-retail-management/tree/simplify/core-system) · [Draft PR #9 vào main](https://github.com/leluong1611/multi-branch-retail-management/pull/9)

**PASS · Đã khôi phục Docker, xác minh dữ liệu demo và hoàn tất nghiệm thu kỹ thuật trên clone GitHub 12348b8.** [PR #9](https://github.com/leluong1611/multi-branch-retail-management/pull/9) đã cập nhật kết quả, vẫn là bản nháp. Không merge hoặc tạo tag.

## Kết quả Docker sau khi khởi động lại ngày 15/12/2026

Windows từng khởi động với HYPERVISORLAUNCHTYPE=OFF nên WSL2 không tạo được máy ảo. Đã đổi riêng hypervisorlaunchtype của mục {current} sang Auto theo phê duyệt. Sau khi khởi động lại, HypervisorPresent=True, docker-desktop chạy trên WSL2, Docker Engine Linux 29.10.1 hoạt động. Không reset Docker, không nạp lại demo.

| Hạng mục | Kết quả | Bằng chứng |
|---|---|---|
| Website nghiệm thu và demo | PASS | Dùng lại container hiện có, SQL healthy và /health/ready trả HTTP 200 trên cả 5114 và 5116 |
| Dữ liệu demo | PASS | 6.699 hóa đơn, 23.518 chi tiết hóa đơn, 33.036 đơn vị tồn kho, 540.075.000 đồng doanh thu, 35.400 điểm. Khớp 5/5 mốc yêu cầu |
| Docker Compose từ clone 12348b8 | PASS | Project retailcore-github-check trên 5121, volume riêng, 18 migration đến 020, 100 hàng hóa và 0 hóa đơn trước smoke |
| HTTP smoke trên Docker | PASS | 20 mục gồm đăng nhập năm vai trò, quyền, kho, bán hàng, báo cáo và đăng xuất |
| Testcontainers | PASS | 28/28 ca đạt, 0 lỗi, 0 bỏ qua. Không dùng RETAIL_TEST_SQL |

Đã dừng riêng web và SQL thử nghiệm 5121 sau HTTP smoke để chạy Testcontainers tuần tự. Giữ nguyên volume. Kết quả 5121 trên Docker bổ sung cho lần chạy SQL trực tiếp trên Windows.

Kiểm tra trực tiếp SQL bổ sung ghi nhận 6.699 thanh toán, 105 hàng hóa, 525 dòng tồn, 26.348 biến động kho, 4.678 dòng lịch sử điểm và 18 migration. Các chỉ số kiểm kê khớp mốc 14/12. Đây là so sánh số liệu tổng hợp. Sau test, trang đăng nhập và health của 5114, 5116 đều trả 200. Đã mở 5116 bằng Microsoft Edge.

## Đối chiếu với đợt kiểm tra trước

Bản clone từng build thành công trên Windows với 0 lỗi và 0 cảnh báo. Khi Docker chưa hoạt động, HTTP đạt 20 mục và 28/28 ca SQL chạy qua RETAIL_TEST_SQL trên database riêng. Lần chạy Docker sau khởi động lại ở trên dùng Testcontainers thật. Xem [bằng chứng](03-clean-environment-test.md).

## Giới hạn

Không còn lỗi trong các mục kiểm thử được yêu cầu sau khởi động lại. NOT RUN trong đợt này cho benchmark lớn, phục hồi backup, sinh lại demo và nghiệm thu lại toàn bộ UI. Cần review quyền, migration 002 và các khác biệt SRS trước khi phát hành. Các tài liệu 01, 02, 04 và 05 lưu lại mốc kiểm kê và kế hoạch ban đầu.

## Git và an toàn

PASS · Đối chiếu 350 tệp qua cây Git trên clone mới. 207 thay đổi gồm 204 tệp mới và 3 sửa. Sáu nhóm có 9, 55, 98, 20, 14 và 11 tệp. [Danh sách cụ thể](04-commit-plan.md). Đã cập nhật AGENTS.md cho SQL Server 2022, giữ lịch sử PostgreSQL và phân biệt phạm vi Core với đề xuất sửa SRS. Không thay đổi nghiệp vụ hoặc giao diện trong đợt đồng bộ.

PASS · Kiểm tra lại tập nguồn trước stage, đối chiếu 28 vị trí theo mẫu và nội dung staged từng nhóm. Không phát hiện bí mật hoặc bản sao database trong tập push. [Giới hạn quét](02-secret-scan.md). Không quét toàn bộ lịch sử.

```text
cba6c29c26637b4a29cbc1b7bdde55c35f17c2f1 db: align sample accounts and add web migrations through 020
3cf9010324b4b9dabc348fc177cab53e8c604d46 feat: integrate MVC backend, authentication and branch permissions
258a297983f91d5ce8d6fe3dbc2374b92e37ec03 feat: add Retail Core views and static assets
33e3f5a89afb6569cb480f434900639404f94b93 test: package Docker setup and isolated integration checks
228b8e29fb2ed7161ead8fc32896960db381c421 data: add reproducible demo scripts and guide
12348b8249ba57fa175d4cc8ff955920528b8dd7 docs: document installation and release verification
```

Đầu nhánh từ xa và bản clone cùng SHA cuối ở trên. main vẫn tại 5f8e598. PR #9 có trạng thái open, draft, chưa merge. Không tạo tag. Bản cập nhật hồ sơ này nằm trong ZIP và workspace sau push, chưa commit thêm. Kết quả chính cũng có trong mô tả PR.
