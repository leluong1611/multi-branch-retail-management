using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class VAI_TRO
{
    public string MaVaiTro { get; set; } = null!;

    public string TenVaiTro { get; set; } = null!;

    public string? MoTa { get; set; }

    public virtual ICollection<TAI_KHOAN> TAI_KHOANs { get; set; } = new List<TAI_KHOAN>();
}
