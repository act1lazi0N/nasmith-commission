using System;
using System.Data;
using System.Globalization;

public partial class TrangDonCuaToi : TrangCatalog
{
    private const int KichThuoc = 10;

    protected void Page_Load(object sender, EventArgs e)
    {
        DocDuLieu(() =>
        {
            int trang;
            if (!int.TryParse(Request.QueryString["trang"], NumberStyles.None, CultureInfo.InvariantCulture, out trang) || trang < 1)
                trang = 1;

            int taiKhoanId = XacThucTaiKhoan.HienTai(Context).Id;
            DataSet ketQua = new DAO_DON_COMMISSION().DanhSachCuaToi(taiKhoanId, trang, KichThuoc);
            int tong = (int)ketQua.Tables[1].Rows[0]["TongSoDon"];
            int soTrang = Math.Max(1, (tong + KichThuoc - 1) / KichThuoc);
            if (trang > soTrang)
            {
                ChuyenTrang(DiaChiTrang(soTrang));
                return;
            }

            pnl_trong.Visible = tong == 0;
            rpt_don.DataSource = ketQua.Tables[0];
            rpt_don.DataBind();
            pnl_phan_trang.Visible = soTrang > 1;
            lit_trang.Text = trang + " / " + soTrang;
            lnk_truoc.Visible = trang > 1;
            lnk_truoc.HRef = DiaChiTrang(trang - 1);
            lnk_sau.Visible = trang < soTrang;
            lnk_sau.HRef = DiaChiTrang(trang + 1);
        });
    }

    private static string DiaChiTrang(int trang)
    {
        return "~/DonCuaToi.aspx?trang=" + trang.ToString(CultureInfo.InvariantCulture);
    }
}
