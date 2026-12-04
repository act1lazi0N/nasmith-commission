using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_DANH_GIA : DAO_CoSo
{
    public DataTable CongKhai(int? goiId, int soLuong)
    {
        return TruyVan("sp_DanhGia_CongKhai", So("@GoiId", goiId), So("@SoLuong", soLuong)).Tables[0];
    }

    public DataSet CuaToi(int taiKhoanId, string ma)
    {
        return TruyVan("sp_DanhGia_CuaToi", So("@TaiKhoanId", taiKhoanId),
            Chuoi("@Ma", 8, ma, SqlDbType.VarChar));
    }

    public void KhachTao(int taiKhoanId, string ma, int goiId, string ten, byte sao, string noiDung)
    {
        TruyVan("sp_DanhGia_KhachTao", So("@TaiKhoanId", taiKhoanId),
            Chuoi("@Ma", 8, ma, SqlDbType.VarChar), So("@GoiId", goiId),
            Chuoi("@TenHienThi", 80, ten), SoSao(sao), Chuoi("@NoiDung", 1000, noiDung));
    }

    public DataSet DanhSach(int nguoiThucHienId, string tim, string trangThai, int trang)
    {
        return TruyVan("sp_QT_DanhGia_DanhSach", So("@NguoiThucHienId", nguoiThucHienId),
            Chuoi("@Tim", 120, tim), Chuoi("@TrangThai", 10, trangThai, SqlDbType.VarChar), So("@Trang", trang));
    }

    public DataTable Lay(int nguoiThucHienId, int? id)
    {
        return TruyVan("sp_QT_DanhGia_Lay", So("@NguoiThucHienId", nguoiThucHienId), So("@Id", id)).Tables[0];
    }

    public void QuanTriLuu(int nguoiThucHienId, int? id, int? phienBan, int? goiId, string ten, byte sao, string noiDung)
    {
        TruyVan("sp_QT_DanhGia_Ghi", So("@NguoiThucHienId", nguoiThucHienId),
            Chuoi("@ThaoTac", 5, "luu", SqlDbType.VarChar), So("@Id", id), So("@PhienBan", phienBan),
            So("@GoiId", goiId), Chuoi("@TenHienThi", 80, ten), SoSao(sao), Chuoi("@NoiDung", 1000, noiDung));
    }

    public void QuanTriXuLy(int nguoiThucHienId, int id, int phienBan, string thaoTac)
    {
        TruyVan("sp_QT_DanhGia_Ghi", So("@NguoiThucHienId", nguoiThucHienId),
            Chuoi("@ThaoTac", 5, thaoTac, SqlDbType.VarChar), So("@Id", id), So("@PhienBan", phienBan));
    }

    private static SqlParameter So(string ten, int? giaTri)
    {
        return new SqlParameter(ten, SqlDbType.Int) { Value = (object)giaTri ?? DBNull.Value };
    }

    private static SqlParameter SoSao(byte so)
    {
        return new SqlParameter("@SoSao", SqlDbType.TinyInt) { Value = so };
    }

    private static SqlParameter Chuoi(string ten, int doDai, string giaTri, SqlDbType kieu = SqlDbType.NVarChar)
    {
        return new SqlParameter(ten, kieu, doDai) { Value = (object)giaTri ?? DBNull.Value };
    }
}
