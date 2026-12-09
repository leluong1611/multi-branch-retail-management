-- 20B: Du lieu mau, chi dung cho database phat trien moi.
-- Chay sau migrations. Dung psql -v ON_ERROR_STOP=1 -v demo_password=...
-- Co the chay lai tren database kiem thu da nap cung bo du lieu mau.
BEGIN;

INSERT INTO public."CHI_NHANH"
(
    "MaChiNhanh",
    "TenChiNhanh",
    "DiaChi",
    "SoDienThoai",
    "TrangThai"
)
VALUES
('CN01', 'Retail Cầu Giấy', 'Cầu Giấy, Hà Nội', '0000000001', 'HOAT_DONG'),
('CN02', 'Retail Thanh Xuân', 'Thanh Xuân, Hà Nội', '0000000002', 'HOAT_DONG'),
('CN03', 'Retail Hà Đông', 'Hà Đông, Hà Nội', '0000000003', 'HOAT_DONG'),
('CN04', 'Retail Đống Đa', 'Đống Đa, Hà Nội', '0000000004', 'HOAT_DONG'),
('CN05', 'Retail Nam Từ Liêm', 'Nam Từ Liêm, Hà Nội', '0000000005', 'HOAT_DONG')
ON CONFLICT ("MaChiNhanh") DO NOTHING;

-- Nhập dữ liệu 5 kho hàng
INSERT INTO public."KHO_HANG"
(
    "MaKho",
    "MaChiNhanh",
    "TenKho",
    "TrangThai"
)
VALUES
('KH01', 'CN01', 'Kho Cầu Giấy', 'HOAT_DONG'),
('KH02', 'CN02', 'Kho Thanh Xuân', 'HOAT_DONG'),
('KH03', 'CN03', 'Kho Hà Đông', 'HOAT_DONG'),
('KH04', 'CN04', 'Kho Đống Đa', 'HOAT_DONG'),
('KH05', 'CN05', 'Kho Nam Từ Liêm', 'HOAT_DONG')
ON CONFLICT ("MaChiNhanh") DO NOTHING;

-- Nhập danh mục cha
INSERT INTO public."DANH_MUC"
(
    "MaDanhMuc",
    "TenDanhMuc",
    "MoTa",
    "MaDanhMucCha"
)
VALUES
('DM01', 'Thực phẩm', 'Các mặt hàng thực phẩm', NULL),
('DM05', 'Đồ uống', 'Các loại đồ uống', NULL),
('DM08', 'Hàng tiêu dùng', 'Các mặt hàng tiêu dùng hằng ngày', NULL)
ON CONFLICT ("MaDanhMuc") DO NOTHING;

-- Nhập danh mục con
INSERT INTO public."DANH_MUC"
(
    "MaDanhMuc",
    "TenDanhMuc",
    "MoTa",
    "MaDanhMucCha"
)
VALUES
('DM02', 'Mì và thực phẩm khô', 'Mì gói, bún, phở khô', 'DM01'),
('DM03', 'Bánh kẹo', 'Bánh quy, kẹo, snack', 'DM01'),
('DM04', 'Thực phẩm đóng hộp', 'Thịt, cá và thực phẩm đóng hộp', 'DM01'),
('DM06', 'Nước giải khát', 'Nước ngọt, nước suối, trà', 'DM05'),
('DM07', 'Sữa và sản phẩm từ sữa', 'Sữa tươi, sữa chua', 'DM05'),
('DM09', 'Chăm sóc cá nhân', 'Dầu gội, kem đánh răng', 'DM08'),
('DM10', 'Đồ dùng gia đình', 'Giấy vệ sinh, nước rửa chén', 'DM08')
ON CONFLICT ("MaDanhMuc") DO NOTHING;

-- ==================================================
-- 20B: NHAP DU LIEU MAU 100 HANG HOA
-- ==================================================

