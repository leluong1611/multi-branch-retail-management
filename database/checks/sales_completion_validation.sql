-- PostgreSQL 17, chạy trên database thử đã migration và nạp seed.
\set ON_ERROR_STOP on
DO $$
BEGIN
    IF current_database() !~ '^multi_branch_retail_sale_test(_[a-z0-9]+)?$' THEN
        RAISE EXCEPTION 'Dùng database thử multi_branch_retail_sale_test.';
    END IF;
END $$;

\if :{?sale_verify}
CALL public.sp_hoan_tat_ban_hang('SB-ST-A','NV018','08000000-0000-0000-0000-000000000008');
CALL public.sp_hoan_tat_ban_hang('SB-PT-A','NV018','08000000-0000-0000-0000-000000000010');
DO $$
BEGIN
    IF (SELECT count(*) FROM public."THANH_TOAN"
        WHERE "MaHoaDon" IN ('SB-ST-A','SB-PT-A') AND "KetQuaThanhToan" = 'THANH_CONG') <> 2
       OR EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" IN ('SB-ST-B','SB-PT-B','SB-ROLL','SB-LATE-ROLL'))
       OR (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'SB-RACE') IS DISTINCT FROM 2
       OR (SELECT count(*) FROM public."NHAT_KY_HE_THONG"
           WHERE "MaDoiTuong" IN ('SB-ST-A','SB-PT-A') AND "LoaiHanhDong" = 'HOAN_TAT_BAN_HANG') <> 2
       OR (SELECT "SoLuongTon" FROM public."TON_KHO" WHERE "MaChiTietNhap" = 20806) IS DISTINCT FROM 1
       OR (SELECT count(*) FROM public."DOI_SOAT_GIAO_DICH"
            WHERE "MaHoaDon" IN ('SB-ST-B','SB-PT-B','SB-ROLL','SB-LATE-ROLL') AND "TrangThaiTien" = 'DA_THUC_HIEN'
              AND "TrangThaiNghiepVu" = 'CHO_DOI_SOAT') <> 4
       OR (SELECT count(*) FROM public."HOA_DON" WHERE "MaHoaDon" IN ('SB-ST-B','SB-PT-B','SB-ROLL','SB-LATE-ROLL')
           AND "TrangThai" = 'DA_LAP') <> 4
       OR EXISTS (SELECT 1 FROM public."CHI_TIET_HOA_DON" AS d JOIN public."PHAN_BO_BAN_HANG" USING ("MaChiTietHoaDon")
                  WHERE d."MaHoaDon" IN ('SB-ROLL','SB-LATE-ROLL'))
       OR EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = 'SB-LATE-ROLL')
       OR EXISTS (SELECT 1 FROM public."BIEN_DONG_KHO" WHERE "MaChiTietHoaDon" IN (20806,20807,20814))
       OR (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'SB-LIMIT') IS DISTINCT FROM 2147483647
       OR (SELECT sum("SoLuongTon") FROM public."TON_KHO" WHERE "MaLo" = 'SB-A' AND "MaKho" = 'KH01') IS DISTINCT FROM 19::bigint
       OR EXISTS (SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" IN ('SB-ROLL','SB-LATE-ROLL')) THEN
        RAISE EXCEPTION 'Sai kết quả tranh chấp hoặc rollback sau thu tiền.';
    END IF;
END $$;
\echo OK - stock race, points race, and committed evidence after failed sale
\else

BEGIN;
SET LOCAL statement_timeout = '25s';
CREATE FUNCTION pg_temp.sale_uuid(id integer) RETURNS uuid LANGUAGE sql IMMUTABLE
AS $$ SELECT ('08000000-0000-0000-0000-' || lpad(id::text,12,'0'))::uuid $$;
CREATE FUNCTION pg_temp.expect_error(sql text, state text, fragment text DEFAULT '') RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE sql;
    RAISE SQLSTATE 'XX000' USING MESSAGE = 'Expected failure: ' || sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> state OR (fragment <> '' AND strpos(SQLERRM, fragment) = 0) THEN RAISE; END IF;
END $$;

INSERT INTO public."LO_HANG" ("MaHangHoa","MaLo","HanSuDung")
SELECT item, lot, (clock_timestamp() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date + days
FROM (VALUES ('HH001','SB-LATE',30), ('HH001','SB-EARLY',10), ('HH003','SB-EXPIRED',0),
             ('HH086','SB-A',NULL), ('HH089','SB-R',NULL), ('HH086','SB-P',NULL),
             ('HH091','SB-TRANSIT',NULL)) AS v(item,lot,days);
INSERT INTO public."PHIEU_NHAP" ("MaPhieuNhap","MaKho","MaNhaCungCap","MaNhanVien","ThoiGianLap","TrangThai")
SELECT id,kho,'NCC01',nv,clock_timestamp(),'DA_LAP'
FROM (VALUES ('SB-IMPORT-LATE','KH01','NV008'), ('SB-IMPORT-EARLY','KH01','NV008'), ('SB-IMPORT-CN02','KH02','NV010')) AS v(id,kho,nv);
INSERT INTO public."CHI_TIET_PHIEU_NHAP" ("MaChiTietNhap","MaPhieuNhap","MaHangHoa","MaLo","SoLuongNhap","GiaNhap")
VALUES (20801,'SB-IMPORT-LATE','HH001','SB-LATE',5,1000),
       (20802,'SB-IMPORT-EARLY','HH001','SB-EARLY',2,1000),
       (20803,'SB-IMPORT-EARLY','HH001','SB-EARLY',3,1000),
       (20804,'SB-IMPORT-LATE','HH003','SB-EXPIRED',10,1000),
       (20805,'SB-IMPORT-LATE','HH086','SB-A',20,1000),
       (20806,'SB-IMPORT-LATE','HH089','SB-R',5,1000),
       (20807,'SB-IMPORT-CN02','HH086','SB-P',5,1000),
       (20808,'SB-IMPORT-LATE','HH091','SB-TRANSIT',1,1000);
CALL public.sp_xac_nhan_nhap_hang('SB-IMPORT-LATE','NV008');
CALL public.sp_xac_nhan_nhap_hang('SB-IMPORT-EARLY','NV008');
CALL public.sp_xac_nhan_nhap_hang('SB-IMPORT-CN02','NV010');

INSERT INTO public."PHIEU_CHUYEN_KHO" ("MaPhieuChuyen","MaKhoNguon","MaKhoDich","MaNVLap","ThoiGianLap","TrangThai")
VALUES ('SB-TRANSFER','KH01','KH02','NV008',clock_timestamp(),'DA_LAP');
INSERT INTO public."CHI_TIET_CHUYEN_KHO" ("MaChiTietChuyen","MaPhieuChuyen","MaHangHoa","MaLo","SoLuongYeuCau")
VALUES (20801,'SB-TRANSFER','HH091','SB-TRANSIT',1);
CALL public.sp_xac_nhan_xuat_chuyen('SB-TRANSFER','NV008');
-- Fixture bất nhất mô phỏng lần nhận được ghi quá sớm khi phiếu vẫn đang chuyển.
INSERT INTO public."TON_KHO" ("MaKho","MaHangHoa","MaLo","ThoiGianNhan","SoLuongNhan","SoLuongTon","MaChiTietChuyen")
VALUES ('KH02','HH091','SB-TRANSIT',clock_timestamp(),1,1,20801);

INSERT INTO public."KHACH_HANG" ("MaKhachHang","HoTen","SoDienThoai","NgayDangKy","SoDiemHienCo")
VALUES ('SB-MEMBER','Thành viên kiểm thử','0000400801',clock_timestamp(),100),
       ('SB-RACE','Thành viên tranh chấp','0000400802',clock_timestamp(),10),
       ('SB-LIMIT','Thành viên kiểm thử giới hạn','0000400803',clock_timestamp(),2147483647);
INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","SoDiemSuDung","TrangThai")
SELECT id,cn,nv,member,clock_timestamp(),points,'DA_LAP'
FROM (VALUES ('SB-GUEST','CN01','NV018',NULL,0), ('SB-MEMBER','CN01','NV018','SB-MEMBER',10),
             ('SB-ZERO','CN01','NV018','SB-MEMBER',25), ('SB-EXPIRED','CN01','NV018',NULL,0),
             ('SB-MISMATCH','CN01','NV018',NULL,0), ('SB-ROLL','CN01','NV018',NULL,0),
             ('SB-ST-A','CN01','NV018',NULL,0), ('SB-ST-B','CN01','NV018',NULL,0),
             ('SB-PT-A','CN01','NV018','SB-RACE',8), ('SB-PT-B','CN02','NV019','SB-RACE',8),
             ('SB-IN-TRANSIT','CN02','NV019',NULL,0), ('SB-LATE-ROLL','CN01','NV018','SB-LIMIT',0)) AS v(id,cn,nv,member,points);
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (20801,'SB-GUEST','HH001',4,5000), (20802,'SB-MEMBER','HH086',2,13000),
       (20803,'SB-ZERO','HH086',1,2500), (20804,'SB-EXPIRED','HH003',1,0),
       (20805,'SB-MISMATCH','HH086',1,15000), (20806,'SB-ROLL','HH086',1,10000),
       (20807,'SB-ROLL','HH003',1,5000), (20808,'SB-ST-A','HH089',4,3000),
       (20809,'SB-ST-B','HH089',4,3000), (20810,'SB-PT-A','HH086',1,1800),
       (20811,'SB-PT-B','HH086',1,1800), (20812,'SB-IN-TRANSIT','HH091',1,0),
       (20813,'SB-GUEST','HH001',2,5000), (20814,'SB-LATE-ROLL','HH086',1,10000);

\if :{?sale_setup}
COMMIT;
-- psql chạy từng CALL ở giao dịch riêng, để giao dịch hoàn tất hỏng cũng giữ được bằng chứng.
SELECT format('CALL public.sp_khoi_tao_thu_tien_ban(%L,%L,%L,%s,%L,NULL,NULL);',
    id,nv,pg_temp.sale_uuid(n),amount,'TIEN_MAT')
FROM (VALUES ('SB-ROLL','NV018',6,15000), ('SB-ST-A','NV018',8,12000), ('SB-ST-B','NV018',9,12000),
             ('SB-PT-A','NV018',10,1000), ('SB-PT-B','NV019',11,1000), ('SB-LATE-ROLL','NV018',14,10000)) AS v(id,nv,n,amount) \gexec
SELECT format('CALL public.sp_ghi_nhan_thu_tien_ban(%L,%L,%L,%L,%s,clock_timestamp(),%L);',
    id,pg_temp.sale_uuid(n),nv,'DA_THUC_HIEN',amount,'{"tham_chieu":"FIXTURE-RACE"}')
FROM (VALUES ('SB-ROLL','NV018',6,15000), ('SB-ST-A','NV018',8,12000), ('SB-ST-B','NV018',9,12000),
             ('SB-PT-A','NV018',10,1000), ('SB-PT-B','NV019',11,1000), ('SB-LATE-ROLL','NV018',14,10000)) AS v(id,nv,n,amount) \gexec
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-ROLL','NV018',pg_temp.sale_uuid(6))$q$,'P0001','Không đủ tồn');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-LATE-ROLL','NV018',pg_temp.sale_uuid(14))$q$,'22003');
\echo OK - committed race fixture and expected sale rollback after receipt of money
\else

