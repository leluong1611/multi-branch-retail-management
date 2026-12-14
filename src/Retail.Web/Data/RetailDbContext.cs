using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using Retail.Web.Models.Entities;

namespace Retail.Web.Data;

public partial class RetailDbContext : DbContext
{
    public RetailDbContext(DbContextOptions<RetailDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<BIEN_DONG_KHO> BIEN_DONG_KHOs { get; set; }

    public virtual DbSet<CHENH_LECH_CHUYEN_KHO> CHENH_LECH_CHUYEN_KHOs { get; set; }

    public virtual DbSet<CHI_NHANH> CHI_NHANHs { get; set; }

    public virtual DbSet<CHI_TIET_CHUYEN_KHO> CHI_TIET_CHUYEN_KHOs { get; set; }

    public virtual DbSet<CHI_TIET_HOA_DON> CHI_TIET_HOA_DONs { get; set; }

    public virtual DbSet<CHI_TIET_PHIEU_NHAP> CHI_TIET_PHIEU_NHAPs { get; set; }

    public virtual DbSet<CHI_TIET_PHIEU_XUAT> CHI_TIET_PHIEU_XUATs { get; set; }

    public virtual DbSet<DANH_MUC> DANH_MUCs { get; set; }

    public virtual DbSet<HANG_HOA> HANG_HOAs { get; set; }

    public virtual DbSet<HOA_DON> HOA_DONs { get; set; }

    public virtual DbSet<KHACH_HANG> KHACH_HANGs { get; set; }

    public virtual DbSet<KHO_HANG> KHO_HANGs { get; set; }

    public virtual DbSet<LICH_SU_DIEM> LICH_SU_DIEMs { get; set; }

    public virtual DbSet<NHAT_KY_HE_THONG> NHAT_KY_HE_THONGs { get; set; }

    public virtual DbSet<NHA_CUNG_CAP> NHA_CUNG_CAPs { get; set; }

    public virtual DbSet<PHIEU_CHUYEN_KHO> PHIEU_CHUYEN_KHOs { get; set; }

    public virtual DbSet<PHIEU_NHAP> PHIEU_NHAPs { get; set; }

    public virtual DbSet<PHIEU_XUAT> PHIEU_XUATs { get; set; }

    public virtual DbSet<TAI_KHOAN> TAI_KHOANs { get; set; }

    public virtual DbSet<THANH_TOAN> THANH_TOANs { get; set; }

    public virtual DbSet<TON_KHO> TON_KHOs { get; set; }

    public virtual DbSet<VAI_TRO> VAI_TROs { get; set; }

    public virtual DbSet<vw_DanhMucCongKhai> vw_DanhMucCongKhais { get; set; }

    public virtual DbSet<vw_DoanhThuNgay> vw_DoanhThuNgays { get; set; }

    public virtual DbSet<vw_TonKho> vw_TonKhos { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<BIEN_DONG_KHO>(entity =>
        {
            entity.HasKey(e => e.MaBienDong);

            entity.ToTable("BIEN_DONG_KHO");

            entity.HasIndex(e => new { e.MaKho, e.MaHangHoa, e.ThoiGianBienDong }, "IX_BDK_KHO_HH_TIME");

            entity.HasIndex(e => e.MaChiTietHoaDon, "UX_BDK_BAN")
                .IsUnique()
                .HasFilter("([MaChiTietHoaDon] IS NOT NULL)")
                .HasFillFactor(100);

            entity.HasIndex(e => new { e.MaChiTietChuyen, e.LoaiBienDong }, "UX_BDK_CHUYEN")
                .IsUnique()
                .HasFilter("([MaChiTietChuyen] IS NOT NULL)")
                .HasFillFactor(100);

            entity.HasIndex(e => e.MaChiTietNhap, "UX_BDK_NHAP")
                .IsUnique()
                .HasFilter("([MaChiTietNhap] IS NOT NULL)")
                .HasFillFactor(100);

            entity.HasIndex(e => e.MaChiTietXuat, "UX_BDK_XUAT")
                .IsUnique()
                .HasFilter("([MaChiTietXuat] IS NOT NULL)")
                .HasFillFactor(100);

            entity.Property(e => e.LoaiBienDong)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianBienDong).HasDefaultValueSql("(sysdatetimeoffset())");

            entity.HasOne(d => d.MaChiTietChuyenNavigation).WithMany(p => p.BIEN_DONG_KHOs)
                .HasForeignKey(d => d.MaChiTietChuyen)
                .HasConstraintName("FK_BDK_CHUYEN");

            entity.HasOne(d => d.MaChiTietHoaDonNavigation).WithOne(p => p.BIEN_DONG_KHO)
                .HasForeignKey<BIEN_DONG_KHO>(d => d.MaChiTietHoaDon)
                .HasConstraintName("FK_BDK_BAN");

            entity.HasOne(d => d.MaChiTietNhapNavigation).WithOne(p => p.BIEN_DONG_KHO)
                .HasForeignKey<BIEN_DONG_KHO>(d => d.MaChiTietNhap)
                .HasConstraintName("FK_BDK_NHAP");

            entity.HasOne(d => d.MaChiTietXuatNavigation).WithOne(p => p.BIEN_DONG_KHO)
                .HasForeignKey<BIEN_DONG_KHO>(d => d.MaChiTietXuat)
                .HasConstraintName("FK_BDK_XUAT");

            entity.HasOne(d => d.TON_KHO).WithMany(p => p.BIEN_DONG_KHOs)
                .HasForeignKey(d => new { d.MaKho, d.MaHangHoa })
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_BDK_TONKHO");
        });

        modelBuilder.Entity<CHENH_LECH_CHUYEN_KHO>(entity =>
        {
            entity.HasKey(e => e.MaChenhLech);

            entity.ToTable("CHENH_LECH_CHUYEN_KHO");

            entity.HasIndex(e => e.MaChiTietChuyen, "UQ_CHENH_LECH_CHUYEN_KHO_MaChiTietChuyen").IsUnique();

            entity.Property(e => e.LyDoChenhLech).HasMaxLength(500);
            entity.Property(e => e.MaNVXuLy)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TrangThaiXuLy)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("CHO_XU_LY");

            entity.HasOne(d => d.MaChiTietChuyenNavigation).WithOne(p => p.CHENH_LECH_CHUYEN_KHO)
                .HasForeignKey<CHENH_LECH_CHUYEN_KHO>(d => d.MaChiTietChuyen)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CLCK_CHITIET");

            entity.HasOne(d => d.MaNVXuLyNavigation).WithMany(p => p.CHENH_LECH_CHUYEN_KHOs)
                .HasForeignKey(d => d.MaNVXuLy)
                .HasConstraintName("FK_CLCK_NHANVIEN");
        });

