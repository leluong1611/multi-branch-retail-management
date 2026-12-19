using System.Data;
using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient;

namespace Retail.Web.Data;

internal static partial class ComposeDatabaseProvisioner
{
    private const string DatabaseName = "MultiBranchRetailCore_Test";
    private const string RuntimeLogin = "retail_app";
    private static readonly (string Role, string Username, string PasswordKey)[] Accounts =
    [
        ("VT01", "admin", "VT01"), ("VT02", "quanlychuoi", "VT02"), ("VT03", "nv003", "VT03"),
        ("VT04", "nv008", "VT04"), ("VT05", "nv018", "VT05"),
        ("VT03", "nv004", "VT03_CN02"), ("VT04", "nv010", "VT04_CN02"), ("VT05", "nv019", "VT05_CN02")
    ];
    private static readonly string[] BaseMigrations =
    [
        "001_foundation", "002_seed_master_data", "003_inbound", "004_outbound", "005_transfer",
        "006_sales", "007_triggers", "008_views_functions", "009_indexes", "010_security", "013_web_authentication"
    ];

    public static async Task<int> RunAsync()
    {
        try
        {
            if (!OperatingSystem.IsLinux() || Environment.GetEnvironmentVariable("RETAIL_COMPOSE_PROVISION") != "1")
                throw new InvalidOperationException("Compose provisioning is restricted to the SQL service network.");
            await ProvisionAsync();
            Console.WriteLine("Core database provisioning complete.");
            return 0;
        }
        catch (SqlException error)
        {
            Console.Error.WriteLine($"Core database provisioning failed. SQL error {error.Number}; line {error.LineNumber}.");
            return 1;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine($"Core database provisioning failed. {error.GetType().Name}.");
            return 1;
        }
    }

    private static async Task ProvisionAsync()
    {
        string[] migrations = [.. BaseMigrations.Select(name => $"/migrations/core/{name}.sql"),
            .. Directory.GetFiles("/migrations/web", "*.sql").Order(StringComparer.Ordinal)];
        var settings = new SqlConnectionStringBuilder
        {
            DataSource = "tcp:sql,1433",
            InitialCatalog = "master",
            UserID = "sa",
            Password = Required("RETAIL_SQL_ADMIN_PASSWORD"),
            Encrypt = SqlConnectionEncryptOption.Mandatory,
            TrustServerCertificate = true,
            ConnectTimeout = 10
        };
        await using var server = new SqlConnection(settings.ConnectionString);
        await server.OpenAsync();
        await ExecuteAsync(server, """
            DECLARE @result int;
            EXEC @result=sys.sp_getapplock @Resource='RetailCore.ComposeProvision', @LockMode='Exclusive',
                @LockOwner='Session', @LockTimeout=60000;
            IF @result<0 THROW 53100,'Cannot acquire provisioning lock.',1;
            IF DB_ID(N'MultiBranchRetailCore_Test') IS NULL EXEC(N'CREATE DATABASE MultiBranchRetailCore_Test');
            """);

        settings.InitialCatalog = DatabaseName;
        await using var database = new SqlConnection(settings.ConnectionString);
        await database.OpenAsync();
        await using var transaction = (SqlTransaction)await database.BeginTransactionAsync();
        var applied = await AppliedMigrationsAsync(database, transaction);
        var firstRun = applied.Count == 0;
        if (!firstRun && !applied.Contains("001_foundation.sql"))
            throw new InvalidOperationException("Provisioning history is incomplete.");

        foreach (var path in migrations)
        {
            var name = Path.GetFileName(path);
            if (applied.Contains(name))
                continue;
            Console.WriteLine($"Applying {name}.");
            var sql = await File.ReadAllTextAsync(path);
            foreach (var batch in BatchSeparator().Split(sql))
                if (!string.IsNullOrWhiteSpace(batch))
                    await ExecuteAsync(database, batch, transaction);

            if (name == "001_foundation.sql")
                await ExecuteAsync(database, """
                    CREATE TABLE dbo.WebComposeMigration(Name nvarchar(128) NOT NULL PRIMARY KEY,
                        AppliedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME());
                    """, transaction);
            await ExecuteAsync(database, "INSERT dbo.WebComposeMigration(Name) VALUES(@name);", transaction,
                Text("@name", 128, name));
        }

        if (firstRun)
            await SeedAcceptanceAccountsAsync(database, transaction);

        await ExecuteAsync(database, """
            IF SUSER_ID(N'retail_app') IS NULL
            BEGIN
                DECLARE @statement nvarchar(max)=
                    N'CREATE LOGIN retail_app WITH PASSWORD='+QUOTENAME(@password,'''')+N', CHECK_POLICY=ON;';
                EXEC sys.sp_executesql @statement;
            END;
            IF USER_ID(N'retail_app') IS NULL CREATE USER retail_app FOR LOGIN retail_app;
            IF IS_ROLEMEMBER(N'db_app',N'retail_app')<>1 ALTER ROLE db_app ADD MEMBER retail_app;
            """, transaction, Text("@password", 128, Required("RETAIL_SQL_RUNTIME_PASSWORD")));
        await transaction.CommitAsync();

        settings.UserID = RuntimeLogin;
        settings.Password = Required("RETAIL_SQL_RUNTIME_PASSWORD");
        await using var runtime = new SqlConnection(settings.ConnectionString);
        await runtime.OpenAsync();
        await ExecuteAsync(runtime, """
            IF IS_ROLEMEMBER(N'db_app')<>1 OR IS_MEMBER(N'db_owner')<>0 OR IS_SRVROLEMEMBER(N'sysadmin')<>0
                THROW 53101,'Unexpected runtime permissions.',1;
            SELECT TOP(1) MaHangHoa FROM dbo.vw_DanhMucCongKhai;
            """);
    }

