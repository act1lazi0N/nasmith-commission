using System;
using System.IO;
using System.Web.UI;

public partial class BoCucQuanTri : MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        DanhTinhTaiKhoan taiKhoan = XacThucTaiKhoan.HienTai(Context);
        if (taiKhoan == null) return;
        lit_ten.Text = taiKhoan.HoTen;
        lit_vai_tro.Text = XacThucTaiKhoan.TenVaiTro(taiKhoan.VaiTro);

        switch (Path.GetFileName(Request.AppRelativeCurrentExecutionFilePath).ToLowerInvariant())
        {
            case "danhmuc.aspx":
            case "danhmucsua.aspx": nav_danh_muc.Attributes["aria-current"] = "page"; break;
            case "goi.aspx":
            case "goisua.aspx": nav_goi.Attributes["aria-current"] = "page"; break;
            default: nav_tong_quan.Attributes["aria-current"] = "page"; break;
        }
    }
}
