using System;
using System.Web.UI;

public partial class KhungKhach : MasterPage
{
    protected override void OnPreRender(EventArgs e)
    {
        base.OnPreRender(e);
        string trang = Request.AppRelativeCurrentExecutionFilePath;
        if (string.Equals(trang, "~/Default.aspx", StringComparison.OrdinalIgnoreCase) || trang == "~/")
            lnk_trang_chu.Attributes["aria-current"] = "page";
        if (string.Equals(trang, "~/BangGia.aspx", StringComparison.OrdinalIgnoreCase))
            lnk_bang_gia.Attributes["aria-current"] = "page";
    }
}
