using System;
using System.Web;

public partial class DangXuat : TrangTaiKhoan
{
    protected void XacNhanDangXuat(object sender, EventArgs e)
    {
        if (Request.HttpMethod != "POST")
            throw new HttpException(405, "Thao tác yêu cầu POST.");

        XacThucTaiKhoan.DangXuat(Context);
        ChuyenTrang("~/Default.aspx");
    }
}