WITH du_lieu (
    stt, ten, danh_muc, don_vi, gia, loai_hsd
) AS (
    VALUES

    -- DM02: Mi va thuc pham kho (15)
    (1, 'Mì tôm chua cay', 'DM02', 'Gói', 4500, 'CO_HSD'),
    (2, 'Mì bò hầm', 'DM02', 'Gói', 6000, 'CO_HSD'),
    (3, 'Mì gà nấm', 'DM02', 'Gói', 5500, 'CO_HSD'),
    (4, 'Mì hải sản', 'DM02', 'Gói', 7000, 'CO_HSD'),
    (5, 'Mì trộn cay', 'DM02', 'Gói', 12000, 'CO_HSD'),
    (6, 'Mì ly thịt bò', 'DM02', 'Ly', 15000, 'CO_HSD'),
    (7, 'Mì ly hải sản', 'DM02', 'Ly', 16000, 'CO_HSD'),
    (8, 'Phở bò ăn liền', 'DM02', 'Gói', 9000, 'CO_HSD'),
    (9, 'Phở gà ăn liền', 'DM02', 'Gói', 8500, 'CO_HSD'),
    (10, 'Bún riêu ăn liền', 'DM02', 'Gói', 8000, 'CO_HSD'),
    (11, 'Miến gà', 'DM02', 'Gói', 10000, 'CO_HSD'),
    (12, 'Cháo thịt bằm', 'DM02', 'Gói', 7000, 'CO_HSD'),
    (13, 'Cháo gà', 'DM02', 'Gói', 6500, 'CO_HSD'),
    (14, 'Nui khô 200g', 'DM02', 'Gói', 18000, 'CO_HSD'),
    (15, 'Bún khô 400g', 'DM02', 'Gói', 25000, 'CO_HSD'),

    -- DM03: Banh keo (20)
    (16, 'Bánh quy bơ', 'DM03', 'Hộp', 35000, 'CO_HSD'),
    (17, 'Bánh quy socola', 'DM03', 'Gói', 18000, 'CO_HSD'),
    (18, 'Bánh kem vani', 'DM03', 'Gói', 12000, 'CO_HSD'),
    (19, 'Bánh gạo rong biển', 'DM03', 'Gói', 22000, 'CO_HSD'),
    (20, 'Bánh gạo vị ngọt', 'DM03', 'Gói', 20000, 'CO_HSD'),
    (21, 'Snack khoai tây', 'DM03', 'Gói', 10000, 'CO_HSD'),
    (22, 'Snack vị tôm', 'DM03', 'Gói', 8000, 'CO_HSD'),
    (23, 'Snack vị bò', 'DM03', 'Gói', 9000, 'CO_HSD'),
    (24, 'Snack rong biển', 'DM03', 'Gói', 12000, 'CO_HSD'),
    (25, 'Bỏng ngô vị bơ', 'DM03', 'Gói', 15000, 'CO_HSD'),
    (26, 'Kẹo dẻo trái cây', 'DM03', 'Gói', 18000, 'CO_HSD'),
    (27, 'Kẹo bạc hà', 'DM03', 'Hộp', 12000, 'CO_HSD'),
    (28, 'Kẹo sữa', 'DM03', 'Gói', 15000, 'CO_HSD'),
    (29, 'Kẹo socola', 'DM03', 'Gói', 25000, 'CO_HSD'),
    (30, 'Socola đen', 'DM03', 'Thanh', 32000, 'CO_HSD'),
    (31, 'Socola sữa', 'DM03', 'Thanh', 28000, 'CO_HSD'),
    (32, 'Bánh xốp kem dâu', 'DM03', 'Gói', 16000, 'CO_HSD'),
    (33, 'Bánh xốp kem sữa', 'DM03', 'Gói', 16000, 'CO_HSD'),
    (34, 'Bánh bông lan', 'DM03', 'Gói', 10000, 'CO_HSD'),
    (35, 'Bánh mì ngọt đóng gói', 'DM03', 'Gói', 12000, 'CO_HSD'),

    -- DM04: Thuc pham dong hop (10)
    (36, 'Cá mòi sốt cà', 'DM04', 'Hộp', 22000, 'CO_HSD'),
    (37, 'Cá ngừ ngâm dầu', 'DM04', 'Hộp', 35000, 'CO_HSD'),
    (38, 'Cá ngừ ngâm nước', 'DM04', 'Hộp', 32000, 'CO_HSD'),
    (39, 'Thịt heo đóng hộp', 'DM04', 'Hộp', 42000, 'CO_HSD'),
    (40, 'Thịt bò đóng hộp', 'DM04', 'Hộp', 55000, 'CO_HSD'),
    (41, 'Pate gan heo', 'DM04', 'Hộp', 28000, 'CO_HSD'),
    (42, 'Xúc xích đóng hộp', 'DM04', 'Hộp', 38000, 'CO_HSD'),
    (43, 'Đậu Hà Lan đóng hộp', 'DM04', 'Hộp', 26000, 'CO_HSD'),
    (44, 'Ngô ngọt đóng hộp', 'DM04', 'Hộp', 24000, 'CO_HSD'),
    (45, 'Nấm đóng hộp', 'DM04', 'Hộp', 30000, 'CO_HSD'),

    -- DM06: Nuoc giai khat (20)
    (46, 'Nước suối 350ml', 'DM06', 'Chai', 5000, 'CO_HSD'),
    (47, 'Nước suối 500ml', 'DM06', 'Chai', 7000, 'CO_HSD'),
    (48, 'Nước suối 1.5L', 'DM06', 'Chai', 12000, 'CO_HSD'),
    (49, 'Nước ngọt cola 330ml', 'DM06', 'Lon', 10000, 'CO_HSD'),
    (50, 'Nước ngọt cam 330ml', 'DM06', 'Lon', 10000, 'CO_HSD'),
    (51, 'Nước ngọt chanh 330ml', 'DM06', 'Lon', 10000, 'CO_HSD'),
    (52, 'Nước tăng lực 250ml', 'DM06', 'Lon', 15000, 'CO_HSD'),
    (53, 'Trà xanh 450ml', 'DM06', 'Chai', 12000, 'CO_HSD'),
    (54, 'Trà đào 450ml', 'DM06', 'Chai', 13000, 'CO_HSD'),
    (55, 'Trà chanh 450ml', 'DM06', 'Chai', 12000, 'CO_HSD'),
    (56, 'Trà ô long 450ml', 'DM06', 'Chai', 15000, 'CO_HSD'),
    (57, 'Nước ép cam 300ml', 'DM06', 'Chai', 18000, 'CO_HSD'),
    (58, 'Nước ép táo 300ml', 'DM06', 'Chai', 18000, 'CO_HSD'),
    (59, 'Nước ép ổi 300ml', 'DM06', 'Chai', 17000, 'CO_HSD'),
    (60, 'Nước ép nho 300ml', 'DM06', 'Chai', 20000, 'CO_HSD'),
    (61, 'Nước dừa 330ml', 'DM06', 'Hộp', 18000, 'CO_HSD'),
    (62, 'Nước điện giải 500ml', 'DM06', 'Chai', 14000, 'CO_HSD'),
    (63, 'Cà phê sữa đóng lon', 'DM06', 'Lon', 16000, 'CO_HSD'),
    (64, 'Cà phê đen đóng lon', 'DM06', 'Lon', 15000, 'CO_HSD'),
    (65, 'Nước nha đam 350ml', 'DM06', 'Chai', 13000, 'CO_HSD'),

    -- DM07: Sua va san pham tu sua (15)
    (66, 'Sữa tươi có đường 180ml', 'DM07', 'Hộp', 8500, 'CO_HSD'),
    (67, 'Sữa tươi không đường 180ml', 'DM07', 'Hộp', 8500, 'CO_HSD'),
    (68, 'Sữa tươi ít đường 180ml', 'DM07', 'Hộp', 8500, 'CO_HSD'),
    (69, 'Sữa tươi vị dâu 180ml', 'DM07', 'Hộp', 9000, 'CO_HSD'),
    (70, 'Sữa tươi vị socola 180ml', 'DM07', 'Hộp', 9000, 'CO_HSD'),
    (71, 'Sữa tươi có đường 1L', 'DM07', 'Hộp', 36000, 'CO_HSD'),
    (72, 'Sữa tươi không đường 1L', 'DM07', 'Hộp', 36000, 'CO_HSD'),
    (73, 'Sữa chua có đường', 'DM07', 'Hộp', 7000, 'CO_HSD'),
    (74, 'Sữa chua không đường', 'DM07', 'Hộp', 7000, 'CO_HSD'),
    (75, 'Sữa chua vị dâu', 'DM07', 'Hộp', 8000, 'CO_HSD'),
    (76, 'Sữa chua uống 100ml', 'DM07', 'Chai', 8000, 'CO_HSD'),
    (77, 'Sữa chua uống 200ml', 'DM07', 'Chai', 14000, 'CO_HSD'),
    (78, 'Sữa đặc 380g', 'DM07', 'Hộp', 28000, 'CO_HSD'),
    (79, 'Phô mai lát 100g', 'DM07', 'Gói', 45000, 'CO_HSD'),
    (80, 'Bơ lạt 200g', 'DM07', 'Hộp', 65000, 'CO_HSD'),

    -- DM09: Cham soc ca nhan (10)
    (81, 'Dầu gội 180ml', 'DM09', 'Chai', 45000, 'CO_HSD'),
    (82, 'Dầu gội 350ml', 'DM09', 'Chai', 75000, 'CO_HSD'),
    (83, 'Sữa tắm 250ml', 'DM09', 'Chai', 55000, 'CO_HSD'),
    (84, 'Kem đánh răng 100g', 'DM09', 'Tuýp', 25000, 'CO_HSD'),
    (85, 'Kem đánh răng 200g', 'DM09', 'Tuýp', 42000, 'CO_HSD'),
    (86, 'Bàn chải đánh răng', 'DM09', 'Cái', 18000, 'KHONG_HSD'),
    (87, 'Xà phòng tắm 90g', 'DM09', 'Bánh', 15000, 'CO_HSD'),
    (88, 'Nước súc miệng 250ml', 'DM09', 'Chai', 45000, 'CO_HSD'),
    (89, 'Khăn mặt cotton', 'DM09', 'Cái', 25000, 'KHONG_HSD'),
    (90, 'Lược chải tóc', 'DM09', 'Cái', 12000, 'KHONG_HSD'),

    -- DM10: Do dung gia dinh (10)
    (91, 'Giấy vệ sinh', 'DM10', 'Cuộn', 8000, 'KHONG_HSD'),
    (92, 'Khăn giấy hộp', 'DM10', 'Hộp', 22000, 'KHONG_HSD'),
    (93, 'Túi đựng rác', 'DM10', 'Cuộn', 18000, 'KHONG_HSD'),
    (94, 'Nước rửa chén 750ml', 'DM10', 'Chai', 32000, 'CO_HSD'),
    (95, 'Nước lau sàn 1L', 'DM10', 'Chai', 45000, 'CO_HSD'),
    (96, 'Bột giặt 800g', 'DM10', 'Gói', 38000, 'CO_HSD'),
    (97, 'Miếng rửa chén', 'DM10', 'Cái', 7000, 'KHONG_HSD'),
    (98, 'Móc treo quần áo', 'DM10', 'Cái', 6000, 'KHONG_HSD'),
    (99, 'Cốc nhựa', 'DM10', 'Cái', 12000, 'KHONG_HSD'),
    (100, 'Hộp đựng thực phẩm', 'DM10', 'Cái', 35000, 'KHONG_HSD')
)

