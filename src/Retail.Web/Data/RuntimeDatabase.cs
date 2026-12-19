using Microsoft.Data.SqlClient;

namespace Retail.Web.Data;

public sealed class RuntimeDatabase(IConfiguration configuration, IWebHostEnvironment environment)
{
    public string ConnectionString
    {
        get
        {
            var catalog = "MultiBranchRetailCore_Test";
            if (environment.IsDevelopment() &&
                configuration["IsolatedDatabase"] is { } isolated &&
                isolated.StartsWith("RetailCore_WebSmoke_", StringComparison.Ordinal))
                catalog = isolated;

            var matches = new HashSet<string>(StringComparer.Ordinal);
            foreach (var entry in configuration.GetSection("ConnectionStrings").GetChildren())
            {
                if (string.IsNullOrWhiteSpace(entry.Value))
                    continue;

                SqlConnectionStringBuilder candidate;
                try
                {
                    candidate = new SqlConnectionStringBuilder(entry.Value);
                }
                catch (ArgumentException)
                {
                    continue;
                }

                if (!candidate.IntegratedSecurity &&
                    candidate.UserID.Equals("retail_app", StringComparison.OrdinalIgnoreCase) &&
                    candidate.InitialCatalog.Equals(catalog, StringComparison.OrdinalIgnoreCase))
                    matches.Add(candidate.ConnectionString);
            }

            if (matches.Count != 1)
                throw new InvalidOperationException("Expected one configured SQL Server runtime connection.");

            return matches.Single();
        }
    }
}
