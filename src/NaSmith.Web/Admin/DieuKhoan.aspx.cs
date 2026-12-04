using System;
using System.Globalization;

public partial class QuanTriDieuKhoan : TrangQuanTriNoiDung
{
    protected void Page_Load(object sender, EventArgs e)
    {
        switch (Request.QueryString["tb"])
        {
            case "luu": lit_ket_qua.Text = "Đã lưu bản nháp."; break;
            case "ap": lit_ket_qua.Text = "Đã áp dụng điều khoản."; break;
            case "xoa": lit_ket_qua.Text = "Đã xóa bản nháp."; break;
        }
        XuLy(lit_loi, () =>
        {
            rpt_ban.DataSource = new DAO_DIEU_KHOAN().QuanTriLay(TaiKhoanHienTai.Id, null).Tables[0];
            rpt_ban.DataBind();
        });
    }

    protected static string TenTrangThai(object trangThai)
    {
        switch ((string)trangThai)
        {
            case "ap_dung": return "Đang áp dụng";
            case "luu_tru": return "Đã lưu trữ";
            default: return "Bản nháp";
        }
    }

    protected static string UrlSua(object id)
    {
        return "~/Admin/DieuKhoanSua.aspx?id=" + Convert.ToString(id, CultureInfo.InvariantCulture);
    }
}
