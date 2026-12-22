WITH old_result AS (
    SELECT
        h."MaChiNhanh",
        date_trunc('month', h."ThoiGianLap") AS thang,
        count(DISTINCT h."MaHoaDon") AS so_hoa_don,
        sum(d."SoLuongBan" * d."DonGiaBan") AS tong_gia_tri
    FROM public."HOA_DON" h
    JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
    GROUP BY 1, 2
),
new_result AS (
    SELECT
        h."MaChiNhanh",
        date_trunc('month', h."ThoiGianLap") AS thang,
        count(*) AS so_hoa_don,
        sum(ct.tong_gia_tri) AS tong_gia_tri
    FROM public."HOA_DON" h
    JOIN (
        SELECT
            "MaHoaDon",
            sum("SoLuongBan" * "DonGiaBan") AS tong_gia_tri
        FROM public."CHI_TIET_HOA_DON"
        GROUP BY "MaHoaDon"
    ) ct USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
    GROUP BY 1, 2
)
SELECT
    (SELECT count(*) FROM old_result) AS old_rows,
    (SELECT count(*) FROM new_result) AS new_rows,
    NOT EXISTS (
        (SELECT * FROM old_result EXCEPT SELECT * FROM new_result)
        UNION ALL
        (SELECT * FROM new_result EXCEPT SELECT * FROM old_result)
    ) AS identical;
