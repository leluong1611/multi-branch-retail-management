using System.Data;
using Microsoft.Data.SqlClient;
using Xunit;

namespace Retail.SqlTests;

[Collection("SQL Server")]
public sealed class ConcurrentSales(SqlFixture fixture)
{
    [Fact]
    public async Task Only_one_sale_can_take_the_last_unit()
    {
        await using var setup = await fixture.OpenAsync();
        const string fixtures = """
            SELECT TOP (1) seller.MaNhanVien, staff.MaNhanVien, k.MaKho,
                   (SELECT TOP (1) MaNhaCungCap FROM dbo.NHA_CUNG_CAP ORDER BY MaNhaCungCap),
                   (SELECT TOP (1) MaDanhMuc FROM dbo.DANH_MUC ORDER BY MaDanhMuc)
            FROM dbo.KHO_HANG k
            JOIN dbo.TAI_KHOAN seller ON seller.MaChiNhanh=k.MaChiNhanh AND seller.MaVaiTro='VT05' AND seller.TrangThai=1
            JOIN dbo.TAI_KHOAN staff ON staff.MaChiNhanh=k.MaChiNhanh AND staff.MaVaiTro='VT04' AND staff.TrangThai=1
            WHERE k.TrangThai=1
            ORDER BY k.MaKho,seller.MaNhanVien,staff.MaNhanVien;
            """;
        await using var read = new SqlCommand(fixtures, setup);
        await using var reader = await read.ExecuteReaderAsync();
        Assert.True(await reader.ReadAsync());
        var seller = reader.GetString(0);
        var staff = reader.GetString(1);
        var warehouse = reader.GetString(2);
        var supplier = reader.GetString(3);
        var category = reader.GetString(4);
        await reader.DisposeAsync();

        var item = NewId();
        var first = NewId();
        var second = NewId();
        await SqlFixture.ExecuteAsync(setup, """
            INSERT dbo.HANG_HOA(MaHangHoa,TenHangHoa,MaDanhMuc,DonViTinh,GiaBan,LoaiQuanLyHSD)
            VALUES(@item,N'Concurrency test',@category,N'Cái',20000,'KHONG_HSD');
            EXEC dbo.sp_TaoPhieuNhap @receipt,@warehouse,@staff,@supplier;
            EXEC dbo.sp_ThemChiTietPhieuNhap @receipt,@staff,@item,1,10000;
            EXEC dbo.sp_XacNhanPhieuNhap @receipt,@staff;
            EXEC dbo.sp_TaoHoaDon @first,@seller,NULL;
            EXEC dbo.sp_TaoHoaDon @second,@seller,NULL;
            EXEC dbo.sp_ThemChiTietHoaDon @first,@seller,@item,1;
            EXEC dbo.sp_ThemChiTietHoaDon @second,@seller,@item,1;
            """, Key("@item", item), Key("@category", category), Key("@receipt", NewId()),
            Key("@warehouse", warehouse), Key("@staff", staff), Key("@supplier", supplier),
            Key("@first", first), Key("@second", second), Key("@seller", seller));

        await using var firstConnection = await fixture.OpenAsync();
        await using var secondConnection = await fixture.OpenAsync();
        var outcomes = await Task.WhenAll(Pay(firstConnection, first), Pay(secondConnection, second));
        Assert.Equal(new[] { 0, 51205 }, outcomes.Order().ToArray());
        await SqlFixture.ExecuteAsync(setup, """
            IF (SELECT COUNT(*) FROM dbo.THANH_TOAN WHERE MaHoaDon IN (@first,@second))<>1
                THROW 53025,'Exactly one payment expected.',1;
            IF NOT EXISTS(SELECT 1 FROM dbo.TON_KHO WHERE MaKho=@warehouse AND MaHangHoa=@item AND SoLuongTon=0)
                THROW 53026,'Last unit was not deducted exactly once.',1;
            """, Key("@first", first), Key("@second", second), Key("@warehouse", warehouse), Key("@item", item));

        async Task<int> Pay(SqlConnection connection, string id)
        {
            try
            {
                await SqlFixture.ExecuteAsync(connection,
                    "EXEC dbo.sp_ThanhToanHoaDon @id,@seller,'TIEN_MAT',20000;",
                    Key("@id", id), Key("@seller", seller));
                return 0;
            }
            catch (SqlException error)
            {
                return error.Number;
            }
        }
    }

    private static string NewId() => Guid.NewGuid().ToString("N");
    private static SqlParameter Key(string key, string value) => new(key, SqlDbType.VarChar, 32) { Value = value };
}
