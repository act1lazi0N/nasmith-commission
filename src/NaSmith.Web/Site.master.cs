using System;
using System.Globalization;
using System.Web.UI;

public partial class KhungKhach : MasterPage
{
    protected override void OnPreRender(EventArgs e)
    {
        base.OnPreRender(e);
        DanhTinhTaiKhoan taiKhoan = XacThucTaiKhoan.HienTai(Context);
        lnk_dang_nhap.Visible = taiKhoan == null;
        lnk_tai_khoan.Visible = taiKhoan != null;
        lnk_don_cua_toi.Visible = taiKhoan != null;
        lnk_dang_xuat.Visible = taiKhoan != null;
        lnk_quan_tri.Visible = taiKhoan != null && XacThucTaiKhoan.LaQuanTri(taiKhoan.VaiTro);
        lit_so_dong_gio.Text = GioCommission.Lay(Session).Count.ToString(CultureInfo.InvariantCulture);

        string trang = Request.AppRelativeCurrentExecutionFilePath;
        if (string.Equals(trang, "~/Default.aspx", StringComparison.OrdinalIgnoreCase) || trang == "~/")
            lnk_trang_chu.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/BangGia.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_bang_gia.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/GioCommission.aspx", StringComparison.OrdinalIgnoreCase))
        {
            lnk_gio.Attributes["aria-current"] = "page";
            lnk_dang_nhap.HRef = "~/DangNhap.aspx?tiep=gio";
        }
        if (string.Equals(trang, "~/DonCuaToi.aspx", StringComparison.OrdinalIgnoreCase)
            || string.Equals(trang, "~/DanhGiaDon.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_don_cua_toi.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/DangNhap.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_dang_nhap.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/TaiKhoan.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_tai_khoan.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/DangXuat.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_dang_xuat.Attributes["aria-current"] = "page";
    }
}
