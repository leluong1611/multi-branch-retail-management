using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHI_TIET_CHUYEN_KHO
{
    public long MaChiTietChuyen { get; set; }

    public string MaPhieuChuyen { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public int SoLuongYeuCau { get; set; }

    public int? SoLuongThucGui { get; set; }

    public int? SoLuongThucNhan { get; set; }

    public virtual ICollection<BIEN_DONG_KHO> BIEN_DONG_KHOs { get; set; } = new List<BIEN_DONG_KHO>();

    public virtual CHENH_LECH_CHUYEN_KHO? CHENH_LECH_CHUYEN_KHO { get; set; }

    public virtual HANG_HOA MaHangHoaNavigation { get; set; } = null!;

    public virtual PHIEU_CHUYEN_KHO MaPhieuChuyenNavigation { get; set; } = null!;
}
