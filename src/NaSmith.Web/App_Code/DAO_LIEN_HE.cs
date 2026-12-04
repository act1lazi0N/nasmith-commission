using System;
using System.Data;
using System.Data.SqlClient;

public sealed class DAO_LIEN_HE : DAO_CoSo
{
    public void Gui(Guid ma, string ten, string email, string tieuDe, string noiDung)
    {
        TruyVan("sp_LienHe_Gui", new SqlParameter("@MaGui", SqlDbType.UniqueIdentifier) { Value = ma },
            Chuoi("@HoTen", 100, ten), Chuoi("@Email", 254, email), Chuoi("@TieuDe", 120, tieuDe), Chuoi("@NoiDung", 2000, noiDung));
    }

    public DataSet Lay(int admin, int? id, bool chuaDoc, int trang)
    {
        return TruyVan("sp_QT_LienHe_Lay", So("@AdminId", admin), So("@Id", id),
            new SqlParameter("@ChuaDoc", SqlDbType.Bit) { Value = chuaDoc }, So("@Trang", trang));
    }

    public void DaDoc(int admin, int id)
    {
        TruyVan("sp_QT_LienHe_DaDoc", So("@AdminId", admin), So("@Id", id));
    }

    private static SqlParameter So(string ten, int? so)
    {
        return new SqlParameter(ten, SqlDbType.Int) { Value = (object)so ?? DBNull.Value };
    }

    private static SqlParameter Chuoi(string ten, int co, string giaTri)
    {
        return new SqlParameter(ten, SqlDbType.NVarChar, co) { Value = giaTri };
    }
}
