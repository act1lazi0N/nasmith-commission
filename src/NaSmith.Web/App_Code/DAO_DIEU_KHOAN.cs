using System;
using System.Data;
using System.Data.SqlClient;

public class DAO_DIEU_KHOAN : DAO_CoSo
{
    public DataSet Lay(int? id = null)
    {
        return TruyVan("sp_DieuKhoan_Lay", new SqlParameter("@Id", SqlDbType.Int) { Value = (object)id ?? DBNull.Value });
    }
}
