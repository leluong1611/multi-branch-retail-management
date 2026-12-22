namespace Retail.Web.Models;

public sealed record DashboardView(int? ActiveProducts, int? ManagedAccounts, int? PendingTransfers, int? CompletedSales)
{
    public string? BranchName { get; init; }
    public long? StockUnits { get; init; }
    public decimal? RevenueToday { get; init; }
    public string ChartTitle { get; init; } = "";
    public IReadOnlyList<DashboardPoint> Points { get; init; } = [];
}