INSERT INTO public."HANG_HOA"
(
    "MaHangHoa",
    "TenHangHoa",
    "MaDanhMuc",
    "DonViTinh",
    "GiaBan",
    "LoaiQuanLyHSD",
    "TrangThai",
    "MaVach"
)
SELECT
    'HH' || LPAD(
        (ROW_NUMBER() OVER (ORDER BY stt))::text,
        3, '0'
    ),
    ten,
    danh_muc,
    don_vi,
    gia,
    loai_hsd,
    'HOAT_DONG',
    NULL
FROM du_lieu
ON CONFLICT ("MaHangHoa") DO NOTHING;

-- Nhập 15 nhà cung cấp giả lập
INSERT INTO public."NHA_CUNG_CAP"
(
    "MaNhaCungCap",
    "TenNhaCungCap",
    "DiaChi",
    "SoDienThoai",
    "NguoiLienHe"
)
VALUES
('NCC01', 'Thực phẩm An Phát', 'Cầu Giấy, Hà Nội', '0000010001', 'Nguyễn Văn An'),
('NCC02', 'Thực phẩm Minh Long', 'Thanh Xuân, Hà Nội', '0000010002', 'Trần Văn Minh'),
('NCC03', 'Bánh kẹo Hương Việt', 'Hà Đông, Hà Nội', '0000010003', 'Lê Thu Hương'),
('NCC04', 'Bánh kẹo Thành Công', 'Đống Đa, Hà Nội', '0000010004', 'Phạm Thành Công'),
('NCC05', 'Đồ uống Đại Phát', 'Nam Từ Liêm, Hà Nội', '0000010005', 'Hoàng Văn Phát'),
('NCC06', 'Nước giải khát Thiên Long', 'Bắc Từ Liêm, Hà Nội', '0000010006', 'Vũ Đức Long'),
('NCC07', 'Sữa Dinh Dưỡng Việt', 'Long Biên, Hà Nội', '0000010007', 'Nguyễn Thu Hà'),
('NCC08', 'Sữa An Khang', 'Hoàng Mai, Hà Nội', '0000010008', 'Trần Minh Khang'),
('NCC09', 'Hàng tiêu dùng Gia Phúc', 'Hai Bà Trưng, Hà Nội', '0000010009', 'Lê Gia Phúc'),
('NCC10', 'Hóa mỹ phẩm Thanh Bình', 'Tây Hồ, Hà Nội', '0000010010', 'Phạm Thanh Bình'),
('NCC11', 'Đồ gia dụng Minh Tâm', 'Ba Đình, Hà Nội', '0000010011', 'Đỗ Minh Tâm'),
('NCC12', 'Thực phẩm đóng hộp Việt An', 'Gia Lâm, Hà Nội', '0000010012', 'Bùi Văn An'),
('NCC13', 'Phân phối Hưng Thịnh', 'Đông Anh, Hà Nội', '0000010013', 'Ngô Đức Hưng'),
('NCC14', 'Thương mại Tân Phú', 'Thanh Trì, Hà Nội', '0000010014', 'Đặng Văn Phú'),
('NCC15', 'Phân phối Đại Nam', 'Hoài Đức, Hà Nội', '0000010015', NULL)
ON CONFLICT ("MaNhaCungCap") DO NOTHING;

