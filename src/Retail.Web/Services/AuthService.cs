using System.Data;
using System.Text;
using System.Security.Cryptography;
using Microsoft.Data.SqlClient;
using Retail.Web.Data;

namespace Retail.Web.Services;

public sealed record LoginAccount(string MaNhanVien, string HoTen, string TenDangNhap,
    string MaVaiTro, string? MaChiNhanh, string CredentialStamp);

public sealed class AuthService(RuntimeDatabase database, ILogger<AuthService> logger)
{
    public const string PasswordPolicyMessage = "Mật khẩu mới cần ít nhất 12 ký tự và tối đa 72 byte UTF-8.";

    public static bool MeetsPasswordPolicy(string? password) =>
        !string.IsNullOrWhiteSpace(password) && password.Length >= 12 && Encoding.UTF8.GetByteCount(password) <= 72;

    public async Task<bool> ChangePasswordAsync(string username, string employee, string stamp,
        string currentPassword, string newPassword, CancellationToken ct)
    {
        var account = await AuthenticateAsync(username, currentPassword, ct);
        if (account is null || account.MaNhanVien != employee || account.CredentialStamp != stamp)
            return false;

        var hash = BCrypt.Net.BCrypt.HashPassword(newPassword);
        await using var connection = new SqlConnection(database.ConnectionString);
        await connection.OpenAsync(ct);
        await using var command = new SqlCommand("dbo.sp_WebDoiMatKhau", connection)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 15
        };
        command.Parameters.Add("@employee", SqlDbType.VarChar, 32).Value = employee;
        command.Parameters.Add("@stamp", SqlDbType.VarChar, 64).Value = stamp;
        command.Parameters.Add("@hash", SqlDbType.NVarChar, 255).Value = hash;
        try
        {
            await command.ExecuteNonQueryAsync(ct);
            return true;
        }
        catch (SqlException error) when (error.Number == 51404)
        {
            return false;
        }
    }

    public async Task<LoginAccount?> AuthenticateAsync(string username, string password, CancellationToken ct)
    {
        username = username.Trim();
        if (username.Length is 0 or > 100 || Encoding.UTF8.GetByteCount(password) > 72)
            return null;

        await using var connection = new SqlConnection(database.ConnectionString);
        await connection.OpenAsync(ct);
        await using var command = new SqlCommand("dbo.sp_TimTaiKhoanDangNhap", connection)
        {
            CommandType = CommandType.StoredProcedure,
            CommandTimeout = 15
        };
        command.Parameters.Add("@TenDangNhap", SqlDbType.NVarChar, 100).Value = username;
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        if (!await reader.ReadAsync(ct)) return null;
        if (!reader.GetBoolean(reader.GetOrdinal("TrangThai"))) return null;
        var role = reader.GetString(reader.GetOrdinal("MaVaiTro"));
        if (role is not ("VT01" or "VT02" or "VT03" or "VT04" or "VT05")) return null;
        var branchIndex = reader.GetOrdinal("MaChiNhanh");
        var branch = reader.IsDBNull(branchIndex) ? null : reader.GetString(branchIndex);
        if ((role is "VT03" or "VT04" or "VT05") && string.IsNullOrWhiteSpace(branch)) return null;
        var hash = reader.GetString(reader.GetOrdinal("MatKhauHash"));
        try
        {
            if (!BCrypt.Net.BCrypt.Verify(password, hash)) return null;
        }
        catch (Exception)
        {
            // Never log plaintext passwords or stored hashes.
            logger.LogWarning("BCrypt could not verify the stored credential.");
            return null;
        }
        return new LoginAccount(reader.GetString(reader.GetOrdinal("MaNhanVien")),
            reader.GetString(reader.GetOrdinal("HoTen")), reader.GetString(reader.GetOrdinal("TenDangNhap")),
            role, branch, Convert.ToHexString(SHA256.HashData(Encoding.Unicode.GetBytes(hash))));
    }
}
