using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class TON_KHO
{
    public string MaKho { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public int SoLuongTon { get; set; }

    public virtual ICollection<BIEN_DONG_KHO> BIEN_DONG_KHOs { get; set; } = new List<BIEN_DONG_KHO>();

    public virtual HANG_HOA MaHangHoaNavigation { get; set; } = null!;

    public virtual KHO_HANG MaKhoNavigation { get; set; } = null!;
}
