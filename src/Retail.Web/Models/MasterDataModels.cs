using System.ComponentModel.DataAnnotations;

namespace Retail.Web.Models;

public sealed record MasterSection(string Key, string Title, string[] Read, string[] Write,
    string? First, string? Second, string? Third, string? Amount, bool Status);

public sealed record MasterRow(string Id, string Name, string? FirstField, string? SecondField,
    string? ThirdField, decimal? Amount, bool? Active);

public sealed record MasterList(MasterSection Definition, IReadOnlyList<MasterRow> Rows, bool CanWrite)
{
    public IReadOnlyDictionary<string, string> ReferenceNames { get; init; } = new Dictionary<string, string>();
    public bool HasNext { get; init; }
}
public sealed record AccountBranchOption(string Id, string Name, bool Active);
public sealed record MasterEdit(MasterSection Definition, MasterInput Input, bool Create)
{
    public IReadOnlyList<AccountBranchOption> Branches { get; init; } = [];
}
public sealed record LoyaltyRow(int SoDiemThayDoi, string? MaHoaDon, DateTimeOffset ThoiGian);
public sealed record LoyaltyDetail(MasterRow Customer, IReadOnlyList<LoyaltyRow> Points);

public sealed class MasterInput
{
    [Required, StringLength(32)]
    public string Id { get; set; } = "";
    [Required, StringLength(150)]
    public string Name { get; set; } = "";
    [StringLength(500)]
    public string? First { get; set; }
    [StringLength(500)]
    public string? Second { get; set; }
    [StringLength(150)]
    public string? Third { get; set; }
    [Range(typeof(decimal), "0", "999999999999999999")]
    public decimal? Amount { get; set; }
    [StringLength(72)]
    public string? Password { get; set; }
    public bool Active { get; set; } = true;
}
