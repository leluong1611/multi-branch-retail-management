-- PostgreSQL 17 | Database thử riêng đã migration và nạp seed.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_return_test(_[a-z0-9]+)*$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_return_test.';
    END IF;
END $$;

\if :{?return_verify}
DO $$
BEGIN
    IF (SELECT count(*) FROM public."PHIEU_TRA_HANG" WHERE "MaHoaDonGoc" = 'RT-RACE') <> 1
       OR NOT EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-RACE-A'
                      AND "TrangThai" = 'DA_TIEP_NHAN' AND "ThoiGianHoanTat" IS NULL)
       OR (SELECT count(*) FROM public."NHAT_KY_HE_THONG"
           WHERE "LoaiHanhDong" = 'TIEP_NHAN_TRA_HANG' AND "MaDoiTuong" IN ('RT-RACE-A','RT-RACE-B')) <> 1 THEN
        RAISE EXCEPTION 'Sai kết quả tiếp nhận đồng thời.';
    END IF;
END $$;
\echo OK - concurrent intake created one return and one audit row
\else

BEGIN ISOLATION LEVEL READ COMMITTED;
SET LOCAL statement_timeout = '30s';
INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
VALUES ('HH086','RT-LOT-A',NULL),
       ('HH001','RT-LOT-B',(clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + 30);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
VALUES ('RT-IN','KH01','NCC01','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (20901,'RT-IN','HH086','RT-LOT-A',2,1000), (20902,'RT-IN','HH086','RT-LOT-A',30,1000),
       (20903,'RT-IN','HH001','RT-LOT-B',8,1000);
CALL public.sp_xac_nhan_nhap_hang('RT-IN','NV008');
INSERT INTO public."KHACH_HANG" ("MaKhachHang","HoTen","SoDienThoai","NgayDangKy","SoDiemHienCo")
VALUES ('RT-MEMBER','Thành viên kiểm thử trả','0000400901',clock_timestamp(),50),
       ('RT-LOW','Thành viên thiếu điểm','0000400902',clock_timestamp(),0);
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","SoDiemSuDung","TrangThai")
SELECT id,'CN01','NV018',member,clock_timestamp(),points,'DA_LAP'
FROM (VALUES ('RT-GUEST',NULL,0), ('RT-MEMBER','RT-MEMBER',10), ('RT-ZERO','RT-MEMBER',20),
             ('RT-LOW','RT-LOW',0), ('RT-OLD',NULL,0), ('RT-DRAFT',NULL,0), ('RT-RACE',NULL,0),
             ('RT-ENDED',NULL,0)) AS v(id,member,points);
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (20901,'RT-GUEST','HH086',3,5000), (20902,'RT-GUEST','HH001',1,5000),
       (20903,'RT-MEMBER','HH086',1,22000), (20904,'RT-ZERO','HH086',1,2000),
       (20905,'RT-LOW','HH086',1,30000), (20906,'RT-OLD','HH086',1,0),
       (20907,'RT-DRAFT','HH086',1,0), (20908,'RT-RACE','HH086',1,0),
       (20909,'RT-ENDED','HH086',1,0);

SELECT format('CALL public.sp_khoi_tao_thu_tien_ban(%L,%L,%L,%s,%L,NULL,NULL);',bill,'NV018',req,amount,'TIEN_MAT')
FROM (VALUES ('RT-GUEST','09000000-0000-0000-0000-000000000001',20000),
             ('RT-MEMBER','09000000-0000-0000-0000-000000000002',21000),
             ('RT-LOW','09000000-0000-0000-0000-000000000005',30000)) AS v(bill,req,amount) \gexec
SELECT format('CALL public.sp_ghi_nhan_thu_tien_ban(%L,%L,%L,%L,%s,clock_timestamp(),%L);',
    bill,req,'NV018','DA_THUC_HIEN',amount,'{"tham_chieu":"FIXTURE-RETURN"}')
FROM (VALUES ('RT-GUEST','09000000-0000-0000-0000-000000000001',20000),
             ('RT-MEMBER','09000000-0000-0000-0000-000000000002',21000),
             ('RT-LOW','09000000-0000-0000-0000-000000000005',30000)) AS v(bill,req,amount) \gexec
SELECT format('CALL public.sp_hoan_tat_ban_hang(%L,%L,%L);',bill,'NV018',req)
FROM (VALUES ('RT-GUEST','09000000-0000-0000-0000-000000000001'),
             ('RT-MEMBER','09000000-0000-0000-0000-000000000002'),
             ('RT-LOW','09000000-0000-0000-0000-000000000005'),
             ('RT-ZERO',NULL), ('RT-OLD',NULL), ('RT-RACE',NULL), ('RT-ENDED',NULL)) AS v(bill,req)
ORDER BY (bill = 'RT-GUEST') DESC, bill \gexec

-- Fixture thử thời hạn và hao hụt điểm sau khi mua. Chỉ dịch mốc đồng hồ trong database thử.
ALTER TABLE public."HOA_DON" DISABLE TRIGGER trg_bao_ve_hoa_don;
UPDATE public."HOA_DON"
SET "ThoiGianLap" = "ThoiGianLap" - age, "ThoiGianHoanTat" = "ThoiGianHoanTat" - age
FROM (VALUES ('RT-LOW',interval '71 hours'), ('RT-OLD',interval '73 hours')) AS v(bill,age)
WHERE "MaHoaDon" = bill;
ALTER TABLE public."HOA_DON" ENABLE TRIGGER trg_bao_ve_hoa_don;
UPDATE public."THANH_TOAN" SET "ThoiGianThanhToan" = "ThoiGianThanhToan" - age
FROM (VALUES ('RT-LOW',interval '71 hours'), ('RT-OLD',interval '73 hours')) AS v(bill,age)
WHERE "MaHoaDon" = bill;
UPDATE public."KHACH_HANG" SET "SoDiemHienCo" = 0 WHERE "MaKhachHang" IN ('RT-LOW','RT-MEMBER');
UPDATE public."LO_HANG" SET "HanSuDung" = (clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date
WHERE "MaHangHoa" = 'HH001' AND "MaLo" = 'RT-LOT-B';

\if :{?return_setup}
COMMIT;
\echo OK - fixture for two-session return intake
\else
CREATE FUNCTION pg_temp.return_input(bill text) RETURNS jsonb LANGUAGE sql STABLE AS $$
    SELECT jsonb_agg(jsonb_build_object('dong_ban',pb."MaChiTietHoaDon",'lan_nhan_goc',pb."MaLanNhan",
        'so_luong',pb."SoLuongPhanBo",'tinh_trang','NGUYEN_VEN') ORDER BY pb."MaChiTietHoaDon",pb."MaLanNhan")
    FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."CHI_TIET_HOA_DON" AS d USING ("MaChiTietHoaDon")
    WHERE d."MaHoaDon" = bill
$$;
CREATE FUNCTION pg_temp.expect_error(sql text, state text, fragment text DEFAULT '') RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Expected failure: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state OR (fragment <> '' AND strpos(SQLERRM, fragment) = 0) THEN RAISE; END IF;
END $$;

CREATE TEMP TABLE return_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));
CREATE TEMP TABLE return_snapshot AS
SELECT (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaLanNhan") FROM public."TON_KHO" AS t) AS stock,
       (SELECT jsonb_agg(to_jsonb(b) ORDER BY "MaBienDong") FROM public."BIEN_DONG_KHO" AS b) AS ledger,
       (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaThanhToan") FROM public."THANH_TOAN" AS t) AS payment,
       (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaDoiSoat") FROM public."DOI_SOAT_GIAO_DICH" AS t) AS reconciliation,
       (SELECT jsonb_agg(to_jsonb(k) ORDER BY "MaKhachHang") FROM public."KHACH_HANG" AS k) AS members,
       (SELECT jsonb_agg(to_jsonb(l) ORDER BY "MaLichSuDiem") FROM public."LICH_SU_DIEM" AS l) AS points,
       (SELECT jsonb_agg(to_jsonb(h) ORDER BY "MaHoaDon") FROM public."HOA_DON" AS h) AS sales;

SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-DRAFT','NV018','Kiểm thử','[{"dong_ban":20907,"lan_nhan_goc":1,"so_luong":1,"tinh_trang":"NGUYEN_VEN"}]')$q$,'55000','đã hoàn tất');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV019','Kiểm thử',pg_temp.return_input('RT-GUEST'))$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV008','Kiểm thử',pg_temp.return_input('RT-GUEST'))$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV018','Kiểm thử',pg_temp.return_input('RT-GUEST') - 2)$q$,'22023','đủ số lượng');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV018','Kiểm thử',jsonb_set(pg_temp.return_input('RT-GUEST'),'{2,so_luong}','2'))$q$,'22023','đủ số lượng');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV018','Kiểm thử',jsonb_set(pg_temp.return_input('RT-GUEST'),'{2,tinh_trang}','"DA_MO"'))$q$,'22023','tình trạng');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-GUEST','NV018','Kiểm thử',jsonb_set(pg_temp.return_input('RT-GUEST'),'{2,lan_nhan_goc}',pg_temp.return_input('RT-GUEST')->0->'lan_nhan_goc'))$q$,'22023','lần nhận');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-FAIL','RT-OLD','NV018','Kiểm thử',pg_temp.return_input('RT-OLD'))$q$,'55000','72 giờ');
INSERT INTO return_checks VALUES ('Invalid multi-line intake leaves no records', (
    SELECT NOT EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-FAIL')
       AND NOT EXISTS (SELECT 1 FROM public."CHI_TIET_TRA_HANG" WHERE "MaPhieuTra" = 'RT-FAIL')
       AND NOT EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'RT-FAIL')
));

