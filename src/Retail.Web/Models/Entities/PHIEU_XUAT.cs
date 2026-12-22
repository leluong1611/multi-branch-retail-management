using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class PHIEU_XUAT
{
    public string MaPhieuXuat { get; set; } = null!;

    public string MaKho { get; set; } = null!;

    public string MaNhanVien { get; set; } = null!;

    public DateTimeOffset ThoiGianLap { get; set; }

    public DateTimeOffset? ThoiGianXacNhan { get; set; }

    public string LyDoXuat { get; set; } = null!;

    public string TrangThai { get; set; } = null!;

    public virtual ICollection<CHI_TIET_PHIEU_XUAT> CHI_TIET_PHIEU_XUATs { get; set; } = new List<CHI_TIET_PHIEU_XUAT>();

    public virtual KHO_HANG MaKhoNavigation { get; set; } = null!;

    public virtual TAI_KHOAN MaNhanVienNavigation { get; set; } = null!;
}
