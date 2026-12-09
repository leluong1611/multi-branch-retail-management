\set ON_ERROR_STOP on

SELECT
    "LoaiDoiTuong",
    "LoaiHanhDong",
    COUNT(*) AS so_nhat_ky
FROM public."NHAT_KY_HE_THONG"
GROUP BY 1, 2
ORDER BY 1, 2;

SELECT COUNT(*) AS tong_nhat_ky
FROM public."NHAT_KY_HE_THONG";

SELECT COUNT(*) AS so_nhat_ky_lo_mat_khau
FROM public."NHAT_KY_HE_THONG"
WHERE "DuLieuTruoc" ? 'MatKhauHash'
   OR "DuLieuSau" ? 'MatKhauHash';

SELECT
    "MaDoiTuong",
    "LoaiHanhDong",
    "DuLieuSau"
FROM public."NHAT_KY_HE_THONG"
WHERE "LoaiDoiTuong" = 'TAI_KHOAN'
ORDER BY "MaNhatKy"
LIMIT 3;
