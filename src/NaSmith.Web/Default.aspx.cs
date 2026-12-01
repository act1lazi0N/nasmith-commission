using System;
using System.Data;
using System.Linq;

public partial class TrangChu : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        DocDuLieu(() =>
        {
            DataSet duLieu = new DAO_GOI_COMMISSION().TrangChu();
            bool conSlot = Convert.ToBoolean(duLieu.Tables[0].Rows[0]["ConSlot"]);
            lbl_slot.Text = conSlot ? "Còn slot commission" : "Hết slot commission";
            lbl_slot.CssClass = conSlot ? "slot slot-open" : "slot";

            var anhMoi = duLieu.Tables[3].DefaultView.Cast<DataRowView>()
                .Where(anh => HienThiGoi.Anh(anh["TenTep"]).Length > 0).ToArray();
            rpt_banner.DataSource = anhMoi.Take(1);
            rpt_banner.DataBind();
            pnl_danh_muc.Visible = duLieu.Tables[1].Rows.Count > 0;
            rpt_danh_muc.DataSource = duLieu.Tables[1];
            rpt_danh_muc.DataBind();
            pnl_noi_bat.Visible = duLieu.Tables[2].Rows.Count > 0;
            rpt_noi_bat.DataSource = duLieu.Tables[2];
            rpt_noi_bat.DataBind();
            pnl_moi.Visible = anhMoi.Length > 0;
            rpt_moi.DataSource = anhMoi;
            rpt_moi.DataBind();
        });
    }
}
