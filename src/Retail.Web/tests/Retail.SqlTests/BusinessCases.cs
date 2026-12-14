using System.Data;
using Microsoft.Data.SqlClient;
using Xunit;

namespace Retail.SqlTests;

[Collection("SQL Server")]
public sealed class BusinessCases(SqlFixture fixture)
{
    [Theory]
    [InlineData("active-login")]
    [InlineData("locked-login")]
    [InlineData("password-stamp")]
    [InlineData("account-audit")]
    [InlineData("branch-warehouse")]
    [InlineData("category-cycle")]
    [InlineData("temporal-price")]
    [InlineData("supplier-permission")]
    [InlineData("ledger-permission")]
    [InlineData("receive-stock")]
    [InlineData("edit-draft-receipt")]
    [InlineData("dispatch-rollback")]
    [InlineData("draft-transfer")]
    [InlineData("transfer-foreign-scope")]
    [InlineData("transfer-short-receipt")]
    [InlineData("payment-loyalty")]
    [InlineData("runtime-payment")]
    [InlineData("duplicate-payment")]
    [InlineData("invoice-scope")]
    [InlineData("customer-permission")]
    [InlineData("revenue-rollup")]
    [InlineData("stock-balance")]
    [InlineData("edit-transfer-draft")]
    [InlineData("transfer-in-transit-report")]
    [InlineData("transfer-line-limit")]
    [InlineData("loyalty-rollup")]
    [InlineData("branch-scope")]
    public async Task Sql_server_checks_core_business_rules(string name)
    {
        await using var connection = await fixture.OpenAsync();
        await SqlFixture.ExecuteAsync(connection, await File.ReadAllTextAsync(SqlFixture.TestScript),
            new SqlParameter("@test", SqlDbType.VarChar, 40) { Value = name });
    }
}
