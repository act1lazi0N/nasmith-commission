using System;
using System.Data;
using System.Globalization;

public partial class TrangDieuKhoan : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string thamSo = Request.QueryString["id"];
        int id = 0;
        if (thamSo != null && (!int.TryParse(thamSo, NumberStyles.None, CultureInfo.InvariantCulture, out id) || id < 1))
        {
            BaoLoi(404, "Không tìm thấy phiên bản điều khoản.");
            return;
        }

        DocDuLieu(() =>
        {
            DataSet ketQua = new DAO_DIEU_KHOAN().Lay(thamSo == null ? (int?)null : id);
            if (ketQua.Tables[0].Rows.Count == 0)
            {
                BaoLoi(404, "Không tìm thấy phiên bản điều khoản.");
                return;
            }

            DataRow ban = ketQua.Tables[0].Rows[0];
            lit_tieu_de.Text = (string)ban["TieuDe"];
            lit_phien_ban.Text = (string)ban["PhienBan"];
            lit_ngay.Text = HienThiDon.Ngay(ban["NgayHieuLuc"]);
            rpt_muc_luc.DataSource = ketQua.Tables[1];
            rpt_muc_luc.DataBind();
            rpt_muc.DataSource = ketQua.Tables[1];
            rpt_muc.DataBind();
            pnl_ban.Visible = true;
        });
    }

    protected static string[] CacDoan(object noiDung)
    {
        return Convert.ToString(noiDung).Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
    }
}
