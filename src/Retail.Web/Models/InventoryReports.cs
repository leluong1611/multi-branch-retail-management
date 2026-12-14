namespace Retail.Web.Models;

public sealed record MovementRow(long MaBienDong, string MaChiNhanh, string MaKho, string MaHangHoa,
    string LoaiBienDong, int SoLuongBienDong, DateTimeOffset ThoiGianBienDong, string? MaChungTu);

public sealed record InventoryBalanceRow(string MaChiNhanh, string MaKho, string MaHangHoa, string TenHangHoa,
    long DauKy, long Nhap, long Xuat, long CuoiKy);

public sealed record TopSellerRow(string MaHangHoa, string TenHangHoa, long SoLuong, decimal DoanhThu);
public sealed record LoyaltyReportRow(string MaChiNhanh, long ThanhVien, long HoaDonThanhVien, long DiemDaTich);
public sealed record InTransitRow(string MaKhoNguon, string MaKhoDich, string MaHangHoa, string TenHangHoa,
    long SoLuong, long SoPhieu);

public sealed record WarehouseRecord(string Loai, string MaPhieu, string MaKho, string MaNhanVien,
    DateTimeOffset ThoiGianLap, string TrangThai, string GhiChu, string MaChiNhanh);

public sealed record WarehouseRecordLine(string MaHangHoa, int SoLuong, decimal? GiaNhap);
public sealed record WarehouseRecordDetail(WarehouseRecord Document, IReadOnlyList<WarehouseRecordLine> Lines);
