using System;
using System.Data;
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
        GhiQuanTri(lit_loi, () => { HuyXoa(sender, e); Nap(); });
    }

    protected void XuLyDong(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName != "HoiXoa") return;
        GhiQuanTri(lit_loi, () =>
        {
            var dong = (GridViewRow)((Control)e.CommandSource).NamingContainer;
            DataKey khoa = gv_danh_muc.DataKeys[dong.RowIndex];
            int soGoi = (int)khoa["SoGoi"];
            ViewState["XoaId"] = khoa["Id"];
            ViewState["XoaPhienBan"] = khoa["PhienBan"];
            lit_ten_xoa.Text = (string)khoa["Ten"];
            lit_hau_qua.Text = soGoi == 0 ? "Danh mục sẽ được gỡ khỏi bảng giá và danh sách quản trị."
                : "Không thể xóa danh mục còn " + So(soGoi) + " gói. Chuyển các gói sang danh mục khác trước.";
            pnl_xac_nhan.Visible = true;
            btn_xoa.Visible = soGoi == 0;
            if (btn_xoa.Visible) btn_xoa.Focus();
            else btn_huy.Focus();
        });
    }

    protected void Xoa(object sender, EventArgs e)
    {
        GhiQuanTri(lit_loi, () =>
        {
            if (!(ViewState["XoaId"] is int) || !(ViewState["XoaPhienBan"] is int) || !pnl_xac_nhan.Visible || !btn_xoa.Visible)
                return;
            int soGoi = Dao.XoaDanhMuc((int)ViewState["XoaId"], (int)ViewState["XoaPhienBan"]);
            if (soGoi > 0)
            {
                BaoLoi(lit_loi, "Không thể xóa danh mục vì còn " + So(soGoi) + " gói.", 409);
                return;
            }
            ChuyenTrang("~/Admin/DanhMuc.aspx?tb=xoa");
        });
    }

    protected void HuyXoa(object sender, EventArgs e)
    {
        ViewState.Remove("XoaId");
        ViewState.Remove("XoaPhienBan");
        pnl_xac_nhan.Visible = false;
    }

    private void Nap()
    {
        bool? hoatDong = null;
        if (ddl_trang_thai.SelectedValue != "") hoatDong = ddl_trang_thai.SelectedValue == "1";
        DataTable bang = Dao.DanhMuc(TimKiem(txt_tim, 100), hoatDong);
        gv_danh_muc.DataSource = bang;
        gv_danh_muc.DataBind();
        ChuanHoaBang(gv_danh_muc);
        khung_bang.Visible = bang.Rows.Count > 0;
        ph_trong.Visible = !khung_bang.Visible;
        lit_so_ket_qua.Text = So(bang.Rows.Count) + " danh mục";
    }
}