-- Nhập 300 lô hàng tự động
INSERT INTO public."LO_HANG"
(
    "MaHangHoa",
    "MaLo",
    "HanSuDung"
)
SELECT
    hh."MaHangHoa",
    'LO' || LPAD(gs.stt::text, 2, '0'),
    CASE
        WHEN hh."LoaiQuanLyHSD" = 'KHONG_HSD'
            THEN NULL
        WHEN gs.stt = 1
            THEN CURRENT_DATE + 5
        WHEN gs.stt = 2
            THEN CURRENT_DATE + 90
        WHEN gs.stt = 3
            THEN CURRENT_DATE + 180
    END
FROM public."HANG_HOA" hh
CROSS JOIN generate_series(1, 3) AS gs(stt)
ON CONFLICT ("MaHangHoa", "MaLo") DO NOTHING;

-- Nhập 5 vai trò hệ thống
INSERT INTO public."VAI_TRO"
(
    "MaVaiTro",
    "TenVaiTro",
    "MoTa"
)
VALUES
('VT01', 'Quản trị hệ thống',
 'Quản lý tài khoản, phân quyền và hệ thống'),

('VT02', 'Quản lý chuỗi',
 'Quản lý hoạt động toàn bộ chuỗi bán lẻ'),

('VT03', 'Quản lý chi nhánh',
 'Quản lý hoạt động tại chi nhánh phụ trách'),