CREATE TEMP TABLE sale_checks (test text PRIMARY KEY, ok boolean CHECK (ok IS TRUE));
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV019',pg_temp.sale_uuid(1))$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV003',pg_temp.sale_uuid(1))$q$,'42501');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV018',pg_temp.sale_uuid(1))$q$,'P0001','bằng chứng');
CALL public.sp_khoi_tao_thu_tien_ban('SB-GUEST','NV018',pg_temp.sale_uuid(1),30000,'TIEN_MAT',NULL,NULL);
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV018',pg_temp.sale_uuid(1))$q$,'P0001','bằng chứng');
SELECT pg_temp.expect_error($q$UPDATE public."HOA_DON" SET "MaKhachHang"='SB-MEMBER' WHERE "MaHoaDon"='SB-GUEST'$q$,'55000');
SELECT pg_temp.expect_error($q$UPDATE public."HOA_DON" SET "TrangThai"='HOAN_TAT',"ThoiGianHoanTat"=clock_timestamp() WHERE "MaHoaDon"='SB-GUEST'$q$,'55000');
SELECT pg_temp.expect_error($q$UPDATE public."CHI_TIET_HOA_DON" SET "DonGiaBan"=1 WHERE "MaChiTietHoaDon"=20801$q$,'55000');
SELECT pg_temp.expect_error($q$UPDATE public."CHI_TIET_HOA_DON" SET "MaHoaDon"='SB-GUEST' WHERE "MaChiTietHoaDon"=20802$q$,'55000');
SELECT pg_temp.expect_error($q$DELETE FROM public."CHI_TIET_HOA_DON" WHERE "MaChiTietHoaDon"=20801$q$,'55000');
SELECT pg_temp.expect_error($q$INSERT INTO public."CHI_TIET_HOA_DON" ("MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan") VALUES ('SB-GUEST','HH086',1,1)$q$,'55000');
CALL public.sp_ghi_nhan_thu_tien_ban('SB-GUEST',pg_temp.sale_uuid(1),'NV018',
    'DA_THUC_HIEN',30000,clock_timestamp(),'{"tham_chieu":"FIXTURE-GUEST"}');
