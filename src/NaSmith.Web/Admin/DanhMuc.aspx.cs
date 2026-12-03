using System;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class QuanTriDanhMuc : TrangQuanTriCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Request.QueryString["tb"])
        {
            case "luu": lit_ket_qua.Text = "Đã lưu danh mục."; break;
            case "xoa": lit_ket_qua.Text = "Đã xóa danh mục."; break;
        }
        DocQuanTri(lit_loi, Nap);
    }

    protected void Loc(object sender, EventArgs e)
    {
        GhiQuanTri(lit_loi, Nap);
    }

    protected void XuLyDong(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName != "XoaDanhMuc") return;
        GhiQuanTri(lit_loi, () =>
        {
            var dong = (GridViewRow)((Control)e.CommandSource).NamingContainer;
            DataKey khoa = gv_danh_muc.DataKeys[dong.RowIndex];
            int soGoi = Dao.XoaDanhMuc((int)khoa["Id"], (int)khoa["PhienBan"]);
            if (soGoi > 0)
            {
                BaoLoi(lit_loi, "Không thể xóa danh mục vì còn " + So(soGoi) + " gói.", 409);
                return;
            }
            ChuyenTrang("~/Admin/DanhMuc.aspx?tb=xoa");
        });
    }

    private void Nap()
    {
        bool? hoatDong = null;
        if (ddl_trang_thai.SelectedValue != "") hoatDong = ddl_trang_thai.SelectedValue == "1";
        gv_danh_muc.DataSource = Dao.DanhMuc(TimKiem(txt_tim, 100), hoatDong);
        gv_danh_muc.DataBind();
    }
}