('VT04', 'Nhân viên kho',
 'Thực hiện nhập, xuất và chuyển kho'),

('VT05', 'Nhân viên bán hàng',
 'Bán hàng, thanh toán và chăm sóc khách hàng')

ON CONFLICT ("MaVaiTro") DO NOTHING;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Sinh 30 tài khoản nhân viên
WITH du_lieu AS (
    SELECT
        stt,
        CASE
            WHEN stt = 1 THEN 'VT01'
            WHEN stt = 2 THEN 'VT02'
            WHEN stt BETWEEN 3 AND 7 THEN 'VT03'
            WHEN stt BETWEEN 8 AND 17 THEN 'VT04'
            ELSE 'VT05'
        END AS vai_tro,

        CASE
            WHEN stt <= 2 THEN NULL
            WHEN stt BETWEEN 3 AND 7
                THEN 'CN' || LPAD((stt - 2)::text, 2, '0')
            WHEN stt BETWEEN 8 AND 17
                THEN 'CN' || LPAD(
                    (((stt - 8) / 2) + 1)::text, 2, '0')
            ELSE 'CN' || LPAD(
                (((stt - 18) % 5) + 1)::text, 2, '0')
        END AS chi_nhanh

    FROM generate_series(1, 30) AS gs(stt)
)

