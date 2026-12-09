-- 20D-01: Kiem tra dataset giao dich lon. Chi doc du lieu.
\set ON_ERROR_STOP on
DO $$
DECLARE v_hoa_don bigint; v_chi_tiet bigint; v_invoice_lech bigint; v_orphan bigint; v_thanh_toan bigint;
BEGIN
 IF current_database() NOT LIKE '%test%' AND current_database() NOT LIKE '%perf%' THEN
  RAISE EXCEPTION 'Chi chay validation tren database thu test/perf.';
 END IF;
 SELECT count(*) INTO v_hoa_don FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'PERF20D-HD-%';
 SELECT count(*) INTO v_chi_tiet FROM public."CHI_TIET_HOA_DON" d JOIN public."HOA_DON" h USING ("MaHoaDon") WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%';
 SELECT count(*) INTO v_invoice_lech FROM (
  SELECT h."MaHoaDon" FROM public."HOA_DON" h LEFT JOIN public."CHI_TIET_HOA_DON" d USING ("MaHoaDon")
  WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%' GROUP BY h."MaHoaDon" HAVING count(d."MaChiTietHoaDon") <> 10
 ) x;
 SELECT count(*) INTO v_orphan FROM public."CHI_TIET_HOA_DON" d
 LEFT JOIN public."HOA_DON" h USING ("MaHoaDon") LEFT JOIN public."HANG_HOA" hh USING ("MaHangHoa")
 WHERE d."MaHoaDon" LIKE 'PERF20D-HD-%' AND (h."MaHoaDon" IS NULL OR hh."MaHangHoa" IS NULL);
 SELECT count(*) INTO v_thanh_toan FROM public."THANH_TOAN" tt JOIN public."HOA_DON" h USING ("MaHoaDon") WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%';
 IF v_hoa_don <> 10000 OR v_chi_tiet <> 100000 OR v_invoice_lech <> 0 OR v_orphan <> 0 OR v_thanh_toan <> 0 THEN
  RAISE EXCEPTION 'FAIL: hoa_don=%, chi_tiet=%, invoice_lech=%, orphan=%, thanh_toan=%', v_hoa_don, v_chi_tiet, v_invoice_lech, v_orphan, v_thanh_toan;
 END IF;
 IF EXISTS (SELECT 1 FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'PERF20D-HD-%' AND ("TrangThai" <> 'DA_LAP' OR "ThoiGianHoanTat" IS NOT NULL)) THEN
  RAISE EXCEPTION 'FAIL: Dataset co hoa don khong o trang thai DA_LAP.';
 END IF;
 RAISE NOTICE 'PASS: 10,000 invoices; 100,000 invoice lines; exactly 10 lines/invoice; no orphan rows; no payment records.';
END;
$$;
SELECT 'HOA_DON' AS bang, count(*) AS so_ban_ghi FROM public."HOA_DON" WHERE "MaHoaDon" LIKE 'PERF20D-HD-%'
UNION ALL
SELECT 'CHI_TIET_HOA_DON', count(*) FROM public."CHI_TIET_HOA_DON" d JOIN public."HOA_DON" h USING ("MaHoaDon") WHERE h."MaHoaDon" LIKE 'PERF20D-HD-%'
ORDER BY bang;
