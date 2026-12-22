using System.ComponentModel.DataAnnotations;

namespace Retail.Web.Models;

public sealed class WarehouseDocumentInput
{
    public Guid DocumentId { get; set; }

    [Required, StringLength(32)]
    public string Warehouse { get; set; } = "";

    [StringLength(32)]
    public string? Supplier { get; set; }

    [StringLength(255)]
    public string? Reason { get; set; }

    public List<WarehouseDocumentLine> Lines { get; set; } = [new()];
}

public sealed class WarehouseDocumentLine
{
    [Required, StringLength(32)]
    public string Product { get; set; } = "";

    [Microsoft.AspNetCore.Mvc.ModelBinding.BindRequired, Range(1, int.MaxValue)]
    public int Quantity { get; set; } = 1;

    [Range(typeof(decimal), "0", "999999999999999999")]
    public decimal? UnitCost { get; set; }
}

