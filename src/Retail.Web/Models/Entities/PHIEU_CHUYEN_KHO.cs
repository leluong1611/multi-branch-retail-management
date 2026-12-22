using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class PHIEU_CHUYEN_KHO
{
    public string MaPhieuChuyen { get; set; } = null!;

    public string MaKhoNguon { get; set; } = null!;

    public string MaKhoDich { get; set; } = null!;

    public string MaNVLap { get; set; } = null!;

    public string? MaNVXuat { get; set; }

    public string? MaNVNhan { get; set; }

    public DateTimeOffset ThoiGianLap { get; set; }

    public DateTimeOffset? ThoiGianXuat { get; set; }

    public DateTimeOffset? ThoiGianNhan { get; set; }

    public string TrangThai { get; set; } = null!;

    public virtual ICollection<CHI_TIET_CHUYEN_KHO> CHI_TIET_CHUYEN_KHOs { get; set; } = new List<CHI_TIET_CHUYEN_KHO>();

    public virtual KHO_HANG MaKhoDichNavigation { get; set; } = null!;

    public virtual KHO_HANG MaKhoNguonNavigation { get; set; } = null!;

    public virtual TAI_KHOAN MaNVLapNavigation { get; set; } = null!;

    public virtual TAI_KHOAN? MaNVNhanNavigation { get; set; }

    public virtual TAI_KHOAN? MaNVXuatNavigation { get; set; }
}
