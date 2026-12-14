using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class KHO_HANG
{
    public string MaKho { get; set; } = null!;

    public string MaChiNhanh { get; set; } = null!;

    public string TenKho { get; set; } = null!;

    public bool TrangThai { get; set; }

    public virtual CHI_NHANH MaChiNhanhNavigation { get; set; } = null!;

    public virtual ICollection<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOMaKhoDichNavigations { get; set; } = new List<PHIEU_CHUYEN_KHO>();

    public virtual ICollection<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOMaKhoNguonNavigations { get; set; } = new List<PHIEU_CHUYEN_KHO>();

    public virtual ICollection<PHIEU_NHAP> PHIEU_NHAPs { get; set; } = new List<PHIEU_NHAP>();

    public virtual ICollection<PHIEU_XUAT> PHIEU_XUATs { get; set; } = new List<PHIEU_XUAT>();

    public virtual ICollection<TON_KHO> TON_KHOs { get; set; } = new List<TON_KHO>();
}
