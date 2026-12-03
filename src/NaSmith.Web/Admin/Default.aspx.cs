using System;
using System.Data;

public partial class QuanTriTongQuan : TrangQuanTriCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        lnk_them_goi.Visible = LaAdmin;
        DocQuanTri(lit_loi, () =>
        {
            DataSet duLieu = Dao.TongQuan();
            DataRow thongKe = duLieu.Tables[0].Rows[0];
            lit_goi.Text = So(thongKe["SoGoiDangNhan"]);
            lit_slot.Text = So(thongKe["SlotCon"]);
            lit_cho.Text = So(thongKe["DonChoXacNhan"]);
            lit_ve.Text = So(thongKe["DonDangVe"]);
            gv_don.DataSource = duLieu.Tables[1];
            gv_don.DataBind();
            ph_tong_quan.Visible = true;
        });
    }
}
