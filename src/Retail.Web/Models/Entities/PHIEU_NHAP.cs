using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class PHIEU_NHAP
{
    public string MaPhieuNhap { get; set; } = null!;

    public string MaKho { get; set; } = null!;

    public string MaNhaCungCap { get; set; } = null!;

    public string MaNhanVien { get; set; } = null!;

    public DateTimeOffset ThoiGianLap { get; set; }

    public DateTimeOffset? ThoiGianXacNhan { get; set; }

    public string TrangThai { get; set; } = null!;

    public virtual ICollection<CHI_TIET_PHIEU_NHAP> CHI_TIET_PHIEU_NHAPs { get; set; } = new List<CHI_TIET_PHIEU_NHAP>();

    public virtual KHO_HANG MaKhoNavigation { get; set; } = null!;

    public virtual NHA_CUNG_CAP MaNhaCungCapNavigation { get; set; } = null!;

    public virtual TAI_KHOAN MaNhanVienNavigation { get; set; } = null!;
}
