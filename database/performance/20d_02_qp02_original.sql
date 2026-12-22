\set ON_ERROR_STOP on

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT
    hh."MaHangHoa",
    hh."TenHangHoa",
    SUM(d."SoLuongBan") AS tong_so_luong,
    SUM(d."SoLuongBan" * d."DonGiaBan") AS doanh_so_gia_tri
FROM public."CHI_TIET_HOA_DON" d
JOIN public."HANG_HOA" hh USING ("MaHangHoa")
JOIN public."HOA_DON" h USING ("MaHoaDon")
WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
GROUP BY hh."MaHangHoa", hh."TenHangHoa"
ORDER BY tong_so_luong DESC, hh."MaHangHoa"
LIMIT 20;
