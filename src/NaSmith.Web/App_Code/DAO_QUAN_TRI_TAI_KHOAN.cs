using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_QUAN_TRI_TAI_KHOAN : DAO_CoSo
{
    private readonly int nguoiThucHien;

    public DAO_QUAN_TRI_TAI_KHOAN(int nguoiThucHien)
    {
        this.nguoiThucHien = nguoiThucHien;
    }

    public DataSet DanhSach(string tuKhoa, string vaiTro, string trangThai, string sapXep, int trang)
    {
        return Goi("sp_QT_TaiKhoan_DanhSach", ThamSo("@TuKhoa", SqlDbType.NVarChar, tuKhoa, 254),
            ThamSo("@VaiTro", SqlDbType.VarChar, vaiTro, 10), ThamSo("@TrangThai", SqlDbType.VarChar, trangThai, 12),
            ThamSo("@SapXep", SqlDbType.VarChar, sapXep, 12), ThamSo("@Trang", SqlDbType.Int, trang));
    }

    public DataRow Lay(int id)
    {
        return Goi("sp_QT_TaiKhoan_Lay", ThamSo("@Id", SqlDbType.Int, id)).Tables[0].Rows[0];
    }

    public void Them(HoSoTaiKhoan hoSo, string vaiTro, string bam)
    {
        Goi("sp_QT_TaiKhoan_Them", ThamSo("@HoTen", SqlDbType.NVarChar, hoSo.HoTen, 100),
            ThamSo("@Email", SqlDbType.NVarChar, hoSo.Email, 254), ThamSo("@DienThoai", SqlDbType.VarChar, hoSo.DienThoai, 10),
            ThamSo("@VaiTro", SqlDbType.VarChar, vaiTro, 10), ThamSo("@MatKhauBam", SqlDbType.VarChar, bam, 100));
    }

    public void Sua(int id, byte[] phienBan, HoSoTaiKhoan hoSo, string vaiTro, bool hoatDong)
    {
        Goi("sp_QT_TaiKhoan_Sua", ThamSo("@Id", SqlDbType.Int, id), ThamSo("@PhienBanHoSo", SqlDbType.Binary, phienBan, 8),
            ThamSo("@HoTen", SqlDbType.NVarChar, hoSo.HoTen, 100), ThamSo("@Email", SqlDbType.NVarChar, hoSo.Email, 254),
            ThamSo("@DienThoai", SqlDbType.VarChar, hoSo.DienThoai, 10), ThamSo("@VaiTro", SqlDbType.VarChar, vaiTro, 10),
            ThamSo("@HoatDong", SqlDbType.Bit, hoatDong));
    }

    public void DatMatKhau(int id, byte[] phienBan, string bam)
    {
        Goi("sp_QT_TaiKhoan_DatMatKhau", ThamSo("@Id", SqlDbType.Int, id),
            ThamSo("@PhienBanHoSo", SqlDbType.Binary, phienBan, 8), ThamSo("@MatKhauBam", SqlDbType.VarChar, bam, 100));
    }

    public void KhoaMo(int id, byte[] phienBan, bool hoatDong)
    {
        Goi("sp_QT_TaiKhoan_KhoaMo", ThamSo("@Id", SqlDbType.Int, id),
            ThamSo("@PhienBanHoSo", SqlDbType.Binary, phienBan, 8), ThamSo("@HoatDong", SqlDbType.Bit, hoatDong));
    }

    public void Xoa(int id, byte[] phienBan)
    {
        Goi("sp_QT_TaiKhoan_Xoa", ThamSo("@Id", SqlDbType.Int, id), ThamSo("@PhienBanHoSo", SqlDbType.Binary, phienBan, 8));
    }

    private DataSet Goi(string thuTuc, params SqlParameter[] thamSo)
    {
        var tatCa = new SqlParameter[thamSo.Length + 1];
        tatCa[0] = ThamSo("@NguoiThucHienId", SqlDbType.Int, nguoiThucHien);
        Array.Copy(thamSo, 0, tatCa, 1, thamSo.Length);
        return TruyVan(thuTuc, tatCa);
    }

    private static SqlParameter ThamSo(string ten, SqlDbType kieu, object giaTri, int size = 0)
    {
        return new SqlParameter(ten, kieu, size) { Value = giaTri ?? DBNull.Value };
    }
}
