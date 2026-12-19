\set ON_ERROR_STOP on
BEGIN READ ONLY;
DO $$
BEGIN
    IF inet_server_port() IS DISTINCT FROM 55441 OR current_database() NOT LIKE 'multi_branch_retail_restore_%' THEN
        RAISE EXCEPTION 'Restore validation requires the isolated restore target';
    END IF;
    IF NOT EXISTS (SELECT FROM public.v_mat_hang_dang_kinh_doanh WHERE "MaHangHoa"='HH086')
       OR NOT EXISTS (
           SELECT FROM public.v_tong_hop_ton_kho
           WHERE "MaChiNhanh"='CN01' AND "MaHangHoa"='HH086' AND "TonThucTe">0
             AND "TonCoTheBan"=public.fn_ton_co_the_ban('CN01','HH086')
       )
       OR public.fn_tinh_diem_thuong(10000)<>1
       OR NOT EXISTS (SELECT FROM public.v_doanh_thu_chi_nhanh WHERE "MaChiNhanh"='CN01' AND "ThucThu">0)
       OR NOT EXISTS (SELECT FROM public."HOA_DON" WHERE "MaHoaDon"='SEC013-SALE' AND "TrangThai"='HOAN_TAT')
       OR NOT EXISTS (SELECT FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra"='SEC013-RET' AND "TrangThai"='HOAN_TAT')
       OR NOT EXISTS (SELECT FROM public."LICH_SU_DIEM" WHERE "MaHoaDon"='SEC013-SALE')
       OR EXISTS (SELECT FROM public."THANH_TOAN" WHERE "MaHoaDon"='SEC013-COMP')
       OR EXISTS (SELECT FROM public."NHAT_KY_HE_THONG" WHERE "DuLieuTruoc" ? 'MatKhauHash' OR "DuLieuSau" ? 'MatKhauHash')
    THEN RAISE EXCEPTION 'Expected restored inventory, reports, sales, returns, points or audit did not match'; END IF;
END $$;
SELECT 'OK: catalogue, stock view/function, revenue, sale, return, points and audit';
ROLLBACK;
