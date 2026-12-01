using System;
using System.Data;
using System.Data.SqlClient;

public class DAO_GOI_COMMISSION : DAO_CoSo
{
    public DataTable DanhMuc()
    {
        return TruyVan("sp_DanhMuc_DanhSachCongKhai").Tables[0];
    }

    public DataSet DanhSach(BoLocGoi loc)
    {
        return TruyVan("sp_GoiCommission_DanhSachCongKhai",
            new SqlParameter("@TuKhoa", SqlDbType.NVarChar, 100) { Value = loc.TuKhoa },
            new SqlParameter("@DanhMucId", SqlDbType.Int) { Value = (object)loc.DanhMucId ?? DBNull.Value },
            ThamSoGia("@GiaTu", loc.GiaTu),
            ThamSoGia("@GiaDen", loc.GiaDen),
            new SqlParameter("@SapXep", SqlDbType.VarChar, 12) { Value = loc.SapXep },
            new SqlParameter("@Trang", SqlDbType.Int) { Value = loc.Trang });
    }

    public DataSet ChiTiet(int id)
    {
        return TruyVan("sp_GoiCommission_ChiTietCongKhai", new SqlParameter("@Id", SqlDbType.Int) { Value = id });
    }

    public DataSet TrangChu()
    {
        return TruyVan("sp_Catalog_TrangChu");
    }

    private static SqlParameter ThamSoGia(string ten, decimal? gia)
    {
        return new SqlParameter(ten, SqlDbType.Decimal)
        {
            Precision = 18, Scale = 0, Value = (object)gia ?? DBNull.Value
        };
    }
}
