-- Q16 | Hàng có giá cao hơn mức trung bình của các mặt hàng cùng danh mục | UC-10, FR-05, BR-04
-- Truy vấn con tương quan loại chính mặt hàng đang xét và chỉ dùng hàng hoạt động.
SELECT h."MaHangHoa", h."TenHangHoa", h."MaDanhMuc", h."GiaBan"
FROM public."HANG_HOA" AS h
WHERE h."TrangThai" = 'HOAT_DONG'
  AND h."GiaBan" > (
      SELECT avg(cung_nhom."GiaBan")
      FROM public."HANG_HOA" AS cung_nhom
      WHERE cung_nhom."MaDanhMuc" = h."MaDanhMuc"
        AND cung_nhom."MaHangHoa" <> h."MaHangHoa"
        AND cung_nhom."TrangThai" = 'HOAT_DONG'
  )
ORDER BY h."MaDanhMuc", h."GiaBan" DESC, h."MaHangHoa";

-- Q17 | Lượng nhập và đơn giá bình quân theo nhà cung cấp/mặt hàng | UC-15, BR-13, BR-14
-- Chỉ dùng phiếu đã xác nhận. Gia quyền theo số lượng ở từng dòng nhập.
SELECT ncc."MaNhaCungCap", ncc."TenNhaCungCap", hh."MaHangHoa", hh."TenHangHoa",
       count(DISTINCT pn."MaPhieuNhap") AS "SoPhieuNhap",
       sum(ct."SoLuongNhap") AS "TongLuongNhap",
       round(sum(ct."SoLuongNhap" * ct."GiaNhap") / NULLIF(sum(ct."SoLuongNhap"), 0), 2)
           AS "DonGiaNhapBinhQuan"
FROM public."PHIEU_NHAP" AS pn
JOIN public."NHA_CUNG_CAP" AS ncc USING ("MaNhaCungCap")
JOIN public."CHI_TIET_PHIEU_NHAP" AS ct USING ("MaPhieuNhap")
JOIN public."HANG_HOA" AS hh USING ("MaHangHoa")
WHERE pn."TrangThai" = 'HOAN_TAT'
GROUP BY ncc."MaNhaCungCap", ncc."TenNhaCungCap", hh."MaHangHoa", hh."TenHangHoa"
ORDER BY ncc."MaNhaCungCap", hh."MaHangHoa";

-- Q18 | Truy vết lô và lần nhận đã phân bổ cho hóa đơn | FR-07, BR-07, BR-17, DEC-49
-- Mỗi dòng là một phân bổ. Hiển thị liên kết nguồn ở kho đã bán.
SELECT hd."MaChiNhanh", hd."MaHoaDon", ct."MaChiTietHoaDon",
       ct."MaHangHoa" AS "MaHangBan", t."MaHangHoa" AS "MaHangLanNhan",
       t."MaKho", t."MaLo", t."MaLanNhan", lo."HanSuDung", t."ThoiGianNhan",
       pb."SoLuongPhanBo", t."MaChiTietNhap", t."MaChiTietChuyen",
       t."MaChiTietTra", t."MaLanNhanGoc"
FROM public."HOA_DON" AS hd
JOIN public."CHI_TIET_HOA_DON" AS ct USING ("MaHoaDon")
JOIN public."PHAN_BO_BAN_HANG" AS pb USING ("MaChiTietHoaDon")
JOIN public."TON_KHO" AS t USING ("MaLanNhan")
JOIN public."LO_HANG" AS lo ON lo."MaHangHoa" = t."MaHangHoa" AND lo."MaLo" = t."MaLo"
WHERE hd."TrangThai" = 'HOAN_TAT'
ORDER BY hd."MaHoaDon", ct."MaChiTietHoaDon", t."MaLanNhan";

-- Q19 | Nghĩa vụ tiền cần đối soát hoặc xác minh | BR-28, DR-19, DEC-52
-- Giữ nghĩa vụ chưa xác định tiền hoặc đã giao tiền nhưng nghiệp vụ còn mở.
SELECT ds."MaChiNhanh", ds."MaDoiSoat", ds."MaHoaDon", ds."MaPhieuTra",
       ds."LoaiGiaoDich", ds."SoTienGiaoDich", ds."TrangThaiTien",
       ds."TrangThaiNghiepVu", ds."ThoiGianCapNhat",
       CURRENT_TIMESTAMP - ds."ThoiGianKhoiTao" AS "TuoiHoSo"
FROM public."DOI_SOAT_GIAO_DICH" AS ds
WHERE ds."TrangThaiNghiepVu" = 'CHO_DOI_SOAT'
   OR ds."TrangThaiTien" = 'CHUA_XAC_DINH'
   OR (
       ds."TrangThaiTien" = 'DA_THUC_HIEN'
       AND ds."TrangThaiNghiepVu" IN ('CHUA_XU_LY', 'DANG_XU_LY')
   )
ORDER BY ds."ThoiGianKhoiTao", ds."MaDoiSoat";

-- Q20 | Sai lệch kiểm đếm chuyển kho theo dòng và lô | BR-23, DEC-50
-- Ưu tiên lần đếm chốt. Nếu chưa chốt, xem lần gần nhất để theo dõi.
SELECT pc."MaPhieuChuyen", pc."MaKhoNguon", pc."MaKhoDich",
       ct."MaChiTietChuyen", ct."MaHangHoa", ct."MaLo",
       ct."SoLuongThucGui", ct."SoLuongThucNhan", dem."MaLanKiemDem",
       ct."MaLanKiemDemChot" IS NOT NULL AS "DaChotLanDem",
       dem."SoLuongKiemDem", dem."SoLuongKiemDem" - ct."SoLuongThucGui" AS "ChenhLechLucDem",
       cl."SoLuongThatThoat", cl."TrangThaiXuLy"
FROM public."PHIEU_CHUYEN_KHO" AS pc
JOIN public."CHI_TIET_CHUYEN_KHO" AS ct USING ("MaPhieuChuyen")
LEFT JOIN public."CHENH_LECH_CHUYEN_KHO" AS cl USING ("MaChiTietChuyen")
LEFT JOIN LATERAL (
    SELECT kd."MaLanKiemDem", kd."SoLuongKiemDem"
    FROM public."KIEM_DEM_CHUYEN_KHO" AS kd
    WHERE kd."MaChiTietChuyen" = ct."MaChiTietChuyen"
      AND (ct."MaLanKiemDemChot" IS NULL OR kd."MaLanKiemDem" = ct."MaLanKiemDemChot")
    ORDER BY kd."ThoiGianKiemDem" DESC, kd."MaLanKiemDem" DESC
    LIMIT 1
) AS dem ON true
WHERE pc."ThoiGianXuat" IS NOT NULL
  AND (cl."MaChenhLech" IS NOT NULL OR dem."SoLuongKiemDem" <> ct."SoLuongThucGui")
ORDER BY pc."MaPhieuChuyen", ct."MaChiTietChuyen";
