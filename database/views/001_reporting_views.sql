-- V01 | Mặt hàng đang kinh doanh và quan hệ danh mục trực tiếp | FR-03, FR-04, FR-05
CREATE OR REPLACE VIEW public.v_mat_hang_dang_kinh_doanh
WITH (security_invoker = true) AS
SELECT h."MaHangHoa", h."TenHangHoa", dm."MaDanhMuc", dm."TenDanhMuc",
       dm."MaDanhMucCha", cha."TenDanhMuc" AS "TenDanhMucCha",
       h."DonViTinh", h."GiaBan", h."TrangThai"
FROM public."HANG_HOA" AS h
JOIN public."DANH_MUC" AS dm USING ("MaDanhMuc")
LEFT JOIN public."DANH_MUC" AS cha ON cha."MaDanhMuc" = dm."MaDanhMucCha"
WHERE h."TrangThai" = 'HOAT_DONG';

-- V02 | Tồn theo chi nhánh và mặt hàng, cùng định mức | Q06, FR-06, FR-08, DEC-53
CREATE OR REPLACE VIEW public.v_tong_hop_ton_kho
WITH (security_invoker = true) AS
WITH ton AS (
    SELECT k."MaChiNhanh", t."MaHangHoa",
           sum(t."SoLuongTon") AS "TonThucTe",
           sum(t."SoLuongTon") FILTER (
               WHERE h."TrangThai" = 'HOAT_DONG'
                 AND (
                     (h."LoaiQuanLyHSD" = 'KHONG_HSD' AND lo."HanSuDung" IS NULL)
                     OR (h."LoaiQuanLyHSD" = 'CO_HSD'
                         AND lo."HanSuDung" > (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')::date)
                 )
           ) AS "TonCoTheBan"
    FROM public."TON_KHO" AS t
    JOIN public."KHO_HANG" AS k USING ("MaKho")
    JOIN public."LO_HANG" AS lo USING ("MaHangHoa", "MaLo")
    JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
    GROUP BY k."MaChiNhanh", t."MaHangHoa"
)
SELECT "MaChiNhanh", "MaHangHoa", COALESCE(ton."TonThucTe", 0) AS "TonThucTe",
       COALESCE(ton."TonCoTheBan", 0) AS "TonCoTheBan",
       dm."SoLuongTonToiThieu",
       COALESCE(ton."TonCoTheBan", 0) < dm."SoLuongTonToiThieu" AS "DuoiDinhMuc"
FROM ton
FULL JOIN public."DINH_MUC_TON_KHO" AS dm USING ("MaChiNhanh", "MaHangHoa");

-- V03 | Doanh thu và hoàn tiền theo tháng hoàn tất tại Việt Nam | Q11, FR-30, BR-26, BR-27, BR-39
CREATE OR REPLACE VIEW public.v_doanh_thu_chi_nhanh
WITH (security_invoker = true) AS
WITH dong_tien AS (
    SELECT hd."MaChiNhanh", hd."ThoiGianHoanTat" AS "ThoiDiem",
           tt."SoTienThanhToan" AS "ThucThu", 0::numeric AS "HoanTien",
           1 AS "SoHoaDon", 0 AS "SoPhieuTra"
    FROM public."HOA_DON" AS hd
    JOIN public."THANH_TOAN" AS tt USING ("MaHoaDon")
    WHERE hd."TrangThai" = 'HOAN_TAT' AND tt."KetQuaThanhToan" = 'THANH_CONG'
    UNION ALL
    SELECT hd."MaChiNhanh", pt."ThoiGianHoanTat", 0::numeric, pt."SoTienHoanLai", 0, 1
    FROM public."PHIEU_TRA_HANG" AS pt
    JOIN public."HOA_DON" AS hd ON hd."MaHoaDon" = pt."MaHoaDonGoc"
    JOIN public."THANH_TOAN" AS tt ON tt."MaHoaDon" = hd."MaHoaDon"
    WHERE pt."TrangThai" = 'HOAN_TAT' AND hd."TrangThai" = 'HOAN_TAT'
      AND tt."KetQuaThanhToan" = 'THANH_CONG'
)
SELECT cn."MaChiNhanh", cn."TenChiNhanh",
       date_trunc('month', dt."ThoiDiem" AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS "Thang",
       sum(dt."SoHoaDon") AS "SoHoaDon", sum(dt."SoPhieuTra") AS "SoPhieuTra",
       sum(dt."ThucThu") AS "ThucThu", sum(dt."HoanTien") AS "HoanTien",
       sum(dt."ThucThu" - dt."HoanTien") AS "DoanhThuThuan"
FROM dong_tien AS dt
JOIN public."CHI_NHANH" AS cn USING ("MaChiNhanh")
GROUP BY cn."MaChiNhanh", cn."TenChiNhanh", "Thang";

REVOKE ALL ON TABLE public.v_mat_hang_dang_kinh_doanh,
    public.v_tong_hop_ton_kho, public.v_doanh_thu_chi_nhanh FROM PUBLIC;
