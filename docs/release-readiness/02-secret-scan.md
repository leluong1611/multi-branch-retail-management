# Kiểm tra bí mật

PASS trong phạm vi 350 tệp lấy bằng git ls-files -c -o --exclude-standard tại gốc. Không phát hiện giá trị bí mật cần loại bỏ. Quét theo byte toàn bộ tệp, đối chiếu giá trị mật khẩu và tài khoản nghiệm thu dài từ 10 ký tự trong env cục bộ ở UTF-8 và UTF-16LE. Kiểm tra định dạng khóa riêng, bcrypt, token GitHub, AWS và khóa dạng sk-. Kiểm tra tên tệp env thực, backup, tệp SQL vật lý, ZIP, chứng thư, log, bin và obj.

28 dòng cần rà thủ công trong lần quét ban đầu gồm 13 dòng liên quan provision, Compose, demo và test lấy biến hoặc tạo giá trị khi chạy, 15 dòng của Bootstrap, jQuery và source map. Không thấy mật khẩu cố định trong các kết nối này. review.txt cục bộ chỉ ghi đường dẫn và dòng. Mẫu .env.example không chứa giá trị thật. .dockerignore chặn cấu hình riêng trong build context.

Đối chiếu bổ sung 10 giá trị vừa sinh trong bản thử với 350 tệp cũng không phát hiện trùng khớp. Quét theo mẫu không đảm bảo nhận diện mọi định dạng. NOT RUN cho toàn lịch sử và nội dung ngoài tập trên. Trước khi push, đối chiếu lại diff staged và quét lại nếu có thay đổi. Không đính kèm env, log thô, volume hay bản sao cơ sở dữ liệu vào PR.