        modelBuilder.Entity<CHI_NHANH>(entity =>
        {
            entity.HasKey(e => e.MaChiNhanh);

            entity.ToTable("CHI_NHANH");

            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.DiaChi).HasMaxLength(255);
            entity.Property(e => e.SoDienThoai)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TenChiNhanh).HasMaxLength(150);
            entity.Property(e => e.TrangThai).HasDefaultValue(true);
        });

        modelBuilder.Entity<CHI_TIET_CHUYEN_KHO>(entity =>
        {
            entity.HasKey(e => e.MaChiTietChuyen);

            entity.ToTable("CHI_TIET_CHUYEN_KHO");

            entity.HasIndex(e => new { e.MaPhieuChuyen, e.MaHangHoa }, "UQ_CTCK_HANGHOA").IsUnique();

            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaPhieuChuyen)
                .HasMaxLength(32)
                .IsUnicode(false);

            entity.HasOne(d => d.MaHangHoaNavigation).WithMany(p => p.CHI_TIET_CHUYEN_KHOs)
                .HasForeignKey(d => d.MaHangHoa)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTCK_HANGHOA");

            entity.HasOne(d => d.MaPhieuChuyenNavigation).WithMany(p => p.CHI_TIET_CHUYEN_KHOs)
                .HasForeignKey(d => d.MaPhieuChuyen)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTCK_PHIEUCHUYEN");
        });

        modelBuilder.Entity<CHI_TIET_HOA_DON>(entity =>
        {
            entity.HasKey(e => e.MaChiTietHoaDon);

            entity.ToTable("CHI_TIET_HOA_DON");

            entity.HasIndex(e => e.MaHangHoa, "IX_CTHD_HH");

            entity.HasIndex(e => new { e.MaHoaDon, e.MaHangHoa }, "UQ_CTHD_HANGHOA").IsUnique();

            entity.Property(e => e.DonGiaBan).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaHoaDon)
                .HasMaxLength(32)
                .IsUnicode(false);

            entity.HasOne(d => d.MaHangHoaNavigation).WithMany(p => p.CHI_TIET_HOA_DONs)
                .HasForeignKey(d => d.MaHangHoa)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTHD_HANGHOA");

            entity.HasOne(d => d.MaHoaDonNavigation).WithMany(p => p.CHI_TIET_HOA_DONs)
                .HasForeignKey(d => d.MaHoaDon)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTHD_HOADON");
        });

        modelBuilder.Entity<CHI_TIET_PHIEU_NHAP>(entity =>
        {
            entity.HasKey(e => e.MaChiTietNhap);

            entity.ToTable("CHI_TIET_PHIEU_NHAP");

            entity.Property(e => e.GiaNhap).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaPhieuNhap)
                .HasMaxLength(32)
                .IsUnicode(false);

            entity.HasOne(d => d.MaHangHoaNavigation).WithMany(p => p.CHI_TIET_PHIEU_NHAPs)
                .HasForeignKey(d => d.MaHangHoa)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTPN_HANGHOA");

            entity.HasOne(d => d.MaPhieuNhapNavigation).WithMany(p => p.CHI_TIET_PHIEU_NHAPs)
                .HasForeignKey(d => d.MaPhieuNhap)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTPN_PHIEUNHAP");
        });

        modelBuilder.Entity<CHI_TIET_PHIEU_XUAT>(entity =>
        {
            entity.HasKey(e => e.MaChiTietXuat);

            entity.ToTable("CHI_TIET_PHIEU_XUAT");

            entity.HasIndex(e => new { e.MaPhieuXuat, e.MaHangHoa }, "UQ_CTPX_HANGHOA").IsUnique();

            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaPhieuXuat)
                .HasMaxLength(32)
                .IsUnicode(false);

            entity.HasOne(d => d.MaHangHoaNavigation).WithMany(p => p.CHI_TIET_PHIEU_XUATs)
                .HasForeignKey(d => d.MaHangHoa)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTPX_HANGHOA");

            entity.HasOne(d => d.MaPhieuXuatNavigation).WithMany(p => p.CHI_TIET_PHIEU_XUATs)
                .HasForeignKey(d => d.MaPhieuXuat)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_CTPX_PHIEUXUAT");
        });

        modelBuilder.Entity<DANH_MUC>(entity =>
        {
            entity.HasKey(e => e.MaDanhMuc);

            entity.ToTable("DANH_MUC");

            entity.Property(e => e.MaDanhMuc)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaDanhMucCha)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MoTa).HasMaxLength(500);
            entity.Property(e => e.TenDanhMuc).HasMaxLength(150);

            entity.HasOne(d => d.MaDanhMucChaNavigation).WithMany(p => p.InverseMaDanhMucChaNavigation)
                .HasForeignKey(d => d.MaDanhMucCha)
                .HasConstraintName("FK_DANHMUC_CHA");
        });

        modelBuilder.Entity<HANG_HOA>(entity =>
        {
            entity.HasKey(e => e.MaHangHoa);

            entity
                .ToTable("HANG_HOA", tb => tb.HasTrigger("trg_HangHoa_Audit"))
                .ToTable(tb => tb.IsTemporal(ttb =>
                    {
                        ttb.UseHistoryTable("HANG_HOA_HISTORY", "dbo");
                        ttb
                            .HasPeriodStart("SysStartTime")
                            .HasColumnName("SysStartTime");
                        ttb
                            .HasPeriodEnd("SysEndTime")
                            .HasColumnName("SysEndTime");
                    }));

            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.DonViTinh).HasMaxLength(50);
            entity.Property(e => e.GiaBan).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.LoaiQuanLyHSD)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.MaDanhMuc)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaVach)
                .HasMaxLength(64)
                .IsUnicode(false);
            entity.Property(e => e.TenHangHoa).HasMaxLength(200);
            entity.Property(e => e.TrangThai).HasDefaultValue(true);

            entity.HasOne(d => d.MaDanhMucNavigation).WithMany(p => p.HANG_HOAs)
                .HasForeignKey(d => d.MaDanhMuc)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_HANGHOA_DANHMUC");
        });

        modelBuilder.Entity<HOA_DON>(entity =>
        {
            entity.HasKey(e => e.MaHoaDon);

            entity.ToTable("HOA_DON", tb => tb.HasTrigger("trg_HoaDon_TichDiem"));

            entity.HasIndex(e => new { e.MaChiNhanh, e.ThoiGianHoanTat }, "IX_HD_CN_TIME");

            entity.Property(e => e.MaHoaDon)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKhachHang)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNhanVien)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianLap).HasDefaultValueSql("(sysdatetimeoffset())");
            entity.Property(e => e.TrangThai)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("NHAP");

            entity.HasOne(d => d.MaChiNhanhNavigation).WithMany(p => p.HOA_DONs)
                .HasForeignKey(d => d.MaChiNhanh)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_HD_CHINHANH");

            entity.HasOne(d => d.MaKhachHangNavigation).WithMany(p => p.HOA_DONs)
                .HasForeignKey(d => d.MaKhachHang)
                .HasConstraintName("FK_HD_KHACHHANG");

            entity.HasOne(d => d.MaNhanVienNavigation).WithMany(p => p.HOA_DONs)
                .HasForeignKey(d => d.MaNhanVien)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_HD_NHANVIEN");
        });

        modelBuilder.Entity<KHACH_HANG>(entity =>
        {
            entity.HasKey(e => e.MaKhachHang);

            entity.ToTable("KHACH_HANG");

            entity.HasIndex(e => e.SoDienThoai, "UQ_KHACH_HANG_SoDienThoai").IsUnique();

            entity.Property(e => e.MaKhachHang)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.HoTen).HasMaxLength(150);
            entity.Property(e => e.NgayDangKy).HasDefaultValueSql("(CONVERT([date],sysdatetime()))");
            entity.Property(e => e.SoDienThoai)
                .HasMaxLength(32)
                .IsUnicode(false);
        });

        modelBuilder.Entity<KHO_HANG>(entity =>
        {
            entity.HasKey(e => e.MaKho);

            entity.ToTable("KHO_HANG");

            entity.HasIndex(e => e.MaChiNhanh, "UQ_KHO_HANG_MaChiNhanh").IsUnique();

            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TenKho).HasMaxLength(150);
            entity.Property(e => e.TrangThai).HasDefaultValue(true);

            entity.HasOne(d => d.MaChiNhanhNavigation).WithOne(p => p.KHO_HANG)
                .HasForeignKey<KHO_HANG>(d => d.MaChiNhanh)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_KHO_CHINHANH");
        });

        modelBuilder.Entity<LICH_SU_DIEM>(entity =>
        {
            entity.HasKey(e => e.MaLichSuDiem);

            entity.ToTable("LICH_SU_DIEM");

            entity.HasIndex(e => e.MaHoaDon, "UQ_LICH_SU_DIEM_MaHoaDon").IsUnique();

            entity.Property(e => e.LoaiBienDong)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("TICH_DIEM");
            entity.Property(e => e.MaHoaDon)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKhachHang)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianBienDong).HasDefaultValueSql("(sysdatetimeoffset())");

            entity.HasOne(d => d.MaHoaDonNavigation).WithOne(p => p.LICH_SU_DIEM)
                .HasForeignKey<LICH_SU_DIEM>(d => d.MaHoaDon)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_LSD_HOADON");

            entity.HasOne(d => d.MaKhachHangNavigation).WithMany(p => p.LICH_SU_DIEMs)
                .HasForeignKey(d => d.MaKhachHang)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_LSD_KHACHHANG");
        });

        modelBuilder.Entity<NHAT_KY_HE_THONG>(entity =>
        {
            entity.HasKey(e => e.MaNhatKy);

            entity.ToTable("NHAT_KY_HE_THONG");

            entity.Property(e => e.LoaiDoiTuong).HasMaxLength(100);
            entity.Property(e => e.LoaiHanhDong).HasMaxLength(100);
            entity.Property(e => e.MaDoiTuong)
                .HasMaxLength(256)
                .IsUnicode(false);
            entity.Property(e => e.MaNhanVien)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.NguonThaoTac).HasMaxLength(30);
            entity.Property(e => e.ThoiGianThaoTac).HasDefaultValueSql("(sysdatetimeoffset())");

            entity.HasOne(d => d.MaNhanVienNavigation).WithMany(p => p.NHAT_KY_HE_THONGs)
                .HasForeignKey(d => d.MaNhanVien)
                .HasConstraintName("FK_NK_NHANVIEN");
        });

        modelBuilder.Entity<NHA_CUNG_CAP>(entity =>
        {
            entity.HasKey(e => e.MaNhaCungCap);

            entity.ToTable("NHA_CUNG_CAP");

            entity.Property(e => e.MaNhaCungCap)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.DiaChi).HasMaxLength(255);
            entity.Property(e => e.NguoiLienHe).HasMaxLength(150);
            entity.Property(e => e.SoDienThoai)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TenNhaCungCap).HasMaxLength(200);
        });

        modelBuilder.Entity<PHIEU_CHUYEN_KHO>(entity =>
        {
            entity.HasKey(e => e.MaPhieuChuyen);

            entity.ToTable("PHIEU_CHUYEN_KHO");

            entity.HasIndex(e => new { e.MaKhoDich, e.TrangThai }, "IX_PCK_DICH_STATUS");

            entity.Property(e => e.MaPhieuChuyen)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKhoDich)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKhoNguon)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNVLap)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNVNhan)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNVXuat)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianLap).HasDefaultValueSql("(sysdatetimeoffset())");
            entity.Property(e => e.TrangThai)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("NHAP");

            entity.HasOne(d => d.MaKhoDichNavigation).WithMany(p => p.PHIEU_CHUYEN_KHOMaKhoDichNavigations)
                .HasForeignKey(d => d.MaKhoDich)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PCK_KHODICH");

            entity.HasOne(d => d.MaKhoNguonNavigation).WithMany(p => p.PHIEU_CHUYEN_KHOMaKhoNguonNavigations)
                .HasForeignKey(d => d.MaKhoNguon)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PCK_KHONGUON");

            entity.HasOne(d => d.MaNVLapNavigation).WithMany(p => p.PHIEU_CHUYEN_KHOMaNVLapNavigations)
                .HasForeignKey(d => d.MaNVLap)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PCK_NVLAP");

            entity.HasOne(d => d.MaNVNhanNavigation).WithMany(p => p.PHIEU_CHUYEN_KHOMaNVNhanNavigations)
                .HasForeignKey(d => d.MaNVNhan)
                .HasConstraintName("FK_PCK_NVNHAN");

            entity.HasOne(d => d.MaNVXuatNavigation).WithMany(p => p.PHIEU_CHUYEN_KHOMaNVXuatNavigations)
                .HasForeignKey(d => d.MaNVXuat)
                .HasConstraintName("FK_PCK_NVXUAT");
        });

        modelBuilder.Entity<PHIEU_NHAP>(entity =>
        {
            entity.HasKey(e => e.MaPhieuNhap);

            entity.ToTable("PHIEU_NHAP");

            entity.HasIndex(e => new { e.MaKho, e.ThoiGianXacNhan }, "IX_PN_KHO_TIME");

            entity.Property(e => e.MaPhieuNhap)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNhaCungCap)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNhanVien)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianLap).HasDefaultValueSql("(sysdatetimeoffset())");
            entity.Property(e => e.TrangThai)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("NHAP");

            entity.HasOne(d => d.MaKhoNavigation).WithMany(p => p.PHIEU_NHAPs)
                .HasForeignKey(d => d.MaKho)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PN_KHO");

            entity.HasOne(d => d.MaNhaCungCapNavigation).WithMany(p => p.PHIEU_NHAPs)
                .HasForeignKey(d => d.MaNhaCungCap)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PN_NCC");

            entity.HasOne(d => d.MaNhanVienNavigation).WithMany(p => p.PHIEU_NHAPs)
                .HasForeignKey(d => d.MaNhanVien)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PN_NV");
        });

        modelBuilder.Entity<PHIEU_XUAT>(entity =>
        {
            entity.HasKey(e => e.MaPhieuXuat);

            entity.ToTable("PHIEU_XUAT");

            entity.Property(e => e.MaPhieuXuat)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.LyDoXuat).HasMaxLength(255);
            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaNhanVien)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.ThoiGianLap).HasDefaultValueSql("(sysdatetimeoffset())");
            entity.Property(e => e.TrangThai)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("NHAP");

            entity.HasOne(d => d.MaKhoNavigation).WithMany(p => p.PHIEU_XUATs)
                .HasForeignKey(d => d.MaKho)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PX_KHO");

            entity.HasOne(d => d.MaNhanVienNavigation).WithMany(p => p.PHIEU_XUATs)
                .HasForeignKey(d => d.MaNhanVien)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PX_NV");
        });

        modelBuilder.Entity<TAI_KHOAN>(entity =>
        {
            entity.HasKey(e => e.MaNhanVien);

            entity.ToTable("TAI_KHOAN");

            entity.HasIndex(e => e.TenDangNhap, "UQ_TAI_KHOAN_TenDangNhap").IsUnique();

            entity.Property(e => e.MaNhanVien)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.HoTen).HasMaxLength(150);
            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaVaiTro)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MatKhauHash).HasMaxLength(255);
            entity.Property(e => e.TenDangNhap).HasMaxLength(100);
            entity.Property(e => e.TrangThai).HasDefaultValue(true);

            entity.HasOne(d => d.MaChiNhanhNavigation).WithMany(p => p.TAI_KHOANs)
                .HasForeignKey(d => d.MaChiNhanh)
                .HasConstraintName("FK_TK_CHINHANH");

            entity.HasOne(d => d.MaVaiTroNavigation).WithMany(p => p.TAI_KHOANs)
                .HasForeignKey(d => d.MaVaiTro)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_TK_VAITRO");
        });

        modelBuilder.Entity<THANH_TOAN>(entity =>
        {
            entity.HasKey(e => e.MaThanhToan);

            entity.ToTable("THANH_TOAN");

            entity.HasIndex(e => e.MaHoaDon, "UQ_THANH_TOAN_MaHoaDon").IsUnique();

            entity.Property(e => e.MaHoaDon)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.PhuongThucThanhToan)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.SoTienThanhToan).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.ThoiGianThanhToan).HasDefaultValueSql("(sysdatetimeoffset())");

            entity.HasOne(d => d.MaHoaDonNavigation).WithOne(p => p.THANH_TOAN)
                .HasForeignKey<THANH_TOAN>(d => d.MaHoaDon)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_TT_HOADON");
        });

        modelBuilder.Entity<TON_KHO>(entity =>
        {
            entity.HasKey(e => new { e.MaKho, e.MaHangHoa }).HasName("PK_TONKHO");

            entity.ToTable("TON_KHO");

            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);

            entity.HasOne(d => d.MaHangHoaNavigation).WithMany(p => p.TON_KHOs)
                .HasForeignKey(d => d.MaHangHoa)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_TKHO_HANGHOA");

            entity.HasOne(d => d.MaKhoNavigation).WithMany(p => p.TON_KHOs)
                .HasForeignKey(d => d.MaKho)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_TKHO_KHO");
        });

        modelBuilder.Entity<VAI_TRO>(entity =>
        {
            entity.HasKey(e => e.MaVaiTro);

            entity.ToTable("VAI_TRO");

            entity.HasIndex(e => e.TenVaiTro, "UQ_VAI_TRO_TenVaiTro").IsUnique();

            entity.Property(e => e.MaVaiTro)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MoTa).HasMaxLength(500);
            entity.Property(e => e.TenVaiTro).HasMaxLength(100);
        });

        modelBuilder.Entity<vw_DanhMucCongKhai>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_DanhMucCongKhai");

            entity.Property(e => e.DonViTinh).HasMaxLength(50);
            entity.Property(e => e.GiaBan).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TenDanhMuc).HasMaxLength(150);
            entity.Property(e => e.TenHangHoa).HasMaxLength(200);
        });

        modelBuilder.Entity<vw_DoanhThuNgay>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_DoanhThuNgay");

            entity.Property(e => e.DoanhThu).HasColumnType("decimal(38, 0)");
            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
        });

        modelBuilder.Entity<vw_TonKho>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_TonKho");

            entity.Property(e => e.GiaBan).HasColumnType("decimal(18, 0)");
            entity.Property(e => e.MaChiNhanh)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaHangHoa)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.MaKho)
                .HasMaxLength(32)
                .IsUnicode(false);
            entity.Property(e => e.TenHangHoa).HasMaxLength(200);
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
