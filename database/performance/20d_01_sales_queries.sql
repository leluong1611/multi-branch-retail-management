-- 20D-01: Ba truy van benchmark tren dataset PERF20D.
\set ON_ERROR_STOP on
-- QP01: Tong gia tri hang theo chi nhanh va thang.
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT h."MaChiNhanh", date_trunc('month', h."ThoiGianLap") AS thang,
       count(DISTINCT h."MaHoaDon") AS so_hoa_don,
       sum(d."SoLuongBan" * d."DonGiaBan") AS tong_gia_tri_hang
FROM public."HOA_DON" h JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
GROUP BY h."MaChiNhanh", date_trunc('month', h."ThoiGianLap")
ORDER BY thang, h."MaChiNhanh";
-- QP02: Top 20 mat hang theo so luong.
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT hh."MaHangHoa", hh."TenHangHoa", sum(d."SoLuongBan") AS tong_so_luong,
       sum(d."SoLuongBan" * d."DonGiaBan") AS doanh_so_gia_tri
FROM public."CHI_TIET_HOA_DON" d
JOIN public."HANG_HOA" hh USING ("MaHangHoa")
JOIN public."HOA_DON" h USING ("MaHoaDon")
WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
GROUP BY hh."MaHangHoa", hh."TenHangHoa"
ORDER BY tong_so_luong DESC, hh."MaHangHoa" LIMIT 20;
-- QP03: Window function xep hang doanh so hoa don theo chi nhanh.
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH doanh_so AS (
 SELECT h."MaChiNhanh", h."MaHoaDon", sum(d."SoLuongBan" * d."DonGiaBan") AS tong_tien
 FROM public."HOA_DON" h JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
 WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
 GROUP BY h."MaChiNhanh", h."MaHoaDon"
)
SELECT "MaChiNhanh", "MaHoaDon", tong_tien,
       dense_rank() OVER (PARTITION BY "MaChiNhanh" ORDER BY tong_tien DESC) AS thu_hang
FROM doanh_so ORDER BY "MaChiNhanh", thu_hang, "MaHoaDon";
