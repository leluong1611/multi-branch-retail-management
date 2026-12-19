\set ON_ERROR_STOP on

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH doanh_so AS MATERIALIZED (
    SELECT
        "MaHoaDon",
        SUM("SoLuongBan" * "DonGiaBan") AS tong_tien
    FROM public."CHI_TIET_HOA_DON"
    GROUP BY "MaHoaDon"
),
doanh_so_chi_nhanh AS (
    SELECT
        h."MaChiNhanh",
        h."MaHoaDon",
        ds.tong_tien
    FROM doanh_so ds
    JOIN public."HOA_DON" h USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
)
SELECT
    "MaChiNhanh",
    "MaHoaDon",
    tong_tien,
    DENSE_RANK() OVER (
        PARTITION BY "MaChiNhanh"
        ORDER BY tong_tien DESC
    ) AS thu_hang
FROM doanh_so_chi_nhanh
ORDER BY "MaChiNhanh", thu_hang, "MaHoaDon";
