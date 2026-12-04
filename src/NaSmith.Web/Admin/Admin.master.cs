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
        nav_tai_khoan.Visible = taiKhoan.VaiTro == "admin";
        nav_dieu_khoan.Visible = nav_lien_he.Visible = nav_tai_khoan.Visible;

        switch (Path.GetFileName(Request.AppRelativeCurrentExecutionFilePath).ToLowerInvariant())
        {
            case "danhmuc.aspx":
            case "danhmucsua.aspx": nav_danh_muc.Attributes["aria-current"] = "page"; break;
            case "goi.aspx":
            case "goisua.aspx": nav_goi.Attributes["aria-current"] = "page"; break;
            case "don.aspx":
            case "donsua.aspx":
            case "dontao.aspx":
            case "donbangiao.aspx":
            case "dontiendo.aspx": nav_don.Attributes["aria-current"] = "page"; break;
            case "danhgia.aspx":
            case "danhgiasua.aspx": nav_danh_gia.Attributes["aria-current"] = "page"; break;
            case "dieukhoan.aspx":
            case "dieukhoansua.aspx": nav_dieu_khoan.Attributes["aria-current"] = "page"; break;
            case "lienhe.aspx": nav_lien_he.Attributes["aria-current"] = "page"; break;
            case "taikhoan.aspx":
            case "taikhoansua.aspx":
            case "taikhoanxacnhan.aspx": nav_tai_khoan.Attributes["aria-current"] = "page"; break;
            default: nav_tong_quan.Attributes["aria-current"] = "page"; break;
        }
    }
}
