namespace Retail.Web.Models;

public static class RetailUi
{
    public static string Role(string? code) => code switch
    {
        "VT01" => "Quản trị viên", "VT02" => "Quản lý toàn chuỗi", "VT03" => "Quản lý chi nhánh",
        "VT04" => "Nhân viên kho", "VT05" => "Nhân viên bán hàng", _ => code ?? "—"
    };

    public static string Status(string? code) => code switch
    {
        "NHAP" => "Bản nháp", "XAC_NHAN" => "Đã xác nhận", "DANG_CHUYEN" => "Đang chuyển",
        "CHO_XU_LY" => "Chờ xử lý", "DA_XU_LY" => "Đã xử lý", "HOAN_TAT" => "Hoàn tất",
        "NHAP_KHO" => "Nhập kho", "XUAT_KHO" => "Xuất kho", "NHAP_CHUYEN" => "Nhận chuyển",
        "XUAT_CHUYEN" => "Xuất chuyển", "XUAT_BAN" => "Xuất bán",
        "TIEN_MAT" => "Tiền mặt", "CHUYEN_KHOAN" => "Chuyển khoản giả lập", _ => code ?? "—"
    };

    public static string Tone(string? code) => code switch
    {
        "HOAN_TAT" or "XAC_NHAN" or "DA_XU_LY" => "success",
        "DANG_CHUYEN" => "info", "CHO_XU_LY" => "warning", _ => "neutral"
    };
}

public sealed record RetailNav(string Group, string Icon, string Name, string Controller, string Action, string Roles, string? Section = null);
public sealed record UiOption(string Code, string Name, string? Detail, decimal? Price, int? Stock);
public sealed record DashboardPoint(string Label, decimal Value);
public sealed record PriceVersion(decimal Price, DateTime FromUtc);