-- Dòng 20901 bán từ hai lần nhận. Lần đầu tách một đơn vị nguyên vẹn và một đơn vị lỗi.
CALL public.sp_tiep_nhan_tra_hang('RT-GUEST-RET','RT-GUEST','NV018','Đã kiểm hàng và xác nhận lỗi',
    jsonb_set(pg_temp.return_input('RT-GUEST'),'{0,so_luong}','1') ||
    jsonb_build_array(pg_temp.return_input('RT-GUEST')->0 || '{"so_luong":1,"tinh_trang":"LOI_XAC_NHAN"}'::jsonb));
CALL public.sp_tiep_nhan_tra_hang('RT-MEMBER-RET','RT-MEMBER','NV018','Hàng còn nguyên vẹn',pg_temp.return_input('RT-MEMBER'));
CALL public.sp_tiep_nhan_tra_hang('RT-ZERO-RET','RT-ZERO','NV018','Hàng còn nguyên vẹn',pg_temp.return_input('RT-ZERO'));
CALL public.sp_tiep_nhan_tra_hang('RT-LOW-RET','RT-LOW','NV018','Hàng còn nguyên vẹn',pg_temp.return_input('RT-LOW'));
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-LOW-RET','RT-LOW','NV018','Gửi lại',pg_temp.return_input('RT-LOW'))$q$,'55000','đã có phiếu');
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-LOW-OTHER','RT-LOW','NV018','Gửi lại',pg_temp.return_input('RT-LOW'))$q$,'55000','đã có phiếu');
-- Nạp ảnh chụp phiếu lịch sử để kiểm tra chặn trả lần hai.
SELECT EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public."PHIEU_TRA_HANG"'::regclass AND tgname = 'trg_bao_ve_phieu_tra') AS return_guards \gset
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" DISABLE TRIGGER trg_bao_ve_phieu_tra;
\endif
INSERT INTO public."PHIEU_TRA_HANG" ("MaPhieuTra","MaHoaDonGoc","MaNVTiepNhan","ThoiGianTiepNhan","ThoiGianHoanTat","LyDoTraHang","SoTienHoanLai","TrangThai")
VALUES ('RT-PAST-RETURN','RT-ENDED','NV018',clock_timestamp(),clock_timestamp(),'Fixture hoàn tất cũ',0,'HOAN_TAT');
\if :return_guards
ALTER TABLE public."PHIEU_TRA_HANG" ENABLE TRIGGER trg_bao_ve_phieu_tra;
\endif
SELECT pg_temp.expect_error($q$CALL public.sp_tiep_nhan_tra_hang('RT-ENDED-NEW','RT-ENDED','NV018','Trả lần hai',pg_temp.return_input('RT-ENDED'))$q$,'55000','đã có phiếu');

