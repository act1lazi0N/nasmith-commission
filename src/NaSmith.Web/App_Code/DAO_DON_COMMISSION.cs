using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

public class DAO_DON_COMMISSION : DAO_CoSo
{
    public string Tao(int taiKhoanId, BanDatDon ban, string tieuDe, string brief, string lienHe,
        DateTime? han, bool dongY, IList<AnhThamChieu> anh, out bool daTao, int? nguoiTaoHoId = null)
    {
        var dong = new DataTable();
        dong.Columns.Add("STT", typeof(int));
        dong.Columns.Add("GoiId", typeof(int));
        var luaChon = new DataTable();
        luaChon.Columns.Add("STT", typeof(int));
        luaChon.Columns.Add("TuyChonId", typeof(int));
        luaChon.Columns.Add("SoLuong", typeof(int));
        for (int i = 0; i < ban.Dong.Count; i++)
        {
            dong.Rows.Add(i + 1, ban.Dong[i].GoiId);
            foreach (var tc in ban.Dong[i].TuyChon)
                luaChon.Rows.Add(i + 1, tc.Key, tc.Value);
        }

        var cacAnh = new DataTable();
        cacAnh.Columns.Add("ThuTu", typeof(int));
        cacAnh.Columns.Add("TenTep", typeof(Guid));
        cacAnh.Columns.Add("TenGoc", typeof(string));
        cacAnh.Columns.Add("LoaiNoiDung", typeof(string));
        cacAnh.Columns.Add("KichThuoc", typeof(int));
        for (int i = 0; i < anh.Count; i++)
            cacAnh.Rows.Add(i + 1, anh[i].TenTep, anh[i].TenGoc, anh[i].LoaiNoiDung, anh[i].KichThuoc);

        var ketQuaTao = new SqlParameter("@DaTao", SqlDbType.Bit) { Direction = ParameterDirection.Output };
        DataSet ketQua = TruyVan("sp_DonCommission_Tao", So("@TaiKhoanId", taiKhoanId),
            MaYeuCau(ban.MaYeuCau), Chuoi("@TieuDe", 120, tieuDe), Chuoi("@Brief", 4000, brief),
            Chuoi("@LienHeThem", 200, lienHe),
            new SqlParameter("@HanMongMuon", SqlDbType.Date) { Value = (object)han ?? DBNull.Value },
            So("@DieuKhoanId", ban.DieuKhoanId),
            new SqlParameter("@DongY", SqlDbType.Bit) { Value = dongY },
            new SqlParameter("@TongDaXem", SqlDbType.Decimal) { Precision = 18, Scale = 0, Value = ban.Tong },
            Bang("@Dong", "DongDatDon", dong), Bang("@TuyChon", "TuyChonDatDon", luaChon),
            Bang("@Anh", "AnhDatDon", cacAnh), ketQuaTao,
            new SqlParameter("@NguoiTaoHoId", SqlDbType.Int) { Value = (object)nguoiTaoHoId ?? DBNull.Value });
        daTao = (bool)ketQuaTao.Value;
        return (string)ketQua.Tables[0].Rows[0]["Ma"];
    }

    public DataSet TimYeuCau(int taiKhoanId, Guid ma)
    {
        return TruyVan("sp_DonCommission_TimYeuCau", So("@TaiKhoanId", taiKhoanId), MaYeuCau(ma));
    }

    public DataSet DanhSachCuaToi(int taiKhoanId, int trang, int kichThuoc)
    {
        return TruyVan("sp_DonCommission_DanhSachCuaToi", So("@TaiKhoanId", taiKhoanId),
            So("@Trang", trang), So("@KichThuoc", kichThuoc));
    }

    public DataSet ChiTietCuaToi(int taiKhoanId, string ma)
    {
        return TruyVan("sp_DonCommission_ChiTietCuaToi", So("@TaiKhoanId", taiKhoanId), MaDon(ma));
    }

    public void KhachHuy(int taiKhoanId, string ma, int phienBan)
    {
        TruyVan("sp_DonCommission_KhachHuy", So("@TaiKhoanId", taiKhoanId), MaDon(ma), So("@PhienBan", phienBan));
    }

    public DataTable LayAnh(int id, int taiKhoanId, bool quanTri, bool tienDo)
    {
        return TruyVan("sp_AnhThamChieu_Lay", So("@Id", id), So("@TaiKhoanId", taiKhoanId),
            new SqlParameter("@LaQuanTri", SqlDbType.Bit) { Value = quanTri },
            new SqlParameter("@LaTienDo", SqlDbType.Bit) { Value = tienDo }).Tables[0];
    }

    private static SqlParameter So(string ten, int giaTri)
    {
        return new SqlParameter(ten, SqlDbType.Int) { Value = giaTri };
    }

    private static SqlParameter Chuoi(string ten, int doDai, string giaTri)
    {
        return new SqlParameter(ten, SqlDbType.NVarChar, doDai) { Value = (object)giaTri ?? DBNull.Value };
    }

    private static SqlParameter MaDon(string ma)
    {
        return new SqlParameter("@Ma", SqlDbType.VarChar, 8) { Value = ma };
    }

    private static SqlParameter MaYeuCau(Guid ma)
    {
        return new SqlParameter("@MaYeuCau", SqlDbType.UniqueIdentifier) { Value = ma };
    }

    private static SqlParameter Bang(string ten, string kieu, DataTable giaTri)
    {
        return new SqlParameter(ten, SqlDbType.Structured) { TypeName = "dbo." + kieu, Value = giaTri };
    }
}
