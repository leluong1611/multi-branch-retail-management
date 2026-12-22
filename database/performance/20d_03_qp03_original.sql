\set ON_ERROR_STOP on

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH doanh_so AS (
    SELECT
        h."MaChiNhanh",
        h."MaHoaDon",
        SUM(d."SoLuongBan" * d."DonGiaBan") AS tong_tien
    FROM public."HOA_DON" h
    JOIN public."CHI_TIET_HOA_DON" d
        USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
    GROUP BY h."MaChiNhanh", h."MaHoaDon"
)
SELECT
    "MaChiNhanh",
    "MaHoaDon",
    tong_tien,
    DENSE_RANK() OVER (
        PARTITION BY "MaChiNhanh"
        ORDER BY tong_tien DESC
    ) AS thu_hang
FROM doanh_so
ORDER BY "MaChiNhanh", thu_hang, "MaHoaDon";
