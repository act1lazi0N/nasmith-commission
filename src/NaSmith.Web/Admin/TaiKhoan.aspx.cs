using System;
using System.Data;

public partial class QuanTriTaiKhoan : TrangQuanTriTaiKhoan
{
    private int Trang
    {
        get { return (ViewState["Trang"] as int?) ?? 1; }
        set { ViewState["Trang"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        switch (Request.QueryString["tb"])
        {
            case "them": lit_ket_qua.Text = "Đã thêm tài khoản."; break;
            case "luu": lit_ket_qua.Text = "Đã lưu tài khoản."; break;
            case "matkhau": lit_ket_qua.Text = "Đã đặt lại mật khẩu."; break;
            case "khoa": lit_ket_qua.Text = "Đã khóa tài khoản."; break;
            case "mo": lit_ket_qua.Text = "Đã mở khóa tài khoản."; break;
            case "xoa": lit_ket_qua.Text = "Đã xóa tài khoản."; break;
        }
        DocTaiKhoan(lit_loi, () => Nap(1));
    }

    protected void Loc(object sender, EventArgs e) { GhiTaiKhoan(lit_loi, () => Nap(1)); }
    protected void TrangTruoc(object sender, EventArgs e) { GhiTaiKhoan(lit_loi, () => Nap(Trang - 1)); }
    protected void TrangSau(object sender, EventArgs e) { GhiTaiKhoan(lit_loi, () => Nap(Trang + 1)); }

    private void Nap(int trang)
    {
        string tuKhoa = TimKiem(txt_tim, 254);
        DataSet duLieu = TaiKhoanDao.DanhSach(tuKhoa, ddl_vai_tro.SelectedValue,
            ddl_trang_thai.SelectedValue, ddl_sap_xep.SelectedValue, trang);
        rpt_tai_khoan.DataSource = duLieu.Tables[0];
        rpt_tai_khoan.DataBind();

        DataRow ketQua = duLieu.Tables[1].Rows[0];
        int tong = (int)ketQua["Tong"];
        int soTrang = (int)ketQua["SoTrang"];
        Trang = (int)ketQua["Trang"];
        ph_bang.Visible = tong > 0;
        ph_trong.Visible = tong == 0;
        lit_so_ket_qua.Text = So(tong) + " tài khoản";
        pnl_trang.Visible = soTrang > 1;
        btn_truoc.Enabled = Trang > 1;
        btn_sau.Enabled = Trang < soTrang;
        lit_trang.Text = "Trang " + So(Trang) + " / " + So(soTrang);
    }
}
