using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class NHAT_KY_HE_THONG
{
    public long MaNhatKy { get; set; }

    public string? MaNhanVien { get; set; }

    public string NguonThaoTac { get; set; } = null!;

    public DateTimeOffset ThoiGianThaoTac { get; set; }

    public string LoaiHanhDong { get; set; } = null!;

    public string? LoaiDoiTuong { get; set; }

    public string? MaDoiTuong { get; set; }

    public string? DuLieuTruoc { get; set; }

    public string? DuLieuSau { get; set; }

    public virtual TAI_KHOAN? MaNhanVienNavigation { get; set; }
}
