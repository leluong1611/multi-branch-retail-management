using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHI_TIET_PHIEU_NHAP
{
    public long MaChiTietNhap { get; set; }

    public string MaPhieuNhap { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public int SoLuongNhap { get; set; }

    public decimal GiaNhap { get; set; }

    public virtual BIEN_DONG_KHO? BIEN_DONG_KHO { get; set; }

    public virtual HANG_HOA MaHangHoaNavigation { get; set; } = null!;

    public virtual PHIEU_NHAP MaPhieuNhapNavigation { get; set; } = null!;
}
