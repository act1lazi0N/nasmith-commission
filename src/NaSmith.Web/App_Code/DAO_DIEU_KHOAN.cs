using System;
using System.Data;
using System.Data.SqlClient;

public class DAO_DIEU_KHOAN : DAO_CoSo
{
    public DataSet Lay(int? id = null)
    {
        return TruyVan("sp_DieuKhoan_Lay", new SqlParameter("@Id", SqlDbType.Int) { Value = (object)id ?? DBNull.Value });
    }

    public DataSet QuanTriLay(int admin, int? id)
    {
        return TruyVan("sp_QT_DieuKhoan_Lay", So("@AdminId", admin), So("@Id", id));
    }

    public void Ghi(int admin, string thaoTac, int? id, int? lanSua, string phienBan, string tieuDe, DataTable muc)
    {
        TruyVan("sp_QT_DieuKhoan_Ghi", So("@AdminId", admin), So("@Id", id), So("@LanSua", lanSua),
            new SqlParameter("@ThaoTac", SqlDbType.VarChar, 5) { Value = thaoTac },
            new SqlParameter("@PhienBan", SqlDbType.NVarChar, 20) { Value = (object)phienBan ?? DBNull.Value },
            new SqlParameter("@TieuDe", SqlDbType.NVarChar, 120) { Value = (object)tieuDe ?? DBNull.Value },
            new SqlParameter("@Muc", SqlDbType.Structured) { TypeName = "dbo.MucDieuKhoan", Value = muc });
    }

    private static SqlParameter So(string ten, int? so)
    {
        return new SqlParameter(ten, SqlDbType.Int) { Value = (object)so ?? DBNull.Value };
    }
}
