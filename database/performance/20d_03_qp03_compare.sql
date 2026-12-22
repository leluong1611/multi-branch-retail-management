\set ON_ERROR_STOP on

WITH original_result AS (
    SELECT
        h."MaChiNhanh",
        h."MaHoaDon",
        SUM(d."SoLuongBan" * d."DonGiaBan") AS tong_tien,
        DENSE_RANK() OVER (
            PARTITION BY h."MaChiNhanh"
            ORDER BY SUM(d."SoLuongBan" * d."DonGiaBan") DESC
        ) AS thu_hang
    FROM public."HOA_DON" h
    JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
    GROUP BY h."MaChiNhanh", h."MaHoaDon"
),
optimized_result AS (
    SELECT
        h."MaChiNhanh",
        h."MaHoaDon",
        ds.tong_tien,
        DENSE_RANK() OVER (
            PARTITION BY h."MaChiNhanh"
            ORDER BY ds.tong_tien DESC
        ) AS thu_hang
    FROM (
        SELECT
            "MaHoaDon",
            SUM("SoLuongBan" * "DonGiaBan") AS tong_tien
        FROM public."CHI_TIET_HOA_DON"
        GROUP BY "MaHoaDon"
    ) ds
    JOIN public."HOA_DON" h USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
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
