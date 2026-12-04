using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using DataAccess;

public abstract class DAO_CoSo
{
    protected DataSet TruyVan(string thuTuc, params SqlParameter[] thamSo)
    {
        ConnectionStringSettings cauHinh = ConfigurationManager.ConnectionStrings["NaSmith"];
        if (cauHinh == null || string.IsNullOrWhiteSpace(cauHinh.ConnectionString))
            throw new ConfigurationErrorsException("Chưa cấu hình kết nối NaSmith.");

        return SqlDataAccess.ExecuteDataset(cauHinh.ConnectionString, CommandType.StoredProcedure, thuTuc, thamSo);
    }
}
