-- Q06 | Tồn thực tế, tồn có thể bán và cảnh báo dưới ngưỡng | FR-06, FR-08, UC-22, BR-12, DEC-53
-- Giữ cả cặp có định mức nhưng chưa nhập và cặp có tồn nhưng chưa đặt định mức.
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
FULL JOIN public."DINH_MUC_TON_KHO" AS dm USING ("MaChiNhanh", "MaHangHoa")
ORDER BY "MaChiNhanh", "MaHangHoa";

-- Q07 | Lô còn tồn sắp hết hạn | FR-09, BR-08, BR-11
-- Từ ngày mai đến ngày thứ 7. Lô hết hạn hôm nay đã bị loại theo BR-08.
WITH moc AS (
    SELECT (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')::date AS "HomNay"
)
SELECT k."MaChiNhanh", t."MaKho", t."MaHangHoa", h."TenHangHoa", t."MaLo",
       lo."HanSuDung", lo."HanSuDung" - moc."HomNay" AS "SoNgayConLai",
       sum(t."SoLuongTon") AS "SoLuongCon"
FROM public."TON_KHO" AS t
JOIN public."KHO_HANG" AS k USING ("MaKho")
JOIN public."LO_HANG" AS lo USING ("MaHangHoa", "MaLo")
JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
CROSS JOIN moc
WHERE t."SoLuongTon" > 0 AND h."LoaiQuanLyHSD" = 'CO_HSD'
  AND lo."HanSuDung" > moc."HomNay" AND lo."HanSuDung" <= moc."HomNay" + 7
GROUP BY k."MaChiNhanh", t."MaKho", t."MaHangHoa", h."TenHangHoa", t."MaLo",
         lo."HanSuDung", moc."HomNay"
ORDER BY lo."HanSuDung", t."MaKho", t."MaHangHoa", t."MaLo";

-- Q08 | Thứ tự đề xuất lần nhận của hàng đang kinh doanh | BR-08, BR-09, BR-10, DEC-49
-- Cùng hạn xét thời điểm nhận tại kho hiện tại, sau đó phá hòa bằng mã lần nhận.
SELECT t."MaKho", t."MaHangHoa", t."MaLo", t."MaLanNhan", lo."HanSuDung",
       t."ThoiGianNhan", t."SoLuongTon",
       row_number() OVER (
           PARTITION BY t."MaKho", t."MaHangHoa"
           ORDER BY lo."HanSuDung" NULLS LAST, t."ThoiGianNhan", t."MaLanNhan"
       ) AS "ThuTuDeXuat"
FROM public."TON_KHO" AS t
JOIN public."LO_HANG" AS lo USING ("MaHangHoa", "MaLo")
JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
WHERE t."SoLuongTon" > 0 AND h."TrangThai" = 'HOAT_DONG'
  AND (
      (h."LoaiQuanLyHSD" = 'KHONG_HSD' AND lo."HanSuDung" IS NULL)
      OR (h."LoaiQuanLyHSD" = 'CO_HSD'
          AND lo."HanSuDung" > (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Ho_Chi_Minh')::date)
  )
ORDER BY t."MaKho", t."MaHangHoa", "ThuTuDeXuat";

-- Q09 | Hàng đã xuất chuyển, chưa xác nhận nhận | UC-19, UC-20, BR-20, BR-21, BR-22
-- Theo dõi theo cặp chi nhánh và mặt hàng để tránh cộng chung các đơn vị tính.
SELECT nguon."MaChiNhanh" AS "MaChiNhanhGui", dich."MaChiNhanh" AS "MaChiNhanhNhan",
       ct."MaHangHoa", count(DISTINCT pc."MaPhieuChuyen") AS "SoPhieu",
       sum(ct."SoLuongThucGui") AS "SoLuongDaGui",
       min(pc."ThoiGianXuat") AS "LanXuatSomNhat"
FROM public."PHIEU_CHUYEN_KHO" AS pc
JOIN public."CHI_TIET_CHUYEN_KHO" AS ct USING ("MaPhieuChuyen")
JOIN public."KHO_HANG" AS nguon ON nguon."MaKho" = pc."MaKhoNguon"
JOIN public."KHO_HANG" AS dich ON dich."MaKho" = pc."MaKhoDich"
WHERE pc."ThoiGianXuat" IS NOT NULL AND pc."ThoiGianNhan" IS NULL
  AND ct."SoLuongThucGui" > 0
GROUP BY nguon."MaChiNhanh", dich."MaChiNhanh", ct."MaHangHoa"
ORDER BY "MaChiNhanhGui", "MaChiNhanhNhan", ct."MaHangHoa";

-- Q10 | Đối chiếu tồn từng lần nhận với sổ biến động | FR-07, BR-06, BR-07
-- Biến động đã mang dấu, gồm cả bút toán tăng ban đầu. Liệt kê lần nhận thiếu hoặc lệch.
SELECT t."MaKho", t."MaHangHoa", t."MaLo", t."MaLanNhan", t."SoLuongNhan", t."SoLuongTon",
       COALESCE(sum(bd."SoLuongBienDong") FILTER (WHERE bd."SoLuongBienDong" > 0), 0) AS "TongTang",
       COALESCE(sum(bd."SoLuongBienDong"), 0) AS "TonTheoSo"
FROM public."TON_KHO" AS t
LEFT JOIN public."BIEN_DONG_KHO" AS bd USING ("MaLanNhan")
GROUP BY t."MaLanNhan"
HAVING count(bd."MaBienDong") = 0
    OR COALESCE(sum(bd."SoLuongBienDong"), 0) <> t."SoLuongTon"
    OR COALESCE(sum(bd."SoLuongBienDong") FILTER (WHERE bd."SoLuongBienDong" > 0), 0) <> t."SoLuongNhan"
ORDER BY t."MaKho", t."MaHangHoa", t."MaLanNhan";
