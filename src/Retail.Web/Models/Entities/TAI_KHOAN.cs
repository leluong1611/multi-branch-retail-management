using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class TAI_KHOAN
{
    public string MaNhanVien { get; set; } = null!;

    public string HoTen { get; set; } = null!;

    public string TenDangNhap { get; set; } = null!;

    public string MatKhauHash { get; set; } = null!;

    public string MaVaiTro { get; set; } = null!;

    public string? MaChiNhanh { get; set; }

    public bool TrangThai { get; set; }

    public virtual ICollection<CHENH_LECH_CHUYEN_KHO> CHENH_LECH_CHUYEN_KHOs { get; set; } = new List<CHENH_LECH_CHUYEN_KHO>();

    public virtual ICollection<HOA_DON> HOA_DONs { get; set; } = new List<HOA_DON>();

    public virtual CHI_NHANH? MaChiNhanhNavigation { get; set; }

    public virtual VAI_TRO MaVaiTroNavigation { get; set; } = null!;

    public virtual ICollection<NHAT_KY_HE_THONG> NHAT_KY_HE_THONGs { get; set; } = new List<NHAT_KY_HE_THONG>();

    public virtual ICollection<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOMaNVLapNavigations { get; set; } = new List<PHIEU_CHUYEN_KHO>();

    public virtual ICollection<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOMaNVNhanNavigations { get; set; } = new List<PHIEU_CHUYEN_KHO>();

    public virtual ICollection<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOMaNVXuatNavigations { get; set; } = new List<PHIEU_CHUYEN_KHO>();

    public virtual ICollection<PHIEU_NHAP> PHIEU_NHAPs { get; set; } = new List<PHIEU_NHAP>();

    public virtual ICollection<PHIEU_XUAT> PHIEU_XUATs { get; set; } = new List<PHIEU_XUAT>();
}
