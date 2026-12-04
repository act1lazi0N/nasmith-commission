using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class QuanTriGoi : TrangQuanTriCatalog
{
    private int Trang
    {
        get { return (ViewState["Trang"] as int?) ?? 1; }
        set { ViewState["Trang"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        lnk_them.Visible = LaAdmin;
        if (IsPostBack) return;

        switch (Request.QueryString["tb"])
        {
            case "luu": lit_ket_qua.Text = "Đã lưu gói commission."; break;
            case "xoa": lit_ket_qua.Text = "Đã xóa gói commission."; break;
        }
        DocQuanTri(lit_loi, () =>
        {
            NapDanhMuc(ddl_danh_muc, Dao.DanhMuc(), "Tất cả");
            Nap(1);
        });
    }

    protected void Loc(object sender, EventArgs e) { GhiQuanTri(lit_loi, () => { HuyXoa(sender, e); Nap(1); }); }
    protected void TrangTruoc(object sender, EventArgs e) { GhiQuanTri(lit_loi, () => { HuyXoa(sender, e); Nap(Trang - 1); }); }
    protected void TrangSau(object sender, EventArgs e) { GhiQuanTri(lit_loi, () => { HuyXoa(sender, e); Nap(Trang + 1); }); }

    protected void XuLyDong(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName != "HoiXoa") return;
        if (!LaAdmin)
        {
            BaoLoi(lit_loi, "Chỉ quản trị viên được xóa gói commission.", 403);
            return;
        }

        GhiQuanTri(lit_loi, () =>
        {
            var dong = (GridViewRow)((Control)e.CommandSource).NamingContainer;
            DataKey khoa = gv_goi.DataKeys[dong.RowIndex];
            ViewState["XoaId"] = khoa["Id"];
            ViewState["XoaPhienBan"] = khoa["PhienBan"];
            lit_ten_xoa.Text = (string)khoa["Ten"];
            lit_don_mo.Text = "Đơn đang mở có gói này: " + So(khoa["SoDonMo"]) + ".";
            pnl_xac_nhan.Visible = true;
            btn_xoa.Focus();
        });
    }

    protected void Xoa(object sender, EventArgs e)
    {
        if (!LaAdmin)
        {
            BaoLoi(lit_loi, "Chỉ quản trị viên được xóa gói commission.", 403);
            return;
        }
        GhiQuanTri(lit_loi, () =>
        {
            if (!(ViewState["XoaId"] is int) || !(ViewState["XoaPhienBan"] is int) || !pnl_xac_nhan.Visible)
                return;
            Dao.XoaGoi((int)ViewState["XoaId"], (int)ViewState["XoaPhienBan"]);
            ChuyenTrang("~/Admin/Goi.aspx?tb=xoa");
        });
    }

    protected void HuyXoa(object sender, EventArgs e)
    {
        ViewState.Remove("XoaId");
        ViewState.Remove("XoaPhienBan");
        pnl_xac_nhan.Visible = false;
    }

    protected static string KieuTrangThai(object trangThai)
    {
        switch (Convert.ToString(trangThai))
        {
            case "hien_thi": return "admin-badge-ok";
            case "het_slot": return "admin-badge-warn";
            default: return "admin-badge-muted";
        }
    }

    protected static string TenTrangThai(object trangThai)
    {
        switch (Convert.ToString(trangThai))
        {
            case "hien_thi": return "Hiển thị";
            case "het_slot": return "Hết slot";
            default: return "Ẩn";
        }
    }

    private void Nap(int trang)
    {
        int danhMuc;
        int? danhMucId = int.TryParse(ddl_danh_muc.SelectedValue, out danhMuc) ? (int?)danhMuc : null;
        DataSet duLieu = Dao.DanhSachGoi(TimKiem(txt_tim, 120), danhMucId,
            ddl_trang_thai.SelectedValue, ddl_sap_xep.SelectedValue, trang);
        gv_goi.DataSource = duLieu.Tables[0];
        gv_goi.DataBind();
        ChuanHoaBang(gv_goi);

        DataRow phanTrang = duLieu.Tables[1].Rows[0];
        Trang = (int)phanTrang["Trang"];
        int soTrang = (int)phanTrang["SoTrang"];
        int tong = (int)phanTrang["Tong"];
        khung_bang.Visible = tong > 0;
        ph_trong.Visible = tong == 0;
        lit_so_ket_qua.Text = So(tong) + " gói commission";
        pnl_trang.Visible = soTrang > 1;
        btn_truoc.Enabled = Trang > 1;
        btn_sau.Enabled = Trang < soTrang;
        lit_trang.Text = "Trang " + So(Trang) + " / " + So(soTrang);
    }
}
