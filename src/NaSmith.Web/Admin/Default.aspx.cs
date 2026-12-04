using System;
using System.Data;

public partial class QuanTriTongQuan : TrangQuanTriCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        lnk_them_goi.Visible = LaAdmin;
        ph_khach.Visible = LaAdmin;
        DocQuanTri(lit_loi, () =>
        {
            DataSet duLieu = Dao.TongQuan();
            DataRow thongKe = duLieu.Tables[0].Rows[0];
            lit_goi.Text = So(thongKe["SoGoiDangNhan"]);
            lit_slot.Text = So(thongKe["SlotCon"]);
            lit_cho.Text = So(thongKe["DonChoXacNhan"]);
            lit_ve.Text = So(thongKe["DonDangVe"]);
            if (LaAdmin) lit_khach.Text = So(thongKe["SoTaiKhoanKhach"]);
            gv_don.DataSource = duLieu.Tables[1];
            gv_don.DataBind();
            ChuanHoaBang(gv_don);
            khung_don.Visible = duLieu.Tables[1].Rows.Count > 0;
            ph_trong.Visible = !khung_don.Visible;
            ph_tong_quan.Visible = true;
        });
    }

    protected static string KieuDon(object trangThai)
    {
        switch (Convert.ToString(trangThai))
        {
            case "da_giao": return "admin-badge-ok";
            case "tu_choi":
            case "da_huy": return "admin-badge-error";
            case "cho_xac_nhan":
            case "cho_dat_coc":
            case "cho_duyet_phac_thao":
            case "cho_thanh_toan": return "admin-badge-warn";
            default: return "admin-badge-muted";
        }
    }
}