    private static async Task<HashSet<string>> AppliedMigrationsAsync(SqlConnection connection, SqlTransaction transaction)
    {
        await using var command = new SqlCommand("""
            IF OBJECT_ID(N'dbo.WebComposeMigration',N'U') IS NULL
            BEGIN
                IF EXISTS (SELECT 1 FROM sys.tables) THROW 53102,'Database was not provisioned by this Compose stack.',1;
            END
            ELSE EXEC sys.sp_executesql N'SELECT Name FROM dbo.WebComposeMigration;';
            """, connection, transaction);
        await using var reader = await command.ExecuteReaderAsync();
        var applied = new HashSet<string>(StringComparer.Ordinal);
        while (await reader.ReadAsync())
            applied.Add(reader.GetString(0));
        return applied;
    }

    private static async Task SeedAcceptanceAccountsAsync(SqlConnection connection, SqlTransaction transaction)
    {
        var lockedHash = BCrypt.Net.BCrypt.HashPassword(Guid.NewGuid().ToString("N"));
        await ExecuteAsync(connection, "UPDATE dbo.TAI_KHOAN SET TrangThai=0, MatKhauHash=@hash;",
            transaction, Text("@hash", 255, lockedHash));
        foreach (var (role, username, passwordKey) in Accounts)
        {
            var hash = BCrypt.Net.BCrypt.HashPassword(Required($"RETAIL_ACCEPTANCE_{passwordKey}"));
            await ExecuteAsync(connection, """
                UPDATE dbo.TAI_KHOAN SET TrangThai=1, MatKhauHash=@hash
                WHERE TenDangNhap=@username AND MaVaiTro=@role;
                IF @@ROWCOUNT<>1 THROW 53103,'Acceptance seed account missing.',1;
                """, transaction, Text("@hash", 255, hash), Text("@username", 100, username), Text("@role", 32, role));
        }
    }

    private static string Required(string name)
    {
        var value = Environment.GetEnvironmentVariable(name);
        if (value is null || value.Length is < 20 or > 72)
            throw new InvalidOperationException("A generated Compose password is missing or invalid.");
        return value;
    }

    private static SqlParameter Text(string name, int size, string value) =>
        new(name, SqlDbType.NVarChar, size) { Value = value };

    private static async Task ExecuteAsync(SqlConnection connection, string sql,
        SqlTransaction? transaction = null, params SqlParameter[] parameters)
    {
        await using var command = new SqlCommand(sql, connection, transaction) { CommandTimeout = 90 };
        command.Parameters.AddRange(parameters);
        await command.ExecuteNonQueryAsync();
    }

    [GeneratedRegex(@"(?im)^[ \t]*GO[ \t]*(?:--[^\r\n]*)?\r?$")]
    private static partial Regex BatchSeparator();
}