UPDATE public."HANG_HOA" SET "GiaBan" = 123456 WHERE "MaHangHoa" = 'HH001';
CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV018',pg_temp.sale_uuid(1));
CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV018',pg_temp.sale_uuid(1));
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-GUEST','NV018',pg_temp.sale_uuid(2))$q$,'P0001','đã hoàn tất');

CALL public.sp_khoi_tao_thu_tien_ban('SB-MEMBER','NV018',pg_temp.sale_uuid(2),25000,'CHUYEN_KHOAN',NULL,NULL);
CALL public.sp_ghi_nhan_thu_tien_ban('SB-MEMBER',pg_temp.sale_uuid(2),'NV018',
    'DA_THUC_HIEN',25000,clock_timestamp(),'{"tham_chieu":"FIXTURE-MEMBER"}');
CALL public.sp_hoan_tat_ban_hang('SB-MEMBER','NV018',pg_temp.sale_uuid(2));
CALL public.sp_hoan_tat_ban_hang('SB-MEMBER','NV018',pg_temp.sale_uuid(2));
CALL public.sp_hoan_tat_ban_hang('SB-ZERO','NV018');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-EXPIRED','NV018')$q$,'P0001','Không đủ tồn');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-IN-TRANSIT','NV019')$q$,'P0001','Không đủ tồn');

