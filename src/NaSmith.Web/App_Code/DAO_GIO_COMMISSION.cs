using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

public class DAO_GIO_COMMISSION : DAO_CoSo
{
    public Dictionary<int, GoiTrongGio> GiaHienHanh(IEnumerable<int> goiIds)
    {
        var ids = new DataTable();
        ids.Columns.Add("Id", typeof(int));
        foreach (int id in goiIds.Distinct())
            ids.Rows.Add(id);

        DataSet duLieu = TruyVan("sp_GioCommission_GiaHienHanh",
            new SqlParameter("@GoiIds", SqlDbType.Structured) { TypeName = "dbo.DanhSachId", Value = ids });
        var goi = new Dictionary<int, GoiTrongGio>();
        foreach (DataRow hang in duLieu.Tables[0].Rows)
        {
            goi.Add((int)hang["Id"], new GoiTrongGio
            {
                Ten = (string)hang["Ten"],
                TenDanhMuc = (string)hang["TenDanhMuc"],
                Gia = (decimal)hang["Gia"],
                SlotCon = (int)hang["SlotCon"],
                Anh = HienThiGoi.Anh(hang["TenTep"]),
                MoTaAnh = hang["MoTaAnh"] as string
            });
        }

        foreach (DataRow hang in duLieu.Tables[1].Rows)
        {
            goi[(int)hang["GoiId"]].TuyChon.Add(new TuyChonTrongGio
            {
                Id = (int)hang["Id"],
                Ten = (string)hang["Ten"],
                GiaThem = (decimal)hang["GiaThem"],
                SoLuongToiDa = (int)hang["SoLuongToiDa"]
            });
        }
        return goi;
    }
}

public class GoiTrongGio
{
    public GoiTrongGio()
    {
        TuyChon = new List<TuyChonTrongGio>();
    }

    public string Ten { get; set; }
    public string TenDanhMuc { get; set; }
    public decimal Gia { get; set; }
    public int SlotCon { get; set; }
    public string Anh { get; set; }
    public string MoTaAnh { get; set; }
    public List<TuyChonTrongGio> TuyChon { get; private set; }
}

public class TuyChonTrongGio
{
    public int Id { get; set; }
    public string Ten { get; set; }
    public decimal GiaThem { get; set; }
    public int SoLuongToiDa { get; set; }
}
