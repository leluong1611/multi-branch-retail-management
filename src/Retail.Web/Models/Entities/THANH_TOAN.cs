using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class THANH_TOAN
{
    public long MaThanhToan { get; set; }

    public string MaHoaDon { get; set; } = null!;

    public string? PhuongThucThanhToan { get; set; }

    public decimal SoTienThanhToan { get; set; }

    public DateTimeOffset ThoiGianThanhToan { get; set; }

    public virtual HOA_DON MaHoaDonNavigation { get; set; } = null!;
}
