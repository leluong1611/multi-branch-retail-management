using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class NHA_CUNG_CAP
{
    public string MaNhaCungCap { get; set; } = null!;

    public string TenNhaCungCap { get; set; } = null!;

    public string DiaChi { get; set; } = null!;

    public string SoDienThoai { get; set; } = null!;

    public string? NguoiLienHe { get; set; }

    public virtual ICollection<PHIEU_NHAP> PHIEU_NHAPs { get; set; } = new List<PHIEU_NHAP>();
}
