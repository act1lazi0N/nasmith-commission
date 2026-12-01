using System;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web;

public partial class ChiTietGoi : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        int id;
        if (!int.TryParse(Request.QueryString["id"], NumberStyles.None, CultureInfo.InvariantCulture, out id) || id < 1)
        {
            BaoLoi(400, "Mã gói commission không hợp lệ.");
            return;
        }

        DocDuLieu(() =>
        {
            DataSet duLieu = new DAO_GOI_COMMISSION().ChiTiet(id);
            if (duLieu.Tables[0].Rows.Count == 0)
            {
                BaoLoi(404, "Gói commission này hiện không còn trong bảng giá.");
                return;
            }

            DataRow goi = duLieu.Tables[0].Rows[0];
            lnk_danh_muc.NavigateUrl = HienThiGoi.DanhMuc(goi["DanhMucId"]);
            lnk_danh_muc.Text = HttpUtility.HtmlEncode(Convert.ToString(goi["TenDanhMuc"]));
            lit_ten.Text = Convert.ToString(goi["Ten"]);
            lit_gia.Text = HienThiGoi.Gia(goi["Gia"]);
            lit_mo_ta.Text = Convert.ToString(goi["MoTa"]);
            lbl_slot.Text = HienThiGoi.Slot(goi["SlotCon"]);
            if (Convert.ToInt32(goi["SlotCon"]) > 0) lbl_slot.CssClass += " slot-open";

            var anh = duLieu.Tables[1].DefaultView.Cast<DataRowView>()
                .Where(hang => HienThiGoi.Anh(hang["TenTep"]).Length > 0).ToArray();
            pnl_thieu_anh.Visible = anh.Length == 0;
            rpt_anh.DataSource = anh;
            rpt_anh.DataBind();
            pnl_tuy_chon.Visible = duLieu.Tables[2].Rows.Count > 0;
            rpt_tuy_chon.DataSource = duLieu.Tables[2];
            rpt_tuy_chon.DataBind();
        });
    }
}
