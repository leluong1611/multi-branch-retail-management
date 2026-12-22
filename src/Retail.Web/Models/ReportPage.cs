namespace Retail.Web.Models;

public sealed record ReportPage(string Title, string[] Columns, IEnumerable<string[]> Rows,
    string? Search, int Page, bool HasNext)
{
    public DateOnly? From { get; init; }
    public DateOnly? To { get; init; }
    public string FilterLabel { get; init; } = "Từ khóa";
}
