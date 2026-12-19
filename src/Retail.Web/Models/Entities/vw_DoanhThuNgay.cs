using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class vw_DoanhThuNgay
{
    public string MaChiNhanh { get; set; } = null!;

    public DateOnly? Ngay { get; set; }

    public long? SoHoaDon { get; set; }

    public decimal? DoanhThu { get; set; }
}
