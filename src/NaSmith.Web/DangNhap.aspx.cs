using System;
using System.Configuration;

public partial class DangNhap : TrangTaiKhoan
{
    protected void Page_Load(object sender, EventArgs e)
    {
        bool cheDoDemo;
        ph_demo.Visible = bool.TryParse(ConfigurationManager.AppSettings["NaSmith.CheDoDemo"], out cheDoDemo) && cheDoDemo;
        if (TaiKhoanHienTai != null)
        {
            ChuyenTrang(DichSauDangNhap(TaiKhoanHienTai.VaiTro));
            return;
        }

        if (IsPostBack) return;
        if (Request.QueryString["moi"] == "1")
            lit_trang_thai.Text = "Đã tạo tài khoản. Bạn có thể đăng nhập.";
        if (Request.QueryString["doimatkhau"] == "1")
            lit_trang_thai.Text = "Đã đổi mật khẩu. Vui lòng đăng nhập lại.";
    }

    protected void XuLyDangNhap(object sender, EventArgs e)
    {
        if (TaiKhoanHienTai != null) return;

        ThucHien(lit_loi, () =>
        {
            string email = HoSoTaiKhoan.ChuanHoaEmail(txt_dang_nhap.Text);
            string dienThoai = email == null ? HoSoTaiKhoan.ChuanHoaDienThoai(txt_dang_nhap.Text) : null;
            string matKhau = txt_mat_khau.Text;
            if ((email == null && dienThoai == null) || matKhau.Length == 0 || matKhau.Length > 128)
            {
                BaoLoi(lit_loi, "Nhập email hoặc số điện thoại hợp lệ và mật khẩu.");
                return;
            }

            string vaiTro;
            KetQuaDangNhap ketQua = XacThucTaiKhoan.ThuDangNhap(Context, email, dienThoai, matKhau, out vaiTro);
            if (ketQua == KetQuaDangNhap.QuaGioiHan)
            {
                Response.Headers["Retry-After"] = "300";
                BaoLoi(lit_loi, "Bạn đã thử đăng nhập quá nhiều lần. Vui lòng thử lại sau 5 phút.", 429);
                return;
            }

            if (ketQua == KetQuaDangNhap.SaiThongTin)
            {
                BaoLoi(lit_loi, "Thông tin đăng nhập không đúng hoặc tài khoản chưa thể đăng nhập.");
                return;
            }

            ChuyenTrang(DichSauDangNhap(vaiTro));
        });
    }

    private string DichSauDangNhap(string vaiTro)
    {
        string tiep = Request.QueryString["tiep"];
        if (tiep == "matkhau") return "~/DoiMatKhau.aspx";
        if (tiep == "taikhoan") return "~/TaiKhoan.aspx";
        if (tiep == "gio") return "~/GioCommission.aspx";
        if (tiep == "dat") return "~/DatCommission.aspx";
        if (tiep == "don") return "~/DonCuaToi.aspx";
        return XacThucTaiKhoan.LaQuanTri(vaiTro) ? "~/Admin/Default.aspx" : "~/TaiKhoan.aspx";
    }
}
