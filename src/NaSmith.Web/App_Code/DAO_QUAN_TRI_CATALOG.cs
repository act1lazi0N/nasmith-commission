using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_QUAN_TRI_CATALOG : DAO_CoSo
{
    private readonly int nguoiThucHien;

    public DAO_QUAN_TRI_CATALOG(int nguoiThucHien)
    {
        this.nguoiThucHien = nguoiThucHien;
    }

    public DataSet TongQuan()
    {
        return Goi("sp_QT_TongQuan");
    }

    public DataTable DanhMuc(string tuKhoa = "", bool? hoatDong = null)
    {
        return Goi("sp_QT_DanhMuc_DanhSach", Chu("@TuKhoa", 100, tuKhoa),
            ThamSo("@HoatDong", SqlDbType.Bit, hoatDong)).Tables[0];
    }

    public DataRow LayDanhMuc(int id)
    {
        DataTable bang = Goi("sp_QT_DanhMuc_Lay", So("@Id", id)).Tables[0];
        return bang.Rows.Count == 0 ? null : bang.Rows[0];
    }

    public void LuuDanhMuc(int? id, int? phienBan, string ma, string ten, string moTa, int thuTu, bool hoatDong)
    {
        Goi("sp_QT_DanhMuc_Luu", So("@Id", id), So("@PhienBan", phienBan), Ma(40, ma),
            Chu("@Ten", 100, ten), Chu("@MoTa", 300, moTa), So("@ThuTu", thuTu),
            ThamSo("@HoatDong", SqlDbType.Bit, hoatDong));
    }

    public int XoaDanhMuc(int id, int phienBan)
    {
        DataRow ketQua = Goi("sp_QT_DanhMuc_Xoa", So("@Id", id), So("@PhienBan", phienBan)).Tables[0].Rows[0];
        return (int)ketQua["SoGoi"];
    }

    public DataSet DanhSachGoi(string tuKhoa, int? danhMuc, string trangThai, string sapXep, int trang)
    {
        return Goi("sp_QT_Goi_DanhSach", Chu("@TuKhoa", 120, tuKhoa), So("@DanhMucId", danhMuc),
            ThamSo("@TrangThai", SqlDbType.VarChar, trangThai, 12),
            ThamSo("@SapXep", SqlDbType.VarChar, sapXep, 12), So("@Trang", trang));
    }

    public DataSet LayGoi(int id)
    {
        return Goi("sp_QT_Goi_Lay", So("@Id", id));
    }

    public DataTable LuuGoi(int? id, int? phienBan, GoiQuanTri goi, DataTable tuyChon, DataTable anh)
    {
        return Goi("sp_QT_Goi_Luu", So("@Id", id), So("@PhienBan", phienBan), So("@DanhMucId", goi.DanhMucId),
            Ma(60, goi.Ma), Chu("@Ten", 120, goi.Ten), Chu("@TomTat", 240, goi.TomTat), Chu("@MoTa", 4000, goi.MoTa),
            new SqlParameter("@Gia", SqlDbType.Decimal) { Precision = 18, Scale = 0, Value = goi.Gia },
            So("@SoSlot", goi.SoSlot), ThamSo("@NoiBat", SqlDbType.Bit, goi.NoiBat),
            ThamSo("@HoatDong", SqlDbType.Bit, goi.HoatDong),
            new SqlParameter("@TuyChon", SqlDbType.Structured) { TypeName = "dbo.TuyChonQuanTri", Value = tuyChon },
            new SqlParameter("@Anh", SqlDbType.Structured) { TypeName = "dbo.AnhQuanTri", Value = anh }).Tables[1];
    }

    public void XoaGoi(int id, int phienBan)
    {
        Goi("sp_QT_Goi_Xoa", So("@Id", id), So("@PhienBan", phienBan));
    }

    private DataSet Goi(string thuTuc, params SqlParameter[] thamSo)
    {
        var tatCa = new SqlParameter[thamSo.Length + 1];
        tatCa[0] = So("@NguoiThucHienId", nguoiThucHien);
        Array.Copy(thamSo, 0, tatCa, 1, thamSo.Length);
        return TruyVan(thuTuc, tatCa);
    }

    private static SqlParameter ThamSo(string ten, SqlDbType kieu, object giaTri, int size = 0)
    {
        return new SqlParameter(ten, kieu, size) { Value = giaTri ?? DBNull.Value };
    }

    private static SqlParameter So(string ten, int? giaTri)
    {
        return ThamSo(ten, SqlDbType.Int, giaTri);
    }

    private static SqlParameter Chu(string ten, int dai, string giaTri)
    {
        return ThamSo(ten, SqlDbType.NVarChar, giaTri, dai);
    }

    private static SqlParameter Ma(int dai, string giaTri)
    {
        return ThamSo("@Ma", SqlDbType.VarChar, giaTri, dai);
    }
}

public sealed class GoiQuanTri
{
    public int DanhMucId;
    public string Ma, Ten, TomTat, MoTa;
    public decimal Gia;
    public int SoSlot;
    public bool NoiBat, HoatDong;
}
