using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHI_NHANH
{
    public string MaChiNhanh { get; set; } = null!;

    public string TenChiNhanh { get; set; } = null!;

    public string DiaChi { get; set; } = null!;

    public string SoDienThoai { get; set; } = null!;

    public bool TrangThai { get; set; }

    public virtual ICollection<HOA_DON> HOA_DONs { get; set; } = new List<HOA_DON>();

    public virtual KHO_HANG? KHO_HANG { get; set; }

    public virtual ICollection<TAI_KHOAN> TAI_KHOANs { get; set; } = new List<TAI_KHOAN>();
}
