# BACKUP VÀ RESTORE

## Backup

pg_dump -U postgres retail_db > backup.sql

## Restore

psql -U postgres retail_db < backup.sql

## Kết luận

Hệ thống hỗ trợ sao lưu và phục hồi dữ liệu bằng PostgreSQL.
