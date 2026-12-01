using System;
using System.Web.UI;

public partial class KhungKhach : MasterPage
{
    protected override void OnPreRender(EventArgs e)
    {
        base.OnPreRender(e);
        DanhTinhTaiKhoan taiKhoan = XacThucTaiKhoan.HienTai(Context);
        lnk_dang_nhap.Visible = taiKhoan == null;
        lnk_tai_khoan.Visible = taiKhoan != null;
        lnk_dang_xuat.Visible = taiKhoan != null;
        lnk_quan_tri.Visible = taiKhoan != null && XacThucTaiKhoan.LaQuanTri(taiKhoan.VaiTro);

        string trang = Request.AppRelativeCurrentExecutionFilePath;
        if (string.Equals(trang, "~/Default.aspx", StringComparison.OrdinalIgnoreCase) || trang == "~/")
            lnk_trang_chu.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/BangGia.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_bang_gia.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/DangNhap.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_dang_nhap.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/TaiKhoan.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_tai_khoan.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/DangXuat.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_dang_xuat.Attributes["aria-current"] = "page";
    }
}
