using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class vw_DanhMucCongKhai
{
    public string MaHangHoa { get; set; } = null!;

    public string TenHangHoa { get; set; } = null!;

    public string TenDanhMuc { get; set; } = null!;

    public string DonViTinh { get; set; } = null!;

    public decimal GiaBan { get; set; }
}
