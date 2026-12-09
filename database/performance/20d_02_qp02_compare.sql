\set ON_ERROR_STOP on

WITH original_result AS (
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
    LIMIT 20
),
optimized_result AS (
    SELECT
        hh."MaHangHoa",
        hh."TenHangHoa",
        s.tong_so_luong,
        s.doanh_so_gia_tri
    FROM (
        SELECT
            d."MaHangHoa",
            SUM(d."SoLuongBan") AS tong_so_luong,
            SUM(d."SoLuongBan" * d."DonGiaBan") AS doanh_so_gia_tri
        FROM public."CHI_TIET_HOA_DON" d
        JOIN public."HOA_DON" h USING ("MaHoaDon")
        WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
        GROUP BY d."MaHangHoa"
    ) s
    JOIN public."HANG_HOA" hh USING ("MaHangHoa")
    ORDER BY s.tong_so_luong DESC, hh."MaHangHoa"
    LIMIT 20
)
SELECT
    (SELECT COUNT(*) FROM original_result) AS original_rows,
    (SELECT COUNT(*) FROM optimized_result) AS optimized_rows,
    NOT EXISTS (
        (SELECT * FROM original_result
         EXCEPT ALL
         SELECT * FROM optimized_result)
        UNION ALL
        (SELECT * FROM optimized_result
         EXCEPT ALL
         SELECT * FROM original_result)
    ) AS identical;
