# Quay lại trạng thái chuẩn

Bản sao chuẩn demo20261214165000.bak nằm trong /var/opt/mssql/data của volume retailcore-demo_core-data. [BACKUP COPY_ONLY, CHECKSUM và VERIFYONLY](logs/backup-demo20261214165000.txt) thành công. Đã [phục hồi sang tên mới](logs/restore-RetailCore_WebSmoke_DemoDT02_R20261214165028.txt), kiểm tra DBCC, đối chiếu và chạy web thử. Tệp chứa dữ liệu xác thực đã băm, không đưa vào Git hoặc báo cáo. Bản sao cùng volume không bảo vệ trước mất volume.

Từ src/Retail.Web, python -X utf8 scripts/demo/manage.py restore đọc tên bản chuẩn trong .retail-local/demo/baseline.txt, dùng RESTORE WITH MOVE sang tên mới, không REPLACE. Sau khi kiểm tra đạt, script chuyển riêng web demo sang bản vừa phục hồi và ghi active.txt. Dữ liệu bản cũ vẫn giữ. Dùng trước buổi trình diễn khi cần hoàn nguyên, tránh lúc đang bán thử. Việc chuyển web làm gián đoạn phiên đang dùng.

python -X utf8 scripts/demo/manage.py backup chụp trạng thái đang chọn và cập nhật con trỏ bản chuẩn. Chỉ dùng khi muốn lấy dữ liệu hiện tại làm mốc mới. Không chạy backup ngay trước restore nếu muốn bỏ các thay đổi vừa trình diễn. Mỗi bản sao và mỗi database mới chiếm thêm đĩa.