CALL public.sp_khoi_tao_thu_tien_ban('SB-MISMATCH','NV018',pg_temp.sale_uuid(5),15000,'TIEN_MAT',NULL,NULL);
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('SB-MISMATCH',pg_temp.sale_uuid(5),'NV018','DA_THUC_HIEN',13000,clock_timestamp(),'{"tham_chieu":"FIXTURE"}')$q$,'22023');
CALL public.sp_ghi_nhan_thu_tien_ban('SB-MISMATCH',pg_temp.sale_uuid(5),'NV018',
    'CHUA_XAC_DINH',13000,clock_timestamp(),'{"tham_chieu":"FIXTURE-AMOUNT"}');
SELECT pg_temp.expect_error($q$CALL public.sp_hoan_tat_ban_hang('SB-MISMATCH','NV018',pg_temp.sale_uuid(5))$q$,'P0001','bằng chứng');
SELECT pg_temp.expect_error($q$CALL public.sp_ghi_nhan_thu_tien_ban('SB-MISMATCH',pg_temp.sale_uuid(5),'NV003','THAT_BAI',0,NULL,'{"tham_chieu":"CONTRADICTORY"}')$q$,'55000');
SELECT pg_temp.expect_error($q$CALL public.sp_khoi_tao_thu_tien_ban('SB-MISMATCH','NV018',pg_temp.sale_uuid(50),15000,'TIEN_MAT',NULL,NULL)$q$,'55000');

INSERT INTO sale_checks VALUES
('Guest sale uses historical price and completes once', (
    SELECT count(*) = 1 AND bool_and(tt."SoTienThanhToan" = 30000 AND ds."TrangThaiNghiepVu" = 'HOAN_TAT')
       AND (SELECT count(*) FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong" = 'SB-GUEST') = 1
       AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = 'SB-GUEST')
    FROM public."THANH_TOAN" AS tt JOIN public."DOI_SOAT_GIAO_DICH" AS ds USING ("MaDoiSoat")
    WHERE tt."MaHoaDon" = 'SB-GUEST' AND tt."KetQuaThanhToan" = 'THANH_CONG')),
('FEFO then FIFO across two receipts of the same lot', (
    SELECT jsonb_object_agg(t."MaChiTietNhap", pb."SoLuongPhanBo") FILTER (WHERE pb."MaChiTietHoaDon" = 20801)
           = '{"20802":2,"20803":2}'::jsonb
       AND jsonb_object_agg(t."MaChiTietNhap", pb."SoLuongPhanBo") FILTER (WHERE pb."MaChiTietHoaDon" = 20813)
           = '{"20801":1,"20803":1}'::jsonb
    FROM public."PHAN_BO_BAN_HANG" AS pb JOIN public."TON_KHO" AS t USING ("MaLanNhan")
    WHERE pb."MaChiTietHoaDon" IN (20801,20813))),
