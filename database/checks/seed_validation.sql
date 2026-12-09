-- 20B: Kiem tra du lieu mau ngay sau seed, truoc giao dich.
-- Dung psql -v ON_ERROR_STOP=1 -v demo_password=...

WITH kiem_tra AS (
    SELECT 'CHI_NHANH' AS ten_bang,
           COUNT(*) AS thuc_te, 5 AS du_kien
    FROM public."CHI_NHANH"

    UNION ALL
    SELECT 'KHO_HANG', COUNT(*), 5
    FROM public."KHO_HANG"

    UNION ALL
    SELECT 'DANH_MUC', COUNT(*), 10
    FROM public."DANH_MUC"

    UNION ALL
    SELECT 'HANG_HOA', COUNT(*), 100
    FROM public."HANG_HOA"

    UNION ALL
    SELECT 'NHA_CUNG_CAP', COUNT(*), 15
    FROM public."NHA_CUNG_CAP"

    UNION ALL
    SELECT 'LO_HANG', COUNT(*), 300
    FROM public."LO_HANG"

    UNION ALL
    SELECT 'VAI_TRO', COUNT(*), 5
    FROM public."VAI_TRO"

    UNION ALL
    SELECT 'TAI_KHOAN', COUNT(*), 30
    FROM public."TAI_KHOAN"

    UNION ALL
    SELECT 'KHACH_HANG', COUNT(*), 500
    FROM public."KHACH_HANG"

    UNION ALL
    SELECT 'DINH_MUC_TON_KHO', COUNT(*), 500
    FROM public."DINH_MUC_TON_KHO"
)
SELECT
    ten_bang AS "TenBang",
    thuc_te AS "ThucTe",
    du_kien AS "DuKien",
    CASE
        WHEN thuc_te = du_kien THEN 'PASS'
        ELSE 'FAIL'
    END AS "KetQua"
FROM kiem_tra;

-- Kiểm tra các lỗi dữ liệu mẫu

SELECT
    'Chi nhanh khong co dung 1 kho' AS "NoiDung",
    COUNT(*) AS "SoLoi"
FROM (
    SELECT cn."MaChiNhanh"
    FROM public."CHI_NHANH" cn
    LEFT JOIN public."KHO_HANG" kh
        ON cn."MaChiNhanh" = kh."MaChiNhanh"
    GROUP BY cn."MaChiNhanh"
    HAVING COUNT(kh."MaKho") <> 1
) AS loi

UNION ALL

SELECT 'Lo hang sai han su dung', COUNT(*)
FROM public."LO_HANG" lh
JOIN public."HANG_HOA" hh
    ON lh."MaHangHoa" = hh."MaHangHoa"
WHERE
    (hh."LoaiQuanLyHSD" = 'CO_HSD'
        AND lh."HanSuDung" IS NULL)
    OR
    (hh."LoaiQuanLyHSD" = 'KHONG_HSD'
        AND lh."HanSuDung" IS NOT NULL)

UNION ALL

SELECT 'Tai khoan sai phan bo chi nhanh', COUNT(*)
FROM public."TAI_KHOAN"
WHERE
    ("MaVaiTro" IN ('VT01', 'VT02')
        AND "MaChiNhanh" IS NOT NULL)
    OR
    ("MaVaiTro" IN ('VT03', 'VT04', 'VT05')
        AND "MaChiNhanh" IS NULL)

UNION ALL

SELECT 'Khach hang co diem khoi tao sai', COUNT(*)
FROM public."KHACH_HANG"
WHERE "SoDiemHienCo" IS DISTINCT FROM 0

UNION ALL

SELECT 'So dien thoai khach hang bi trung',
    COUNT(*) - COUNT(DISTINCT "SoDienThoai")
FROM public."KHACH_HANG"

UNION ALL

SELECT 'Dinh muc ton kho am', COUNT(*)
FROM public."DINH_MUC_TON_KHO"
WHERE "SoLuongTonToiThieu" < 0

UNION ALL

SELECT 'Thieu dinh muc ton kho', COUNT(*)
FROM public."CHI_NHANH" cn
CROSS JOIN public."HANG_HOA" hh
LEFT JOIN public."DINH_MUC_TON_KHO" dm
    ON dm."MaChiNhanh" = cn."MaChiNhanh"
    AND dm."MaHangHoa" = hh."MaHangHoa"
WHERE dm."MaHangHoa" IS NULL;

SELECT
    COUNT(*) AS "TongTaiKhoan",
    COUNT(DISTINCT "MatKhauHash") AS "SoHashKhacNhau",
    COUNT(*) FILTER (
        WHERE "MatKhauHash" =
            crypt(:'demo_password', "MatKhauHash")
    ) AS "SoMatKhauHopLe"
FROM public."TAI_KHOAN";

SELECT
    hh."LoaiQuanLyHSD",
    COUNT(*) AS "SoLuongLo",
    COUNT(lh."HanSuDung") AS "SoLoCoHSD"
FROM public."LO_HANG" lh
JOIN public."HANG_HOA" hh
    ON lh."MaHangHoa" = hh."MaHangHoa"
GROUP BY hh."LoaiQuanLyHSD";

SELECT
    COUNT(*) AS "TongSoLo",
    COUNT("HanSuDung") AS "SoLoCoHSD",
    COUNT(*) - COUNT("HanSuDung") AS "SoLoKhongHSD"
FROM public."LO_HANG";

SELECT
    "MaDanhMuc",
    "LoaiQuanLyHSD",
    COUNT(*) AS "SoLuong"
FROM public."HANG_HOA"
GROUP BY "MaDanhMuc", "LoaiQuanLyHSD"
ORDER BY "MaDanhMuc", "LoaiQuanLyHSD";

SELECT
    cn."MaChiNhanh",
    cn."TenChiNhanh",
    COUNT(dm."MaHangHoa") AS "SoDinhMuc"
FROM public."CHI_NHANH" cn
LEFT JOIN public."DINH_MUC_TON_KHO" dm
    ON cn."MaChiNhanh" = dm."MaChiNhanh"
GROUP BY
    cn."MaChiNhanh",
    cn."TenChiNhanh"
ORDER BY cn."MaChiNhanh";

SELECT "MaVaiTro", COUNT(*) AS "SoNhanVien"
FROM public."TAI_KHOAN" GROUP BY "MaVaiTro" ORDER BY "MaVaiTro";
