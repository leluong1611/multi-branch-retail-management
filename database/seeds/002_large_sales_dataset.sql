-- 20D-01: Bo du lieu giao dich lon de do hieu nang.
-- Chay SAU migrations va seeds/001_master_data.sql tren database thu rieng.
-- Tao 10.000 hoa don DA_LAP, moi hoa don 10 dong (100.000 dong chi tiet).
-- Khong gia lap thanh toan, xuat kho, tich diem hay trang thai HOAN_TAT.
-- Co the chay lai an toan: chi bo sung hoa don/dong chua co theo tien to PERF20D.

\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path TO pg_catalog, public;

DO $$
BEGIN
    IF current_database() NOT LIKE '%test%' AND current_database() NOT LIKE '%perf%' THEN
        RAISE EXCEPTION 'Chi duoc chay tren database thu co ten chua test hoac perf; database hien tai: %',
            current_database();
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public."CHI_NHANH" WHERE "MaChiNhanh" = 'CN01')
       OR NOT EXISTS (SELECT 1 FROM public."HANG_HOA" WHERE "MaHangHoa" = 'HH001')
       OR NOT EXISTS (SELECT 1 FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'KH0001') THEN
        RAISE EXCEPTION 'Thieu master seed 20B. Hay chay migrations va 001_master_data.sql truoc.';
    END IF;
    IF EXISTS (SELECT 1 FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'PERF20D-HD-%'
               AND "TrangThai" <> 'DA_LAP') THEN
        RAISE EXCEPTION 'Prefix PERF20D da co hoa don khong o DA_LAP; dung de tranh ghi de du lieu.';
    END IF;
END;
$$;

WITH nhan_vien AS (
    SELECT DISTINCT ON ("MaChiNhanh")
        "MaChiNhanh", "MaNhanVien"
    FROM public."TAI_KHOAN"
    WHERE "MaVaiTro" = 'VT05'
      AND "TrangThai" = 'HOAT_DONG'
      AND "MaChiNhanh" IS NOT NULL
    ORDER BY "MaChiNhanh", "MaNhanVien"
),
du_lieu AS (
    SELECT
        gs AS stt,
        'CN' || lpad((((gs - 1) % 5) + 1)::text, 2, '0') AS ma_chi_nhanh,
        ('KH' || lpad((((gs - 1) % 500) + 1)::text, 4, '0')) AS ma_khach_hang,
        clock_timestamp()
          - (((gs - 1) % 365) * interval '1 day')
          - ((gs % 86400) * interval '1 second') AS thoi_gian_lap
    FROM generate_series(1, 10000) AS gs
)
INSERT INTO public."HOA_DON"
    ("MaHoaDon", "MaChiNhanh", "MaNhanVien", "MaKhachHang",
     "ThoiGianLap", "ThoiGianHoanTat", "SoDiemSuDung", "TrangThai")
SELECT
    'PERF20D-HD-' || lpad(d.stt::text, 6, '0'),
    d.ma_chi_nhanh,
    nv."MaNhanVien",
    CASE WHEN d.stt % 10 = 0 THEN NULL ELSE d.ma_khach_hang END,
    d.thoi_gian_lap,
    NULL,
    0,
    'DA_LAP'
FROM du_lieu d
JOIN nhan_vien nv ON nv."MaChiNhanh" = d.ma_chi_nhanh
ON CONFLICT ("MaHoaDon") DO NOTHING;

-- Moi hoa don co 10 mat hang khac nhau. Gia ban duoc chup tu HANG_HOA.
INSERT INTO public."CHI_TIET_HOA_DON"
    ("MaHoaDon", "MaHangHoa", "SoLuongBan", "DonGiaBan")
SELECT
    hd."MaHoaDon",
    hh."MaHangHoa",
    1 + ((n.dong % 4)::integer),
    hh."GiaBan"
FROM public."HOA_DON" hd
CROSS JOIN generate_series(1, 10) AS n(dong)
JOIN public."HANG_HOA" hh
  ON hh."MaHangHoa" = 'HH' || lpad((((substring(hd."MaHoaDon" from 12)::integer - 1) * 7 + n.dong * 13) % 100 + 1)::text, 3, '0')
WHERE hd."MaHoaDon" LIKE 'PERF20D-HD-%'
  AND NOT EXISTS (
      SELECT 1
      FROM public."CHI_TIET_HOA_DON" d
      WHERE d."MaHoaDon" = hd."MaHoaDon"
  );

DO $$
DECLARE
    v_hoa_don bigint;
    v_chi_tiet bigint;
    v_loi bigint;
BEGIN
    SELECT count(*) INTO v_hoa_don
    FROM public."HOA_DON"
    WHERE "MaHoaDon" LIKE 'PERF20D-HD-%';

    SELECT count(*) INTO v_chi_tiet
    FROM public."CHI_TIET_HOA_DON" d
    JOIN public."HOA_DON" h USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%';

    SELECT count(*) INTO v_loi
    FROM public."HOA_DON" h
    LEFT JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
    WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
    GROUP BY h."MaHoaDon"
    HAVING count(d."MaChiTietHoaDon") <> 10;

    IF v_hoa_don <> 10000 OR v_chi_tiet <> 100000 OR v_loi IS NOT NULL THEN
        RAISE EXCEPTION 'Sai quy mo dataset: hoa_don=%, chi_tiet=%, invoice_lech_dong=%',
            v_hoa_don, v_chi_tiet, coalesce(v_loi, 0);
    END IF;
END;
$$;

COMMIT;

ANALYZE public."HOA_DON";
ANALYZE public."CHI_TIET_HOA_DON";
ANALYZE public."HANG_HOA";
