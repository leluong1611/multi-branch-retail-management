SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @suffix char(12)=LEFT(REPLACE(CONVERT(varchar(36),NEWID()),'-',''),12);
DECLARE @source sysname=N'RetailCore_RecoveryFixture_'+@suffix,
        @restored sysname=N'RetailCore_RecoveryRestored_'+@suffix;
DECLARE @backup nvarchar(4000)=N'/var/opt/mssql/data/'+@source+N'.bak',
        @dataFile nvarchar(4000)=N'/var/opt/mssql/data/'+@restored+N'.mdf',
        @logFile nvarchar(4000)=N'/var/opt/mssql/data/'+@restored+N'_log.ldf';
DECLARE @command nvarchar(max);
IF DB_NAME()<>N'master' OR DB_ID(@source) IS NOT NULL OR DB_ID(@restored) IS NOT NULL
    THROW 53300,'Recovery audit must create fresh fixture databases.',1;

SET @command=N'CREATE DATABASE '+QUOTENAME(@source)+N';';
EXEC sys.sp_executesql @command;
SET @command=N'USE '+QUOTENAME(@source)+N';
    CREATE TABLE dbo.AuditFixture(Id int PRIMARY KEY, TestValue nvarchar(40) NOT NULL);
    INSERT dbo.AuditFixture VALUES(1,N''generated-recovery-fixture'');';
EXEC sys.sp_executesql @command;
BACKUP DATABASE @source TO DISK=@backup WITH COPY_ONLY,CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;

-- This is the only row affected, in the empty database created above.
SET @command=N'USE '+QUOTENAME(@source)+N';
    DELETE FROM dbo.AuditFixture WHERE Id=1 AND TestValue=N''generated-recovery-fixture'';
    IF @@ROWCOUNT<>1 OR EXISTS(SELECT 1 FROM dbo.AuditFixture)
        THROW 53301,''Accidental deletion simulation did not remove the fixture.'',1;';
EXEC sys.sp_executesql @command;
PRINT 'Synthetic row deleted from the newly created fixture: PASS';

DECLARE @dataName sysname=(SELECT name FROM sys.master_files WHERE database_id=DB_ID(@source) AND type=0),
        @logName sysname=(SELECT name FROM sys.master_files WHERE database_id=DB_ID(@source) AND type=1);
RESTORE DATABASE @restored FROM DISK=@backup
    WITH MOVE @dataName TO @dataFile, MOVE @logName TO @logFile, RECOVERY,CHECKSUM;
SET @command=N'USE '+QUOTENAME(@restored)+N';
    IF NOT EXISTS(SELECT 1 FROM dbo.AuditFixture WHERE Id=1 AND TestValue=N''generated-recovery-fixture'')
        THROW 53302,''Restored fixture did not contain the deleted row.'',1;
    DBCC CHECKDB WITH NO_INFOMSGS;';
EXEC sys.sp_executesql @command;
SELECT @source AS FixtureDatabase,@restored AS RestoreDatabase,
       'BACKUP, VERIFY, DELETE FIXTURE, RESTORE, CHECKDB: PASS' AS Result;
