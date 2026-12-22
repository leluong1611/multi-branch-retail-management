using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class HOA_DON
{
    public string MaHoaDon { get; set; } = null!;

    public string MaChiNhanh { get; set; } = null!;

    public string MaNhanVien { get; set; } = null!;

    public string? MaKhachHang { get; set; }

    public DateTimeOffset ThoiGianLap { get; set; }

    public DateTimeOffset? ThoiGianHoanTat { get; set; }

    public string TrangThai { get; set; } = null!;

    public virtual ICollection<CHI_TIET_HOA_DON> CHI_TIET_HOA_DONs { get; set; } = new List<CHI_TIET_HOA_DON>();

    public virtual LICH_SU_DIEM? LICH_SU_DIEM { get; set; }

    public virtual CHI_NHANH MaChiNhanhNavigation { get; set; } = null!;

    public virtual KHACH_HANG? MaKhachHangNavigation { get; set; }

    public virtual TAI_KHOAN MaNhanVienNavigation { get; set; } = null!;

    public virtual THANH_TOAN? THANH_TOAN { get; set; }
}
