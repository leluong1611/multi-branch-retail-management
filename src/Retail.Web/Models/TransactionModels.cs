using System.ComponentModel.DataAnnotations;

namespace Retail.Web.Models;

public sealed class TransferInput
{
    public Guid Id { get; set; }
    [Required, StringLength(32)]
    public string Source { get; set; } = "";
    [Required, StringLength(32)]
    public string Destination { get; set; } = "";
    public List<TransactionLine> Lines { get; set; } = [new()];
}

public sealed class TransactionLine
{
    [Required, StringLength(32)]
    public string Product { get; set; } = "";
    [Microsoft.AspNetCore.Mvc.ModelBinding.BindRequired, Range(1, int.MaxValue)]
    public int Quantity { get; set; } = 1;
}

public sealed class SaleInput
{
    public Guid Id { get; set; }
    [StringLength(32)]
    public string? Customer { get; set; }
    [Microsoft.AspNetCore.Mvc.ModelBinding.BindRequired, Required, RegularExpression("TIEN_MAT|CHUYEN_KHOAN")]
    public string Payment { get; set; } = "TIEN_MAT";
    [Range(typeof(decimal), "0", "999999999999999999")]
    public decimal Total { get; set; }
    public List<TransactionLine> Lines { get; set; } = [new()];
}

public sealed record TransferRow(string MaPhieuChuyen, string MaKhoNguon, string MaKhoDich,
    DateTimeOffset ThoiGianLap, string TrangThai, bool CanSend, bool CanReceive, bool CanResolve);

public sealed record TransferLine(long MaChiTietChuyen, string MaHangHoa, int SoLuongYeuCau,
    int? SoLuongThucGui, int? SoLuongThucNhan, int? SoLuongKiemDem, int? SoLuongThatThoat,
    string? LyDoChenhLech, string? TrangThaiXuLy);

public sealed record InvoiceRow(string MaHoaDon, string MaChiNhanh, string? MaKhachHang,
    DateTimeOffset ThoiGianLap, string TrangThai, string? PhuongThucThanhToan, decimal? SoTienThanhToan,
    int? SoDiemThayDoi);

public sealed record InvoiceLine(string MaHangHoa, int SoLuongBan, decimal DonGiaBan);

public sealed record TransferDetail(TransferRow Document, IReadOnlyList<TransferLine> Lines);
public sealed record InvoiceDetail(InvoiceRow Document, IReadOnlyList<InvoiceLine> Lines);

public sealed class TransferCount
{
    [Range(1, long.MaxValue)]
    public long Id { get; set; }
    [Microsoft.AspNetCore.Mvc.ModelBinding.BindRequired, Range(0, int.MaxValue)]
    public int Quantity { get; set; }
}