INSERT INTO public."TAI_KHOAN"
(
    "MaNhanVien",
    "HoTen",
    "TenDangNhap",
    "MatKhauHash",
    "MaVaiTro",
    "MaChiNhanh",
    "TrangThai"
)
SELECT
    'NV' || LPAD(stt::text, 3, '0'),

    CASE
        WHEN stt = 1 THEN 'Quản trị viên hệ thống'
        WHEN stt = 2 THEN 'Quản lý toàn chuỗi'
        ELSE 'Nhân viên mẫu ' || LPAD(stt::text, 3, '0')
    END,

    CASE
        WHEN stt = 1 THEN 'admin'
        WHEN stt = 2 THEN 'quanlychuoi'
        ELSE 'nv' || LPAD(stt::text, 3, '0')
    END,

    crypt(:'demo_password', gen_salt('bf', 12)),
    vai_tro,
    chi_nhanh,
    'HOAT_DONG'

FROM du_lieu
ON CONFLICT ("MaNhanVien") DO NOTHING;

-- Sinh 500 khách hàng giả lập
WITH du_lieu AS (
    SELECT
        stt,
        ARRAY[
            'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng',
            'Vũ', 'Đặng', 'Bùi', 'Đỗ', 'Ngô'
        ] AS ho,

        ARRAY[
            'Văn', 'Thị', 'Minh', 'Đức', 'Thanh',
            'Ngọc', 'Gia', 'Quang', 'Thu', 'Hải'
        ] AS ten_dem,

        ARRAY[
            'An', 'Bình', 'Hương', 'Linh', 'Nam',
            'Hà', 'Phúc', 'Long', 'Trang', 'Duy',
            'Anh', 'Huy', 'Mai', 'Tuấn', 'Lan',
            'Khánh', 'Tâm', 'Hùng', 'Thảo', 'Vy'
        ] AS ten

    FROM generate_series(1, 500) AS gs(stt)
)

INSERT INTO public."KHACH_HANG"
(
    "MaKhachHang",
    "HoTen",
    "SoDienThoai",
    "NgayDangKy",
    "SoDiemHienCo"
)
SELECT
    'KH' || LPAD(stt::text, 4, '0'),

    ho[((stt - 1) % 10) + 1] || ' ' ||
    ten_dem[(((stt - 1) / 10) % 10) + 1] || ' ' ||
    ten[(((stt - 1) / 100) % 20) + 1],

    '00002' || LPAD(stt::text, 5, '0'),

    CURRENT_DATE - (stt % 365),

    0

FROM du_lieu
ON CONFLICT ("MaKhachHang") DO NOTHING;

-- Sinh 500 định mức tồn kho
INSERT INTO public."DINH_MUC_TON_KHO"
(
    "MaChiNhanh",
    "MaHangHoa",
    "SoLuongTonToiThieu"
)
SELECT
    cn."MaChiNhanh",
    hh."MaHangHoa",
    CASE hh."MaDanhMuc"
        WHEN 'DM02' THEN 30
        WHEN 'DM03' THEN 20
        WHEN 'DM04' THEN 15
        WHEN 'DM06' THEN 40
        WHEN 'DM07' THEN 25
        WHEN 'DM09' THEN 10
        WHEN 'DM10' THEN 5
        ELSE 10
    END
FROM public."CHI_NHANH" cn
CROSS JOIN public."HANG_HOA" hh
ON CONFLICT ("MaChiNhanh", "MaHangHoa")
DO NOTHING;

COMMIT;
