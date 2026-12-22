\set ON_ERROR_STOP on

EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH chi_tiet_theo_hoa_don AS (
    SELECT
        "MaHoaDon",
        SUM("SoLuongBan" * "DonGiaBan") AS tong_gia_tri
    FROM public."CHI_TIET_HOA_DON"
    GROUP BY "MaHoaDon"
)
SELECT
    h."MaChiNhanh",
    date_trunc('month', h."ThoiGianLap") AS thang,
    COUNT(*) AS so_hoa_don,
    SUM(ct.tong_gia_tri) AS tong_gia_tri_hang
FROM public."HOA_DON" h
JOIN chi_tiet_theo_hoa_don ct USING ("MaHoaDon")
WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
GROUP BY
    h."MaChiNhanh",
    date_trunc('month', h."ThoiGianLap")
ORDER BY thang, h."MaChiNhanh";
