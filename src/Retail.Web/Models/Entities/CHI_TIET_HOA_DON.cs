using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHI_TIET_HOA_DON
{
    public long MaChiTietHoaDon { get; set; }

    public string MaHoaDon { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public int SoLuongBan { get; set; }

    public decimal DonGiaBan { get; set; }

    public virtual BIEN_DONG_KHO? BIEN_DONG_KHO { get; set; }

    public virtual HANG_HOA MaHangHoaNavigation { get; set; } = null!;

    public virtual HOA_DON MaHoaDonNavigation { get; set; } = null!;
}
