EXPLAIN (ANALYZE, BUFFERS)
SELECT
    h."MaChiNhanh",
    date_trunc('month', h."ThoiGianLap") AS thang,
    count(DISTINCT h."MaHoaDon") AS so_hoa_don,
    sum(d."SoLuongBan" * d."DonGiaBan") AS tong_gia_tri
FROM public."HOA_DON" h
JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
GROUP BY 1, 2;
