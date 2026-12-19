using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class vw_TonKho
{
    public string MaChiNhanh { get; set; } = null!;

    public string MaKho { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public string TenHangHoa { get; set; } = null!;

    public int SoLuongTon { get; set; }

    public decimal GiaBan { get; set; }
}
