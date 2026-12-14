using System.ComponentModel.DataAnnotations;

namespace Retail.Web.Models;

public sealed class ChangePasswordInput
{
    [Required(ErrorMessage = "Nhập mật khẩu hiện tại.")]
    public string CurrentPassword { get; set; } = "";

    [Required(ErrorMessage = "Nhập mật khẩu mới.")]
    public string NewPassword { get; set; } = "";

    [Required(ErrorMessage = "Nhập lại mật khẩu mới.")]
    [Compare(nameof(NewPassword), ErrorMessage = "Mật khẩu nhập lại không khớp.")]
    public string ConfirmPassword { get; set; } = "";
}
