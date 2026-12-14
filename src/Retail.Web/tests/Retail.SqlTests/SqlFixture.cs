using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient;
using Testcontainers.MsSql;
using Xunit;

namespace Retail.SqlTests;

[CollectionDefinition("SQL Server")]
public sealed class SqlServerCollection : ICollectionFixture<SqlFixture>;

public sealed class SqlFixture : IAsyncLifetime
{
    private MsSqlContainer? container;
    private string connectionString = "";
    private static readonly DirectoryInfo Web = FindWebRoot();

    public async Task InitializeAsync()
    {
        var native = Environment.GetEnvironmentVariable("RETAIL_TEST_SQL");
        if (!string.IsNullOrWhiteSpace(native))
        {
            var settings = new SqlConnectionStringBuilder(native);
            if (!settings.InitialCatalog.StartsWith("RetailCore_WebSmoke_", StringComparison.Ordinal))
                throw new InvalidOperationException("Use an isolated RetailCore_WebSmoke_ database.");
            connectionString = settings.ConnectionString;
            return;
        }

        container = new MsSqlBuilder().Build();
        await container.StartAsync();
        await using var server = new SqlConnection(container.GetConnectionString());
        await server.OpenAsync();
        await ExecuteAsync(server, "CREATE DATABASE RetailCore_WebSmoke_Container;");
        connectionString = new SqlConnectionStringBuilder(container.GetConnectionString())
        {
            InitialCatalog = "RetailCore_WebSmoke_Container"
        }.ConnectionString;

        await using var database = await OpenAsync();
        var root = Web.Parent!.Parent!.FullName;
        var sql = Path.Combine(root, "database", "sqlserver", "migrations");
        foreach (var name in new[] { "001_foundation", "002_seed_master_data", "003_inbound", "004_outbound",
            "005_transfer", "006_sales", "007_triggers", "008_views_functions", "009_indexes",
            "010_security", "013_web_authentication" })
            await ApplyAsync(database, Path.Combine(sql, name + ".sql"));
        foreach (var path in Directory.EnumerateFiles(Path.Combine(Web.FullName, "Data", "Sql"), "*.sql").Order())
            await ApplyAsync(database, path);
    }

    public async Task<SqlConnection> OpenAsync()
    {
        var connection = new SqlConnection(connectionString);
        try
        {
            await connection.OpenAsync();
            return connection;
        }
        catch
        {
            await connection.DisposeAsync();
            throw;
        }
    }

    public static async Task ExecuteAsync(SqlConnection database, string text, params SqlParameter[] parameters)
    {
        await using var command = database.CreateCommand();
        command.CommandText = text;
        command.CommandTimeout = 60;
        command.Parameters.AddRange(parameters);
        await command.ExecuteNonQueryAsync();
    }

    public async Task DisposeAsync()
    {
        if (container is not null)
            await container.DisposeAsync();
    }

    private static async Task ApplyAsync(SqlConnection database, string path)
    {
        var sql = await File.ReadAllTextAsync(path);
        foreach (var batch in Regex.Split(sql, @"(?im)^\s*GO\s*(?:--[^\r\n]*)?$"))
            if (!string.IsNullOrWhiteSpace(batch))
                await ExecuteAsync(database, batch);
    }

    internal static string TestScript => Path.Combine(Web.FullName, "tests", "Retail.SqlTests", "business-cases.sql");

    private static DirectoryInfo FindWebRoot()
    {
        for (var directory = new DirectoryInfo(AppContext.BaseDirectory); directory is not null; directory = directory.Parent)
            if (File.Exists(Path.Combine(directory.FullName, "Retail.Web.csproj")))
                return directory;
        throw new DirectoryNotFoundException("Retail.Web project not found.");
    }
}
