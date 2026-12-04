using System;
using System.Data;
using System.Data.SqlClient;

public class DAO_TAI_KHOAN : DAO_CoSo
{
    public void DangKy(HoSoTaiKhoan hoSo, string matKhauBam)
    {
        TruyVan("sp_TaiKhoan_DangKy", Ten(hoSo), Email(hoSo.Email), DienThoai(hoSo.DienThoai), MatKhauBam(matKhauBam));
    }

    public DataRow TimDangNhap(string email, string dienThoai)
    {
        return DongDau(TruyVan("sp_TaiKhoan_TimDangNhap", Email(email), DienThoai(dienThoai)));
    }

    public DanhTinhTaiKhoan DanhTinh(int id)
    {
        DataRow dong = DongDau(TruyVan("sp_TaiKhoan_DanhTinh", new SqlParameter("@Id", SqlDbType.Int) { Value = id }));
        if (dong == null)
            return null;

        return new DanhTinhTaiKhoan
        {
            Id = (int)dong["Id"],
            HoTen = (string)dong["HoTen"],
            Email = (string)dong["Email"],
            DienThoai = (string)dong["DienThoai"],
            VaiTro = (string)dong["VaiTro"],
            PhienBan = (int)dong["PhienBanXacThuc"]
        };
    }

    public string MatKhau(DanhTinhTaiKhoan taiKhoan)
    {
        DataRow dong = DongDau(TruyVan("sp_TaiKhoan_MatKhau", Id(taiKhoan), PhienBan(taiKhoan)));
        return dong == null ? null : (string)dong["MatKhauBam"];
    }

    public bool CapNhat(DanhTinhTaiKhoan taiKhoan, HoSoTaiKhoan hoSo)
    {
        DataRow dong = DongDau(TruyVan("sp_TaiKhoan_CapNhat", Id(taiKhoan), PhienBan(taiKhoan),
            Ten(hoSo), Email(hoSo.Email), DienThoai(hoSo.DienThoai)));
        return dong != null && (int)dong["SoDong"] == 1;
    }

    public bool DoiMatKhau(DanhTinhTaiKhoan taiKhoan, string matKhauBam)
    {
        DataRow dong = DongDau(TruyVan("sp_TaiKhoan_DoiMatKhau", Id(taiKhoan), PhienBan(taiKhoan), MatKhauBam(matKhauBam)));
        return dong != null && (int)dong["SoDong"] == 1;
    }

    private static DataRow DongDau(DataSet ketQua)
    {
        return ketQua.Tables.Count > 0 && ketQua.Tables[0].Rows.Count > 0 ? ketQua.Tables[0].Rows[0] : null;
    }

    private static SqlParameter Id(DanhTinhTaiKhoan taiKhoan)
    {
        return new SqlParameter("@Id", SqlDbType.Int) { Value = taiKhoan.Id };
    }

    private static SqlParameter PhienBan(DanhTinhTaiKhoan taiKhoan)
    {
        return new SqlParameter("@PhienBan", SqlDbType.Int) { Value = taiKhoan.PhienBan };
    }

    private static SqlParameter Ten(HoSoTaiKhoan hoSo)
    {
        return new SqlParameter("@HoTen", SqlDbType.NVarChar, 100) { Value = hoSo.HoTen };
    }

    private static SqlParameter Email(string email)
    {
        return new SqlParameter("@Email", SqlDbType.NVarChar, 254) { Value = (object)email ?? DBNull.Value };
    }

    private static SqlParameter DienThoai(string dienThoai)
    {
        return new SqlParameter("@DienThoai", SqlDbType.VarChar, 10) { Value = (object)dienThoai ?? DBNull.Value };
    }

    private static SqlParameter MatKhauBam(string bam)
    {
        return new SqlParameter("@MatKhauBam", SqlDbType.VarChar, 100) { Value = bam };
    }
}
