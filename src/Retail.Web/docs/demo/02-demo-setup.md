# Cấu hình và tái tạo

Môi trường đã chạy. Đây là hướng dẫn vận hành lại từ src/Retail.Web. Cần Docker Desktop Linux containers, Python 3, Compose v2, image retailcore-final-web:local đã xây từ Core 020 và image SQL trong docker-compose.yml. Bản demo dùng script [manage.py](../../scripts/demo/manage.py) và [override.yml](../../scripts/demo/override.yml). Không chạy Compose mặc định thay cho script này.

Trên máy mới cần đặt thêm tên image retailcore-demo-web:review cho bản web trước khi khởi tạo. Làm theo [README gốc](../../../../README.md#bản-trình-diễn-5116) để chuẩn bị đủ hai tên image, bcrypt và dữ liệu mẫu. Không chạy lại init hoặc seed trên môi trường đã có dữ liệu.

| Thao tác | Tác dụng |
|---|---|
| python -X utf8 scripts/demo/manage.py start | Khởi động SQL và web trên 5116 với tên database trong active.txt. Không chạy lại provision. |
| python -X utf8 scripts/demo/manage.py validate | Đọc kiểm tra toàn vẹn bản đang chọn. Tiêu chí dành cho trạng thái demo chuẩn chưa có đơn nháp mới. |
| python -X utf8 scripts/demo/manage.py inventory | Cập nhật log thống kê sau thao tác. |
| python -X utf8 scripts/demo/manage.py rebuild | Dùng bootstrap.bak dựng database hậu tố mới, tạo giao dịch theo ngày chạy, đối chiếu rồi chuyển web. Không ghi đè bản cũ. |

Lần đầu trên môi trường trống, dùng python -m pip install --target .retail-local/demo/deps bcrypt để cài thư viện băm cục bộ. Sau đó dùng cùng lệnh manage.py lần lượt với init, seed, validate, inventory, backup và start. init sinh bí mật cục bộ, khởi tạo SQL riêng, áp dụng 18 migration qua service provision, kiểm tra 020 và sao lưu nền trước khi phục hồi sang tên riêng. Database nền MultiBranchRetailCore_Test trong container **demo** đã dùng cho smoke test sau khi chụp nền. Không sao chép dữ liệu từ container final.

[seed.sql](../../scripts/demo/seed.sql) chỉ chạy qua manage.py. Bước seed đặt thông tin BCrypt cho nhân viên còn khóa, thêm 5 gia vị, tách 3 sản phẩm tẩy rửa và đặt ngày đăng ký giả lập trước bán. Năm đợt nhập theo nhóm hàng mỗi kho, 10 phiếu mỗi đợt. Số nhập gồm nhu cầu dự kiến và lượng dự trữ. Bán theo khung giờ, cuối tuần tăng lượt, một nhóm hàng mua thường xuyên. Nhập và bán hàng loạt tạo chứng từ, chi tiết và sổ, cập nhật tồn từ sổ trong giao dịch. Trigger tự cộng điểm, chỉ điều chỉnh mốc nghiệp vụ của lịch sử điểm. Xuất thường và chuyển gọi thủ tục Core, sau đó đồng bộ thời gian giả lập với sổ. Dữ liệu lịch sử bán giả lập dùng giá ban đầu. Thay đổi giá sau COMMIT mới tạo phiên bản temporal theo đồng hồ thật.

Script kiểm tra tên container, nhãn project, volume, tên database và tình trạng trống. Đã gặp lần nạp bị chặn vì thiếu nhân viên hoạt động ngoài CN01–02 và FK yêu cầu dòng tồn trước sổ. Bản cuối tạo cặp kho và hàng mới với tồn 0 trước ghi sổ. Không tắt trigger hay constraint.
