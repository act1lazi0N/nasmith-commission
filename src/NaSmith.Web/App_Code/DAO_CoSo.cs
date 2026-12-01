using System.Configuration;
using System.Data;
using System.Data.SqlClient;

public abstract class DAO_CoSo
{
    protected SqlConnection TaoKetNoi()
    {
        ConnectionStringSettings cauHinh = ConfigurationManager.ConnectionStrings["NaSmith"];
        if (cauHinh == null || string.IsNullOrWhiteSpace(cauHinh.ConnectionString))
            throw new ConfigurationErrorsException("Chưa cấu hình kết nối NaSmith.");

        return new SqlConnection(cauHinh.ConnectionString);
    }

    protected DataSet TruyVan(string thuTuc, params SqlParameter[] thamSo)
    {
        using (SqlConnection ketNoi = TaoKetNoi())
        using (SqlCommand lenh = new SqlCommand(thuTuc, ketNoi))
        using (SqlDataAdapter adapter = new SqlDataAdapter(lenh))
        {
            lenh.CommandType = CommandType.StoredProcedure;
            lenh.CommandTimeout = 15;
            lenh.Parameters.AddRange(thamSo);
            var duLieu = new DataSet();
            ketNoi.Open();
            adapter.Fill(duLieu);
            return duLieu;
        }
    }
}
