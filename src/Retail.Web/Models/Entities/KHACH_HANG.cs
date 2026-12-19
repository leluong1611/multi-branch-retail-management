using System;
using System.Collections.Generic;

namespace Retail.Web.Models.Entities;

public partial class KHACH_HANG
{
    public string MaKhachHang { get; set; } = null!;

    public string HoTen { get; set; } = null!;

    public string SoDienThoai { get; set; } = null!;

    public DateOnly NgayDangKy { get; set; }

    public int SoDiemHienCo { get; set; }

    public virtual ICollection<HOA_DON> HOA_DONs { get; set; } = new List<HOA_DON>();

    public virtual ICollection<LICH_SU_DIEM> LICH_SU_DIEMs { get; set; } = new List<LICH_SU_DIEM>();
}