SAVEPOINT before_intake;
CALL public.sp_tiep_nhan_tra_hang('RT-ROLL','RT-RACE','NV018','Hàng còn nguyên vẹn',pg_temp.return_input('RT-RACE'));
ROLLBACK TO before_intake;
INSERT INTO return_checks VALUES ('Rollback removes the accepted return and audit', (
    SELECT NOT EXISTS (SELECT 1 FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-ROLL')
       AND NOT EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'RT-ROLL')
));

INSERT INTO return_checks VALUES
('Guest, mixed conditions and expired lot classified per original receipt', (
    SELECT (SELECT "SoTienHoanLai" FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-GUEST-RET') = 20000
       AND count(*) = 4 AND sum(pb."SoLuongTra") = 4 AND sum(pb."SoLuongNhapLai") = 2
       AND bool_and(pb."SoLuongNhapLai" = CASE WHEN d."TinhTrangHangHoa" = 'LOI_XAC_NHAN' OR t."MaLo" = 'RT-LOT-B'
                                             THEN 0 ELSE pb."SoLuongTra" END)
    FROM public."CHI_TIET_TRA_HANG" AS d JOIN public."PHAN_BO_TRA_HANG" AS pb USING ("MaChiTietTra")
    JOIN public."TON_KHO" AS t ON t."MaLanNhan" = pb."MaLanNhanGoc"
    WHERE d."MaPhieuTra" = 'RT-GUEST-RET')),
('Member amounts come from successful payment and real point history', (
    SELECT "SoTienHoanLai" = 21000 AND "SoDiemHoanLai" = 10 AND "SoDiemThuHoi" = 2 AND "TrangThai" = 'DA_TIEP_NHAN'
    FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-MEMBER-RET')),
('Zero payment returns only used points', (
    SELECT "SoTienHoanLai" = 0 AND "SoDiemHoanLai" = 20 AND "SoDiemThuHoi" = 0
    FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra" = 'RT-ZERO-RET')),
('Hour 71 accepted with insufficient points and original timestamp retained', (
    SELECT p."TrangThai" = 'CHO_QUAN_LY' AND p."MaQuanLyDuyet" IS NULL AND p."ThoiGianHoanTat" IS NULL
       AND p."SoDiemThuHoi" = 3 AND p."SoDiemHoanLai" = 0
       AND p."ThoiGianTiepNhan" - h."ThoiGianHoanTat" BETWEEN interval '71 hours' AND interval '72 hours'
       AND p."ThoiGianTiepNhan" <= clock_timestamp()
    FROM public."PHIEU_TRA_HANG" AS p JOIN public."HOA_DON" AS h ON h."MaHoaDon" = p."MaHoaDonGoc"
    WHERE p."MaPhieuTra" = 'RT-LOW-RET')),
('Four intake audits; no refund, stock, or customer balance effects', (
    SELECT count(*) = 4
       AND s.stock IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaLanNhan") FROM public."TON_KHO" AS t)
       AND s.ledger IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(b) ORDER BY "MaBienDong") FROM public."BIEN_DONG_KHO" AS b)
       AND s.payment IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaThanhToan") FROM public."THANH_TOAN" AS t)
       AND s.reconciliation IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(t) ORDER BY "MaDoiSoat") FROM public."DOI_SOAT_GIAO_DICH" AS t)
       AND s.members IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(k) ORDER BY "MaKhachHang") FROM public."KHACH_HANG" AS k)
       AND s.points IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(l) ORDER BY "MaLichSuDiem") FROM public."LICH_SU_DIEM" AS l)
       AND s.sales IS NOT DISTINCT FROM (SELECT jsonb_agg(to_jsonb(h) ORDER BY "MaHoaDon") FROM public."HOA_DON" AS h)
    FROM return_snapshot AS s CROSS JOIN public."NHAT_KY_HE_THONG" AS j
    WHERE j."LoaiHanhDong" = 'TIEP_NHAN_TRA_HANG' AND j."MaDoiTuong" LIKE 'RT-%'
    GROUP BY s.stock,s.ledger,s.payment,s.reconciliation,s.members,s.points,s.sales)),
('Migration 009, 35 tables, invoker and no PUBLIC', (
    SELECT p.prokind = 'p' AND NOT p.prosecdef AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) WHERE grantee = 0)
       AND (SELECT count(*) FROM pg_tables WHERE schemaname = 'public') = 35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version = 9)
    FROM pg_proc AS p WHERE p.oid = 'public.sp_tiep_nhan_tra_hang(text,text,text,text,jsonb)'::regprocedure));
TABLE return_checks;
ROLLBACK;
\echo OK - return intake checks and expected failures
\endif
\endif
