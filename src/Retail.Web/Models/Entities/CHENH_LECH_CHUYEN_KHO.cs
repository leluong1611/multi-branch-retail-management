using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class CHENH_LECH_CHUYEN_KHO
{
    public long MaChenhLech { get; set; }

    public long MaChiTietChuyen { get; set; }

    public int SoLuongKiemDem { get; set; }

    public int SoLuongThatThoat { get; set; }

    public string? LyDoChenhLech { get; set; }

    public string? MaNVXuLy { get; set; }

    public DateTimeOffset? ThoiGianXuLy { get; set; }

    public string TrangThaiXuLy { get; set; } = null!;

    public virtual CHI_TIET_CHUYEN_KHO MaChiTietChuyenNavigation { get; set; } = null!;

    public virtual TAI_KHOAN? MaNVXuLyNavigation { get; set; }
}
