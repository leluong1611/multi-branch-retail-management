-- Q01 | Cây danh mục và số mặt hàng trực tiếp | UC-09, BR-03
-- Đi từ danh mục gốc. Đường dẫn mã giữ thứ tự cây và chặn lặp.
WITH RECURSIVE cay AS (
    SELECT dm."MaDanhMuc", dm."TenDanhMuc", 0 AS "Cap",
           ARRAY[dm."MaDanhMuc"::text] AS "DuongDan"
    FROM public."DANH_MUC" AS dm
    WHERE dm."MaDanhMucCha" IS NULL
    UNION ALL
    SELECT con."MaDanhMuc", con."TenDanhMuc", cha."Cap" + 1,
           array_append(cha."DuongDan", con."MaDanhMuc"::text)
    FROM cay AS cha
    JOIN public."DANH_MUC" AS con ON con."MaDanhMucCha" = cha."MaDanhMuc"
    WHERE NOT (con."MaDanhMuc" = ANY (cha."DuongDan"))
), hang_truc_tiep AS (
    SELECT "MaDanhMuc", count(*) AS "SoMatHang"
    FROM public."HANG_HOA"
    GROUP BY "MaDanhMuc"
)
SELECT c."MaDanhMuc", c."TenDanhMuc", c."Cap", c."DuongDan",
       COALESCE(h."SoMatHang", 0) AS "SoMatHangTrucTiep"
FROM cay AS c
LEFT JOIN hang_truc_tiep AS h USING ("MaDanhMuc")
ORDER BY c."DuongDan";

-- Q02 | Danh mục có ít nhất 10 mặt hàng đang hoạt động | UC-09, UC-10, BR-04
-- Ngưỡng 10 là tham số phân tích. Tính theo danh mục trực tiếp.
SELECT dm."MaDanhMuc", dm."TenDanhMuc", count(*) AS "SoMatHang",
       min(h."GiaBan") AS "GiaThapNhat", max(h."GiaBan") AS "GiaCaoNhat"
FROM public."DANH_MUC" AS dm
JOIN public."HANG_HOA" AS h USING ("MaDanhMuc")
WHERE h."TrangThai" = 'HOAT_DONG'
GROUP BY dm."MaDanhMuc", dm."TenDanhMuc"
HAVING count(*) >= 10
ORDER BY "SoMatHang" DESC, dm."MaDanhMuc";

-- Q03 | Phân bổ tài khoản hoạt động theo vai trò và chi nhánh | UC-04, FR-34, FR-35
-- Mã chi nhánh NULL là tài khoản phạm vi toàn chuỗi.
SELECT vt."MaVaiTro", vt."TenVaiTro", cn."MaChiNhanh", cn."TenChiNhanh",
       count(tk."MaNhanVien") AS "SoTaiKhoanHoatDong"
FROM public."VAI_TRO" AS vt
JOIN public."TAI_KHOAN" AS tk USING ("MaVaiTro")
LEFT JOIN public."CHI_NHANH" AS cn USING ("MaChiNhanh")
WHERE tk."TrangThai" = 'HOAT_DONG'
GROUP BY vt."MaVaiTro", vt."TenVaiTro", cn."MaChiNhanh", cn."TenChiNhanh"
ORDER BY vt."MaVaiTro", cn."MaChiNhanh";

-- Q04 | Hàng hoạt động thiếu định mức tại chi nhánh hoạt động | UC-13, DR-08
-- Trả về từng cặp còn thiếu để quản lý rà soát cấu hình.
SELECT cn."MaChiNhanh", h."MaHangHoa", h."TenHangHoa"
FROM public."CHI_NHANH" AS cn
CROSS JOIN public."HANG_HOA" AS h
WHERE cn."TrangThai" = 'HOAT_DONG'
  AND h."TrangThai" = 'HOAT_DONG'
  AND NOT EXISTS (
      SELECT 1
      FROM public."DINH_MUC_TON_KHO" AS dm
      WHERE dm."MaChiNhanh" = cn."MaChiNhanh" AND dm."MaHangHoa" = h."MaHangHoa"
  )
ORDER BY cn."MaChiNhanh", h."MaHangHoa";

-- Q05 | Phân bố hồ sơ lô theo danh mục và chế độ hạn dùng | BR-07, BR-10
-- Đếm hồ sơ lô, gồm cả hàng chưa có lô. Số lượng tồn được xem ở Q06.
SELECT dm."MaDanhMuc", dm."TenDanhMuc", h."LoaiQuanLyHSD",
       count(DISTINCT h."MaHangHoa") AS "SoMatHang", count(lo."MaLo") AS "SoLo",
       count(lo."HanSuDung") AS "SoLoCoHanSuDung"
FROM public."DANH_MUC" AS dm
JOIN public."HANG_HOA" AS h USING ("MaDanhMuc")
LEFT JOIN public."LO_HANG" AS lo USING ("MaHangHoa")
GROUP BY dm."MaDanhMuc", dm."TenDanhMuc", h."LoaiQuanLyHSD"
ORDER BY dm."MaDanhMuc", h."LoaiQuanLyHSD";