('Point debit and single trigger award use actual paid amount', (
    SELECT jsonb_object_agg("LoaiBienDong","SoDiemThayDoi") = '{"SU_DUNG_DIEM":-10,"TICH_DIEM":2}'::jsonb
       AND count(*) = 2 AND (SELECT "SoDiemHienCo" FROM public."KHACH_HANG" WHERE "MaKhachHang" = 'SB-MEMBER') = 67
    FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = 'SB-MEMBER')),
('Zero payment has no receipt, method or award', (
    SELECT count(*) = 1 AND bool_and("SoTienThanhToan" = 0 AND "PhuongThucThanhToan" IS NULL AND "MaDoiSoat" IS NULL)
       AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" = 'SB-ZERO' AND "LoaiBienDong" = 'TICH_DIEM')
       AND NOT EXISTS (SELECT 1 FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaHoaDon" = 'SB-ZERO')
    FROM public."THANH_TOAN" WHERE "MaHoaDon" = 'SB-ZERO' AND "KetQuaThanhToan" = 'THANH_CONG')),
('Wrong amount retained separately and blocks further collection', (
    SELECT "TrangThaiTien" = 'CHUA_XAC_DINH' AND "SoTienGiaoDich" = 15000 AND "ThoiGianThucHien" IS NULL
       AND "BangChungDoiSoat" -> -1 -> 'so_tien_thuc_nhan' = '13000'::jsonb
       AND NOT EXISTS (SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon" = 'SB-MISMATCH')
    FROM public."DOI_SOAT_GIAO_DICH" WHERE "MaHoaDon" = 'SB-MISMATCH')),
('Every sale allocation has matching signed movement', NOT EXISTS (
    SELECT 1 FROM public."PHAN_BO_BAN_HANG" AS pb LEFT JOIN public."BIEN_DONG_KHO" AS b
    USING ("MaChiTietHoaDon","MaLanNhan") WHERE pb."MaChiTietHoaDon" BETWEEN 20801 AND 20813
      AND (b."SoLuongBienDong" IS DISTINCT FROM -pb."SoLuongPhanBo" OR b."LoaiBienDong" <> 'XUAT_BAN'))),
('008 and restricted invoker routines', (
    SELECT count(*) = 4 AND bool_and(NOT p.prosecdef AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
       AND NOT EXISTS (SELECT 1 FROM aclexplode(coalesce(p.proacl, acldefault('f',p.proowner))) WHERE grantee = 0))
       AND (SELECT count(*) FROM pg_tables WHERE schemaname = 'public') = 35
       AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version = 8)
    FROM pg_proc AS p WHERE p.oid IN (
        'public.sp_hoan_tat_ban_hang(text,text,uuid)'::regprocedure,
        'public.sp_ghi_nhan_thu_tien_ban(text,uuid,text,text,numeric,timestamptz,jsonb)'::regprocedure,
        'public.fn_bao_ve_noi_dung_hoa_don()'::regprocedure,
        'public.fn_tich_diem_khi_hoan_tat_ban()'::regprocedure)));
-- Ghi trực tiếp từng phần để mỗi lớp kiểm tra được thực thi độc lập.
SELECT pg_temp.expect_error($q$
    INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","ThoiGianLap","ThoiGianHoanTat","TrangThai")
    VALUES ('SB-DIRECT-INSERT','CN01','NV018',statement_timestamp(),statement_timestamp(),'HOAN_TAT')
$q$,'55000','Không được tạo');
INSERT INTO public."THANH_TOAN" ("MaHoaDon","SoTienThanhToan","PhuongThucThanhToan","ThoiGianThanhToan","KetQuaThanhToan")
VALUES ('SB-ROLL',15000,'TIEN_MAT',clock_timestamp(),'THANH_CONG');
SELECT pg_temp.expect_error($q$UPDATE public."HOA_DON" SET "TrangThai"='HOAN_TAT',"ThoiGianHoanTat"=clock_timestamp()
    WHERE "MaHoaDon"='SB-ROLL'$q$,'55000','Thanh toán không khớp');

INSERT INTO public."HOA_DON" ("MaHoaDon","MaChiNhanh","MaNhanVien","MaKhachHang","ThoiGianLap","SoDiemSuDung","TrangThai")
VALUES ('SB-DIRECT','CN01','NV018','SB-MEMBER',clock_timestamp(),10,'DA_LAP');
INSERT INTO public."CHI_TIET_HOA_DON" ("MaChiTietHoaDon","MaHoaDon","MaHangHoa","SoLuongBan","DonGiaBan")
VALUES (20815,'SB-DIRECT','HH086',1,1000);
SELECT clock_timestamp() AS direct_time \gset
INSERT INTO public."THANH_TOAN" ("MaHoaDon","SoTienThanhToan","PhuongThucThanhToan","ThoiGianThanhToan","KetQuaThanhToan")
VALUES ('SB-DIRECT',500,'TIEN_MAT',:'direct_time','THANH_CONG');
SELECT format('UPDATE public."HOA_DON" SET "TrangThai"=''HOAN_TAT'',"ThoiGianHoanTat"=%L WHERE "MaHoaDon"=''SB-DIRECT''',
    :'direct_time') AS direct_update \gset
SELECT pg_temp.expect_error(:'direct_update','55000','Thanh toán không khớp');
UPDATE public."THANH_TOAN" SET "SoTienThanhToan"=0,"PhuongThucThanhToan"=NULL WHERE "MaHoaDon"='SB-DIRECT';
SELECT pg_temp.expect_error(:'direct_update','55000','Phân bổ bán');
INSERT INTO public."PHAN_BO_BAN_HANG" ("MaChiTietHoaDon","MaLanNhan","SoLuongPhanBo")
SELECT 20815,"MaLanNhan",2 FROM public."TON_KHO" WHERE "MaChiTietNhap"=20805;
SELECT pg_temp.expect_error(:'direct_update','55000','Phân bổ bán');
UPDATE public."PHAN_BO_BAN_HANG" SET "SoLuongPhanBo"=1 WHERE "MaChiTietHoaDon"=20815;
SELECT pg_temp.expect_error(:'direct_update','55000','biến động kho');
INSERT INTO public."BIEN_DONG_KHO" ("MaChiTietHoaDon","MaLanNhan","LoaiBienDong","SoLuongBienDong","ThoiGianBienDong")
SELECT 20815,"MaLanNhan",'XUAT_BAN',-2,:'direct_time' FROM public."TON_KHO" WHERE "MaChiTietNhap"=20805;
SELECT pg_temp.expect_error(:'direct_update','55000','biến động kho');
UPDATE public."BIEN_DONG_KHO" SET "SoLuongBienDong"=-1 WHERE "MaChiTietHoaDon"=20815;
SELECT pg_temp.expect_error(:'direct_update','55000','Số dư tồn');
UPDATE public."TON_KHO" SET "SoLuongTon"="SoLuongTon"-1 WHERE "MaChiTietNhap"=20805;
SELECT pg_temp.expect_error(:'direct_update','55000','Lịch sử điểm');
INSERT INTO public."LICH_SU_DIEM" ("MaHoaDon","MaKhachHang","LoaiBienDong","SoDiemThayDoi","ThoiGianBienDong")
VALUES ('SB-DIRECT','SB-RACE','SU_DUNG_DIEM',-10,:'direct_time');
SELECT pg_temp.expect_error(:'direct_update','55000','Lịch sử điểm');
UPDATE public."LICH_SU_DIEM" SET "MaKhachHang"='SB-MEMBER',"SoDiemThayDoi"=-9 WHERE "MaHoaDon"='SB-DIRECT';
SELECT pg_temp.expect_error(:'direct_update','55000','Lịch sử điểm');
INSERT INTO sale_checks VALUES ('Direct writes never complete or award points', (
    SELECT count(*) = 2 AND bool_and("TrangThai" = 'DA_LAP')
       AND NOT EXISTS (SELECT 1 FROM public."LICH_SU_DIEM" WHERE "MaHoaDon" IN ('SB-DIRECT','SB-ROLL') AND "LoaiBienDong"='TICH_DIEM')
    FROM public."HOA_DON" WHERE "MaHoaDon" IN ('SB-DIRECT','SB-ROLL')
));
TABLE sale_checks;
ROLLBACK;
\echo OK - sale validations and expected failures
\endif
\endif
