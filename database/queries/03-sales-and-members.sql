-- Q11 | Doanh thu thực thu, hoàn tiền và thuần theo tháng/chi nhánh | FR-30, BR-26, BR-27, BR-39
-- Quy ước báo cáo: mỗi khoản ghi vào tháng hoàn tất nghiệp vụ tương ứng theo giờ Việt Nam.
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
GROUP BY cn."MaChiNhanh", cn."TenChiNhanh", "Thang"
ORDER BY "Thang", cn."MaChiNhanh";

-- Q12 | Ba hạng hàng bán chạy nhất theo chi nhánh | FR-30, BR-24, BR-36, BR-40
-- Xếp theo lượng bán thuần toàn kỳ, giữ đồng hạng và chỉ trừ lượt trả hoàn tất.
WITH tra_theo_dong AS (
    SELECT pt."MaHoaDonGoc", ct."MaChiTietHoaDonGoc", sum(ct."SoLuongTra") AS "SoLuongTra"
    FROM public."CHI_TIET_TRA_HANG" AS ct
    JOIN public."PHIEU_TRA_HANG" AS pt USING ("MaPhieuTra")
    WHERE pt."TrangThai" = 'HOAN_TAT'
    GROUP BY pt."MaHoaDonGoc", ct."MaChiTietHoaDonGoc"
), ban_theo_hang AS (
    SELECT hd."MaChiNhanh", ct."MaHangHoa", sum(ct."SoLuongBan") AS "LuongBan",
           sum(COALESCE(tra."SoLuongTra", 0)) AS "LuongTra"
    FROM public."CHI_TIET_HOA_DON" AS ct
    JOIN public."HOA_DON" AS hd USING ("MaHoaDon")
    JOIN public."THANH_TOAN" AS tt USING ("MaHoaDon")
    LEFT JOIN tra_theo_dong AS tra ON tra."MaChiTietHoaDonGoc" = ct."MaChiTietHoaDon"
                                 AND tra."MaHoaDonGoc" = hd."MaHoaDon"
    WHERE hd."TrangThai" = 'HOAN_TAT' AND tt."KetQuaThanhToan" = 'THANH_CONG'
    GROUP BY hd."MaChiNhanh", ct."MaHangHoa"
), xep_hang AS (
    SELECT b.*, b."LuongBan" - b."LuongTra" AS "LuongBanThuan",
           dense_rank() OVER (
               PARTITION BY b."MaChiNhanh" ORDER BY b."LuongBan" - b."LuongTra" DESC
           ) AS "Hang"
    FROM ban_theo_hang AS b
    WHERE b."LuongBan" > b."LuongTra"
)
SELECT x."MaChiNhanh", x."Hang", x."MaHangHoa", h."TenHangHoa",
       x."LuongBan", x."LuongTra", x."LuongBanThuan"
FROM xep_hang AS x
JOIN public."HANG_HOA" AS h USING ("MaHangHoa")
WHERE x."Hang" <= 3
ORDER BY x."MaChiNhanh", x."Hang", x."MaHangHoa";

-- Q13 | Theo dõi tiếp nhận trả hàng và hoàn tiền | FR-24, BR-36, BR-39, DEC-51
-- Đo 72 giờ tại lúc tiếp nhận. Phiếu chờ có thể hoàn tất sau mốc này.
SELECT hd."MaChiNhanh", pt."MaPhieuTra", pt."MaHoaDonGoc", pt."TrangThai",
       tt."ThoiGianThanhToan", pt."ThoiGianTiepNhan", pt."ThoiGianHoanTat",
       CASE WHEN tt."ThoiGianThanhToan" IS NOT NULL THEN
           pt."ThoiGianTiepNhan" - tt."ThoiGianThanhToan" BETWEEN interval '0 hours' AND interval '72 hours'
       END AS "TiepNhanTrongHan",
       tt."SoTienThanhToan" AS "ThucTraGoc",
       CASE WHEN pt."TrangThai" = 'HOAN_TAT' THEN pt."SoTienHoanLai" END AS "DaHoanTien"
FROM public."PHIEU_TRA_HANG" AS pt
JOIN public."HOA_DON" AS hd ON hd."MaHoaDon" = pt."MaHoaDonGoc"
LEFT JOIN public."THANH_TOAN" AS tt
       ON tt."MaHoaDon" = hd."MaHoaDon" AND tt."KetQuaThanhToan" = 'THANH_CONG'
ORDER BY pt."ThoiGianTiepNhan" DESC, pt."MaPhieuTra";

-- Q14 | Tìm hóa đơn thành viên có điểm tích sai lệch | FR-27, BR-30, BR-31, BR-35
-- So điểm tích gốc với phần nguyên của thực trả chia 10.000, kể cả thực trả bằng 0.
SELECT hd."MaChiNhanh", hd."MaHoaDon", hd."MaKhachHang", tt."SoTienThanhToan",
       floor(tt."SoTienThanhToan" / 10000) AS "DiemPhaiTich",
       COALESCE(ls."SoDiemThayDoi", 0) AS "DiemDaTich", ls."MaKhachHang" AS "MaKhachGhiDiem"
FROM public."HOA_DON" AS hd
JOIN public."THANH_TOAN" AS tt USING ("MaHoaDon")
LEFT JOIN public."LICH_SU_DIEM" AS ls
       ON ls."MaHoaDon" = hd."MaHoaDon" AND ls."LoaiBienDong" = 'TICH_DIEM'
WHERE hd."TrangThai" = 'HOAN_TAT' AND tt."KetQuaThanhToan" = 'THANH_CONG'
  AND hd."MaKhachHang" IS NOT NULL
  AND (
      COALESCE(ls."SoDiemThayDoi", 0) <> floor(tt."SoTienThanhToan" / 10000)
      OR (ls."MaLichSuDiem" IS NOT NULL AND ls."MaKhachHang" <> hd."MaKhachHang")
  )
ORDER BY hd."MaChiNhanh", hd."MaHoaDon";

-- Q15 | Tổng hợp điểm và đối chiếu số dư từng thành viên | FR-29, FR-32, BR-33, BR-35, BR-39
-- Dùng biến động có dấu và giả thiết sổ đầy đủ từ số dư khởi tạo 0.
SELECT kh."MaKhachHang", kh."SoDiemHienCo", count(ls."MaLichSuDiem") AS "SoBienDong",
       COALESCE(sum(ls."SoDiemThayDoi") FILTER (WHERE ls."LoaiBienDong" = 'TICH_DIEM'), 0) AS "DiemTich",
       -COALESCE(sum(ls."SoDiemThayDoi") FILTER (WHERE ls."LoaiBienDong" = 'SU_DUNG_DIEM'), 0) AS "DiemDung",
       COALESCE(sum(ls."SoDiemThayDoi") FILTER (WHERE ls."LoaiBienDong" = 'HOAN_DIEM'), 0) AS "DiemHoan",
       -COALESCE(sum(ls."SoDiemThayDoi") FILTER (WHERE ls."LoaiBienDong" = 'THU_HOI_DIEM'), 0) AS "DiemThuHoi",
       kh."SoDiemHienCo" - COALESCE(sum(ls."SoDiemThayDoi"), 0) AS "ChenhLechSoDu"
FROM public."KHACH_HANG" AS kh
LEFT JOIN public."LICH_SU_DIEM" AS ls USING ("MaKhachHang")
GROUP BY kh."MaKhachHang", kh."SoDiemHienCo"
ORDER BY abs(kh."SoDiemHienCo" - COALESCE(sum(ls."SoDiemThayDoi"), 0)) DESC, kh."MaKhachHang";
