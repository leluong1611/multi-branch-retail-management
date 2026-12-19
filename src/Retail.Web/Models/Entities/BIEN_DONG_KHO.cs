using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class BIEN_DONG_KHO
{
    public long MaBienDong { get; set; }

    public string MaKho { get; set; } = null!;

    public string MaHangHoa { get; set; } = null!;

    public string LoaiBienDong { get; set; } = null!;

    public int SoLuongBienDong { get; set; }

    public DateTimeOffset ThoiGianBienDong { get; set; }

    public long? MaChiTietNhap { get; set; }

    public long? MaChiTietXuat { get; set; }

    public long? MaChiTietChuyen { get; set; }

    public long? MaChiTietHoaDon { get; set; }

    public virtual CHI_TIET_CHUYEN_KHO? MaChiTietChuyenNavigation { get; set; }

    public virtual CHI_TIET_HOA_DON? MaChiTietHoaDonNavigation { get; set; }

    public virtual CHI_TIET_PHIEU_NHAP? MaChiTietNhapNavigation { get; set; }

    public virtual CHI_TIET_PHIEU_XUAT? MaChiTietXuatNavigation { get; set; }

    public virtual TON_KHO TON_KHO { get; set; } = null!;
}
