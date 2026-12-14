using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class LICH_SU_DIEM
{
    public long MaLichSuDiem { get; set; }

    public string MaKhachHang { get; set; } = null!;

    public string MaHoaDon { get; set; } = null!;

    public string LoaiBienDong { get; set; } = null!;

    public int SoDiemThayDoi { get; set; }

    public DateTimeOffset ThoiGianBienDong { get; set; }

    public virtual HOA_DON MaHoaDonNavigation { get; set; } = null!;

    public virtual KHACH_HANG MaKhachHangNavigation { get; set; } = null!;
}
