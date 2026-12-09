\set ON_ERROR_STOP on

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH invoice_scope AS MATERIALIZED (
    SELECT "MaHoaDon"
    FROM public."HOA_DON"
    WHERE "MaHoaDon" LIKE 'PERF20D-HD-%'
),
sales_by_product AS MATERIALIZED (
    SELECT
        d."MaHangHoa",
        SUM(d."SoLuongBan") AS tong_so_luong,
        SUM(d."SoLuongBan" * d."DonGiaBan") AS doanh_so_gia_tri
    FROM public."CHI_TIET_HOA_DON" d
    JOIN invoice_scope h USING ("MaHoaDon")
    GROUP BY d."MaHangHoa"
)
SELECT
    hh."MaHangHoa",
    hh."TenHangHoa",
    s.tong_so_luong,
    s.doanh_so_gia_tri
FROM sales_by_product s
JOIN public."HANG_HOA" hh USING ("MaHangHoa")
ORDER BY s.tong_so_luong DESC, hh."MaHangHoa"
LIMIT 20;
