"""PostgreSQL 17, clustered test only. Each check starts a real psql login."""

import argparse
import json
import subprocess
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", required=True, type=int)
    parser.add_argument("--cluster-id", required=True)
    parser.add_argument("--bootstrap", default="retail_test_bootstrap")
    args = parser.parse_args()
    if args.port == 5432:
        parser.error("Use the isolated cluster's non-default port.")
    db = "multi_branch_retail_security_test"
    fixture = Path(__file__).with_name("security_permissions_fixture.sql")
    passed = []

    def call(login, *, sql=None, file=None):
        cmd = ["psql", "-X", "-w", "-qAt", "-h", "127.0.0.1", "-p", str(args.port), "-U", login,
               "-d", db, "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
        cmd += ["-c", sql] if file is None else ["-f", str(file)]
        return subprocess.run(cmd, capture_output=True, encoding="utf-8", timeout=30)

    def ok(label, login, sql, expected=None):
        run = call(login, sql=sql)
        value = run.stdout.strip()
        if run.returncode or (expected is not None and value != expected):
            raise RuntimeError(f"{label}: {run.stderr or repr(value)}")
        passed.append(label)
        print("OK", label, flush=True)
        return value

    def denied(label, login, sql, sqlstate="42501"):
        run = call(login, sql=sql)
        if run.returncode == 0 or f"ERROR:  {sqlstate}:" not in run.stderr:
            raise RuntimeError(f"{label}: {run.stderr or run.stdout}")
        passed.append(label)
        print("OK denied", label, flush=True)

    admin = args.bootstrap
    seller, seller2 = "sec013_seller", "sec013_seller2"
    wh, wh2, manager = "sec013_warehouse", "sec013_warehouse2", "sec013_manager"
    report, chain, auditor = "sec013_report", "sec013_chain", "sec013_auditor"
    ok("isolated PostgreSQL 17, migration 013", admin, f"""
        SELECT (current_database()='{db}' AND inet_server_port()={args.port}
            AND current_setting('server_version_num')::int BETWEEN 170000 AND 179999
            AND EXISTS (SELECT 1 FROM retail_migration.schema_version WHERE version=13))::text""", "true")
    ok("confirmed system identifier", admin, "SELECT system_identifier FROM pg_control_system()", args.cluster_id)
    result = call(admin, file=fixture)
    if result.returncode:
        raise RuntimeError(result.stderr)
    ok("35 business tables and hardened role/routine attributes", admin, """
        SELECT ((SELECT count(*) FROM pg_tables WHERE schemaname='public')=35
        AND (SELECT count(*)=5 AND bool_and(NOT rolcanlogin AND NOT rolsuper AND NOT rolcreaterole
          AND NOT rolcreatedb AND NOT rolbypassrls AND NOT rolreplication)
          FROM pg_roles WHERE rolname IN ('db_admin','db_app','db_readonly','retail_write_exec','retail_read_exec'))
        AND (SELECT count(*)=26 AND bool_and(p.prosecdef AND NOT r.rolsuper AND NOT r.rolcanlogin
          AND p.proconfig @> ARRAY['search_path=pg_catalog, pg_temp']
          AND NOT EXISTS(SELECT 1 FROM aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) WHERE grantee=0))
          FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace JOIN pg_roles r ON r.oid=p.proowner
          WHERE n.nspname='retail_api'))::text""", "true")
    ok("admin can create, alter and drop in transaction", "sec013_admin",
       "BEGIN; SET ROLE db_admin; CREATE TABLE public.sec013_ddl(n int); "
       "ALTER TABLE public.sec013_ddl ADD COLUMN m int; DROP TABLE public.sec013_ddl; ROLLBACK;")
    ok("seller reads same branch only", seller,
       "SELECT count(*) FROM retail_api.fn_hoa_don('SEC013-SALE')", "1")
    ok("seller cannot read other branch header", seller,
       "SELECT count(*) FROM retail_api.fn_hoa_don('SEC013-OTHER')", "0")
    ok("seller cannot read other branch details", seller,
       "SELECT count(*) FROM retail_api.fn_chi_tiet_hoa_don('SEC013-OTHER')", "0")
    ok("different PostgreSQL login has different scope", seller2,
       "SELECT count(*) FROM retail_api.fn_hoa_don('SEC013-OTHER')", "1")
    ok("seller may look up shared customer points", seller,
       "SELECT retail_api.fn_diem_khach('KH0001') IS NOT NULL", "t")
    ok("public catalogue through API", seller, "SELECT count(*)>0 FROM retail_api.fn_hang_hoa()", "t")
    denied("seller cannot use inventory report", seller, "SELECT * FROM retail_api.fn_bao_cao_ton()")
    denied("locked user cannot call read endpoint", "sec013_blocked", "SELECT * FROM retail_api.fn_hang_hoa()")
    denied("unmapped login fails closed", "sec013_unmapped", "SELECT * FROM retail_api.fn_hang_hoa()")
    denied("session GUC cannot impersonate a manager", seller,
           "SET app.current_user_id='NV002'; CALL retail_api.sp_cap_nhat_gia_ban('HH086',9999)")
    denied("changing session authorization", seller, "SET SESSION AUTHORIZATION sec013_chain")
    denied("escalation to admin", seller, "SET ROLE db_admin")
    denied("escalation to executor", seller, "SET ROLE retail_write_exec")
    denied("private identity map", seller, "SELECT * FROM retail_security.login_binding")
    denied("password hash and account table", seller, 'SELECT "MatKhauHash" FROM public."TAI_KHOAN"')
    denied("base stock and invoice", seller, 'SELECT * FROM public."HOA_DON"')
    denied("raw report view", report, "SELECT * FROM public.v_doanh_thu_chi_nhanh")
    denied("underlying procedure and caller-supplied identity", seller,
           "CALL public.sp_xac_nhan_nhap_hang('SEC013-IN','NV008')")
    denied("internal function", seller, "SELECT public.fn_tinh_diem_thuong(10000)")
    denied("explicit sequence use", seller, """SELECT nextval('public."TON_KHO_MaLanNhan_seq"')""")
    denied("wrong branch receiving stock", wh2, "CALL retail_api.sp_xac_nhan_nhap_hang('SEC013-IN')")
    denied("wrong business role receiving stock", seller, "CALL retail_api.sp_xac_nhan_nhap_hang('SEC013-IN')")
    denied("report cannot call writer", report, "CALL retail_api.sp_xac_nhan_nhap_hang('SEC013-IN')")
    for login in (seller, report):
        for verb, sql in (
            ("insert", '''INSERT INTO public."HANG_HOA" ("MaHangHoa") VALUES ('BYPASS')'''),
            ("update", '''UPDATE public."HANG_HOA" SET "GiaBan"=1'''),
            ("delete", '''DELETE FROM public."HANG_HOA"'''),
            ("create", "CREATE TABLE public.sec013_denied(n int)"),
            ("alter", '''ALTER TABLE public."HANG_HOA" ADD COLUMN bypass int'''),
            ("drop", '''DROP TABLE public."HANG_HOA"'''),
            ("temp", "CREATE TEMP TABLE sec013_denied(n int)"),
        ):
            denied(f"{login} {verb}", login, sql)
    denied("runtime cannot forge audit", seller, '''INSERT INTO public."NHAT_KY_HE_THONG" ("MaDoiTuong") VALUES ('fake')''')
    denied("runtime cannot modify audit", seller, '''UPDATE public."NHAT_KY_HE_THONG" SET "MaDoiTuong"='fake' ''')
    denied("runtime cannot delete audit", seller, 'DELETE FROM public."NHAT_KY_HE_THONG"')

    ok("P01 confirms and allocates identity without sequence grant", wh, "CALL retail_api.sp_xac_nhan_nhap_hang('SEC013-IN')")
    ok("P02 records disbursement", wh, "CALL retail_api.sp_xac_nhan_xuat_kho('SEC013-OUT','XUAT_KHAC')")
    ok("P03 dispatches", wh, "CALL retail_api.sp_xac_nhan_xuat_chuyen('SEC013-XFER')")
    ok("receiving branch records shortage", wh2,
       """CALL retail_api.sp_nhan_chuyen_kho('SEC013-XFER','KIEM_DEM','{"21301":2}')""")
    ok("receiving branch sees current count", wh2, "SELECT count(*) FROM retail_api.fn_kiem_dem_chuyen('SEC013-XFER')", "1")
    ok("source cannot see destination count via this endpoint", wh,
       "SELECT count(*) FROM retail_api.fn_kiem_dem_chuyen('SEC013-XFER')", "0")
    count_id = int(ok("count resolution key", wh2,
                      "SELECT ma_lan_kiem_dem FROM retail_api.fn_kiem_dem_chuyen('SEC013-XFER')"))
    confirm = f"""CALL retail_api.sp_nhan_chuyen_kho('SEC013-XFER','XAC_NHAN','{{"21301":{count_id}}}',
             '{{"21301":{{"that_thoat":1,"ly_do":"Fixture"}}}}')"""
    denied("warehouse cannot approve loss", wh2, confirm)
    denied("manager of other branch cannot approve loss", manager, confirm)
    # The CN02 manager is bound via a separate login, not by caller input.
    ok("provision permitted CN02 manager", admin, """
        CREATE ROLE sec013_manager2 LOGIN IN ROLE db_app;
        INSERT INTO retail_security.login_binding SELECT rolname,oid,'NV004' FROM pg_roles WHERE rolname='sec013_manager2'""")
    ok("destination manager approves loss", "sec013_manager2", confirm)
    ok("seller gets only sellable balance", seller, "SELECT retail_api.fn_ton_co_the_ban('HH086')", "8")
    ok("ACT02 price update emits audit", chain, "CALL retail_api.sp_cap_nhat_gia_ban('HH086',12345)")
    audit_id = int(ok("audit snapshot retained with no hash", admin, """
        SELECT "MaNhatKy" FROM public."NHAT_KY_HE_THONG"
        WHERE "LoaiDoiTuong"='HANG_HOA' AND "MaDoiTuong"='HH086' AND "LoaiHanhDong"='UPDATE'
          AND "DuLieuSau" ->> 'GiaBan'='12345' AND NOT ("DuLieuSau" ? 'MatKhauHash')"""))
    ok("ACT01 authorized audit read", auditor, f"SELECT count(*) FROM retail_api.fn_nhat_ky({audit_id})", "1")
    denied("seller cannot read audit through API", seller, f"SELECT * FROM retail_api.fn_nhat_ky({audit_id})")
    sale_uuid, refund_uuid, comp_sale, comp_refund = [f"13000000-0000-0000-0000-{i:012d}" for i in range(1,5)]
    for invoice, uid in (("SEC013-SALE",sale_uuid),("SEC013-COMP",comp_sale)):
        ok(f"reserve sale money {invoice}", seller,
           f"CALL retail_api.sp_khoi_tao_thu_tien_ban('{invoice}','{uid}',10000,'TIEN_MAT',NULL,NULL)",
           "KHOI_TAO_MOI|CHUA_THUC_HIEN")
        ok(f"record sale money {invoice}", seller,
           f"""CALL retail_api.sp_ghi_nhan_thu_tien_ban('{invoice}','{uid}','DA_THUC_HIEN',10000,
           clock_timestamp(),'{{"tham_chieu":"fixture"}}')""")
    ok("seller sees own reconciliation", seller,
       f"SELECT count(*) FROM retail_api.fn_trang_thai_doi_soat('{sale_uuid}')", "1")
    ok("other branch cannot see reconciliation", seller2,
       f"SELECT count(*) FROM retail_api.fn_trang_thai_doi_soat('{sale_uuid}')", "0")
    ok("finish sale and award points", seller, f"CALL retail_api.sp_hoan_tat_ban_hang('SEC013-SALE','{sale_uuid}')")
    ok("finish CN02 zero sale", seller2, "CALL retail_api.sp_hoan_tat_ban_hang('SEC013-OTHER')")
    ok("report restricted to CN01", report,
       '''SELECT string_agg(DISTINCT "MaChiNhanh",',') FROM retail_api.fn_doanh_thu()''', "CN01")
    ok("chain report covers both branches", "sec013_report_chain",
       '''SELECT string_agg(DISTINCT "MaChiNhanh",',' ORDER BY "MaChiNhanh") FROM retail_api.fn_doanh_thu()''', "CN01,CN02")
    payload = ok("scoped sale allocation is usable for return", seller, """
        SELECT jsonb_agg(jsonb_build_object('dong_ban',ma_dong,'lan_nhan_goc',ma_lan_nhan,
             'so_luong',so_luong,'tinh_trang','NGUYEN_VEN')) FROM retail_api.fn_phan_bo_ban('SEC013-SALE')""")
    json.loads(payload)
    ok("return intake", seller,
       f"CALL retail_api.sp_tiep_nhan_tra_hang('SEC013-RET','SEC013-SALE','Fixture','{payload}')")
    ok("return refund initiation", seller,
       f"CALL retail_api.sp_khoi_tao_hoan_tien_tra_hang('SEC013-RET','{refund_uuid}',NULL,NULL)",
       "KHOI_TAO_MOI|CHUA_THUC_HIEN")
    ok("return refund evidence", seller,
       f"""CALL retail_api.sp_ghi_nhan_hoan_tien_tra_hang('SEC013-RET','{refund_uuid}','DA_THUC_HIEN',10000,
       clock_timestamp(),'{{"tham_chieu":"fixture"}}')""")
    ok("return completion", seller, f"CALL retail_api.sp_hoan_tat_tra_hang('SEC013-RET','{refund_uuid}')")
    ok("compensation initiation", manager,
       f"""CALL retail_api.sp_khoi_tao_hoan_tien_bu_tru('SEC013-COMP','{comp_sale}','{comp_refund}',10000,
       'Fixture','{{"tham_chieu":"fixture"}}',NULL,NULL)""", "KHOI_TAO_MOI|CHUA_THUC_HIEN")
    ok("compensation evidence", manager,
       f"""CALL retail_api.sp_ghi_nhan_hoan_tien_bu_tru('SEC013-COMP','{comp_refund}','DA_THUC_HIEN',10000,
       clock_timestamp(),'{{"tham_chieu":"fixture"}}')""")
    ok("compensation completion", manager,
       f"CALL retail_api.sp_hoan_tat_hoan_tien_bu_tru('SEC013-COMP','{comp_refund}')")
    ok("audit actors and final states", admin, """
        SELECT ((SELECT "TrangThai" FROM public."PHIEU_TRA_HANG" WHERE "MaPhieuTra"='SEC013-RET')='HOAN_TAT'
        AND NOT EXISTS(SELECT 1 FROM public."THANH_TOAN" WHERE "MaHoaDon"='SEC013-COMP')
        AND EXISTS(SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong"='SEC013-SALE'
          AND "LoaiHanhDong"='HOAN_TAT_BAN_HANG' AND "MaNhanVien"='NV018')
        AND EXISTS(SELECT 1 FROM public."NHAT_KY_HE_THONG" WHERE "MaDoiTuong"='SEC013-COMP'
          AND "LoaiHanhDong"='HOAN_TAT_HOAN_BU_TRU' AND "MaNhanVien"='NV003'))::text""", "true")
    print(f"{len(passed)}/{len(passed)} security checks passed")


if __name__ == "__main__":
    main()
