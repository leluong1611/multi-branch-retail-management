using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHI_TIET_PHIEU_XUAT
{
    public long MaChiTietXuat { get; set; }

    public string MaPhieuXuat { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public int SoLuongXuat { get; set; }

    public virtual BIEN_DONG_KHO? BIEN_DONG_KHO { get; set; }

    public virtual HANG_HOA MaHangHoaNavigation { get; set; } = null!;

    public virtual PHIEU_XUAT MaPhieuXuatNavigation { get; set; } = null!;
}
