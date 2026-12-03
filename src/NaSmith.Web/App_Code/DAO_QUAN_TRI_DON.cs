using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_QUAN_TRI_DON : DAO_CoSo
{
    private readonly int nguoiThucHienId;

    public DAO_QUAN_TRI_DON(int nguoiThucHienId)
    {
        this.nguoiThucHienId = nguoiThucHienId;
    }

    public DataSet DanhSach(string tim, string trangThai, bool luuTru, int trang)
    {
        return TruyVan("sp_QT_Don_DanhSach", NguoiThucHien(), Chuoi("@Tim", 120, tim),
            Chuoi("@TrangThai", 24, trangThai, SqlDbType.VarChar), Bit("@LuuTru", luuTru), So("@Trang", trang));
    }

    public DataTable DuLieuTao()
    {
        return TruyVan("sp_QT_Don_DuLieuTao", NguoiThucHien()).Tables[0];
    }

    public DataTable TimKhach(string dinhDanh)
    {
        return TruyVan("sp_QT_Don_TimKhach", NguoiThucHien(), Chuoi("@DinhDanh", 256, dinhDanh)).Tables[0];
    }

    public DataSet ChiTiet(string ma)
    {
        return TruyVan("sp_QT_Don_ChiTiet", NguoiThucHien(), MaDon(ma));
    }

    public void ChuyenTrangThai(string ma, int phienBan, string trangThai, string ghiChu)
    {
        TruyVan("sp_QT_Don_CapNhat", NguoiThucHien(), MaDon(ma), So("@PhienBan", phienBan),
            Chuoi("@TrangThaiMoi", 24, trangThai, SqlDbType.VarChar), Chuoi("@GhiChu", 500, ghiChu));
    }

    public void XacNhanThanhToan(string ma, int phienBan, string loai, decimal soTien, string maChuyenKhoan)
    {
        TruyVan("sp_QT_Don_CapNhat", NguoiThucHien(), MaDon(ma), So("@PhienBan", phienBan),
            Chuoi("@LoaiThanhToan", 10, loai, SqlDbType.VarChar),
            new SqlParameter("@SoTien", SqlDbType.Decimal) { Precision = 18, Scale = 0, Value = soTien },
            Chuoi("@MaChuyenKhoan", 100, maChuyenKhoan));
    }

    public void LuuTru(string ma, int phienBan)
    {
        TruyVan("sp_QT_Don_CapNhat", NguoiThucHien(), MaDon(ma), So("@PhienBan", phienBan), Bit("@LuuTru", true));
    }

    public string LuuTienDo(string ma, int phienBan, int? id, string tieuDe, string ghiChu, bool hienThi,
        string tenTep, bool goAnh)
    {
        DataSet duLieu = TruyVan("sp_QT_Don_TienDo", NguoiThucHien(), MaDon(ma), So("@PhienBan", phienBan),
            So("@Id", id), Chuoi("@TieuDe", 120, tieuDe), Chuoi("@GhiChu", 2000, ghiChu),
            Bit("@HienThi", hienThi), Chuoi("@TenTepAnh", 40, tenTep, SqlDbType.VarChar), Bit("@GoAnh", goAnh));
        return duLieu.Tables[0].Rows[0]["TenTepCu"] as string;
    }

    private SqlParameter NguoiThucHien()
    {
        return So("@NguoiThucHienId", nguoiThucHienId);
    }

    private static SqlParameter MaDon(string ma)
    {
        return Chuoi("@Ma", 8, ma, SqlDbType.VarChar);
    }

    private static SqlParameter So(string ten, int? giaTri)
    {
        return new SqlParameter(ten, SqlDbType.Int) { Value = (object)giaTri ?? DBNull.Value };
    }

    private static SqlParameter Bit(string ten, bool giaTri)
    {
        return new SqlParameter(ten, SqlDbType.Bit) { Value = giaTri };
    }

    private static SqlParameter Chuoi(string ten, int doDai, string giaTri, SqlDbType kieu = SqlDbType.NVarChar)
    {
        return new SqlParameter(ten, kieu, doDai) { Value = (object)giaTri ?? DBNull.Value };
    }
}
