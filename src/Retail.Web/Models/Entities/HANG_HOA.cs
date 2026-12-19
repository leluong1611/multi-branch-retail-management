using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class HANG_HOA
{
    public string MaHangHoa { get; set; } = null!;

    public string TenHangHoa { get; set; } = null!;

    public string MaDanhMuc { get; set; } = null!;

    public string DonViTinh { get; set; } = null!;

    public decimal GiaBan { get; set; }

    public string LoaiQuanLyHSD { get; set; } = null!;

    public bool TrangThai { get; set; }

    public string? MaVach { get; set; }

    public virtual ICollection<CHI_TIET_CHUYEN_KHO> CHI_TIET_CHUYEN_KHOs { get; set; } = new List<CHI_TIET_CHUYEN_KHO>();

    public virtual ICollection<CHI_TIET_HOA_DON> CHI_TIET_HOA_DONs { get; set; } = new List<CHI_TIET_HOA_DON>();

    public virtual ICollection<CHI_TIET_PHIEU_NHAP> CHI_TIET_PHIEU_NHAPs { get; set; } = new List<CHI_TIET_PHIEU_NHAP>();

    public virtual ICollection<CHI_TIET_PHIEU_XUAT> CHI_TIET_PHIEU_XUATs { get; set; } = new List<CHI_TIET_PHIEU_XUAT>();

    public virtual DANH_MUC MaDanhMucNavigation { get; set; } = null!;

    public virtual ICollection<TON_KHO> TON_KHOs { get; set; } = new List<TON_KHO>();
}
