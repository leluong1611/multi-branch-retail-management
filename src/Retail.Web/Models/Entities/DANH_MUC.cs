using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class DANH_MUC
{
    public string MaDanhMuc { get; set; } = null!;

    public string TenDanhMuc { get; set; } = null!;

    public string? MoTa { get; set; }

    public string? MaDanhMucCha { get; set; }

    public virtual ICollection<HANG_HOA> HANG_HOAs { get; set; } = new List<HANG_HOA>();

    public virtual ICollection<DANH_MUC> InverseMaDanhMucChaNavigation { get; set; } = new List<DANH_MUC>();

    public virtual DANH_MUC? MaDanhMucChaNavigation { get; set; }
}
