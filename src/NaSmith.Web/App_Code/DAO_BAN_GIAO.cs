using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_BAN_GIAO : DAO_CoSo
{
    public void PhanHoi(int taiKhoanId, string ma, int phienBan, bool duyet, string ghiChu)
    {
        TruyVan("sp_Don_PhanHoiPhacThao", So("@TaiKhoanId", taiKhoanId), MaDon(ma),
            So("@PhienBan", phienBan), Bit("@Duyet", duyet), Chuoi("@GhiChu", 500, ghiChu));
    }

    public DataSet DanhSach(int taiKhoanId, string ma, bool quanTri)
    {
        return TruyVan("sp_BanGiao_DanhSach", So("@TaiKhoanId", taiKhoanId), MaDon(ma), Bit("@QuanTri", quanTri));
    }

    public DataTable LayTep(int taiKhoanId, int id)
    {
        return TruyVan("sp_BanGiao_LayTep", So("@TaiKhoanId", taiKhoanId), So("@Id", id)).Tables[0];
    }

    public void Them(int nguoi, string ma, Guid tep, string tenGoc, string loai, int kichThuoc)
    {
        TruyVan("sp_QT_BanGiao_Ghi", So("@NguoiThucHienId", nguoi), MaDon(ma),
            new SqlParameter("@TenTep", SqlDbType.UniqueIdentifier) { Value = tep },
            Chuoi("@TenGoc", 140, tenGoc), Chuoi("@Loai", 10, loai, SqlDbType.VarChar), So("@KichThuoc", kichThuoc));
    }

    public DataRow Go(int nguoi, string ma, int id)
    {
        return TruyVan("sp_QT_BanGiao_Ghi", So("@NguoiThucHienId", nguoi), MaDon(ma), So("@Id", id))
            .Tables[0].Rows[0];
    }

    private static SqlParameter MaDon(string ma) { return Chuoi("@Ma", 8, ma, SqlDbType.VarChar); }
    private static SqlParameter So(string ten, int so) { return new SqlParameter(ten, SqlDbType.Int) { Value = so }; }
    private static SqlParameter Bit(string ten, bool giaTri) { return new SqlParameter(ten, SqlDbType.Bit) { Value = giaTri }; }
    private static SqlParameter Chuoi(string ten, int co, string giaTri, SqlDbType kieu = SqlDbType.NVarChar)
    {
        return new SqlParameter(ten, kieu, co) { Value = (object)giaTri ?? DBNull.Value };
    }
}
