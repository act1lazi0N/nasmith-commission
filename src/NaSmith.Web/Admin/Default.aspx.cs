using System;
using System.Web.UI;

public partial class QuanTriTongQuan : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        DanhTinhTaiKhoan taiKhoan = XacThucTaiKhoan.HienTai(Context);
        lit_ho_ten.Text = taiKhoan.HoTen;
        lit_vai_tro.Text = XacThucTaiKhoan.TenVaiTro(taiKhoan.VaiTro);
    }
}
