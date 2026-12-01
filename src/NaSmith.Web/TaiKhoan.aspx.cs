using System;

public partial class TaiKhoan : TrangTaiKhoan
{
    protected void Page_Load(object sender, EventArgs e)
    {
        DanhTinhTaiKhoan taiKhoan = TaiKhoanHienTai;
        lit_vai_tro.Text = XacThucTaiKhoan.TenVaiTro(taiKhoan.VaiTro);
        if (IsPostBack) return;

        txt_ho_ten.Text = taiKhoan.HoTen;
        txt_email.Text = taiKhoan.Email;
        txt_dien_thoai.Text = taiKhoan.DienThoai;
        if (Request.QueryString["daluu"] == "1")
            lit_trang_thai.Text = "Đã lưu hồ sơ.";
    }

    protected void LuuHoSo(object sender, EventArgs e)
    {
        ThucHien(lit_loi, () =>
        {
            HoSoTaiKhoan hoSo;
            string loi;
            if (!HoSoTaiKhoan.ThuDoc(txt_ho_ten.Text, txt_email.Text, txt_dien_thoai.Text, out hoSo, out loi))
            {
                BaoLoi(lit_loi, loi);
                return;
            }

            if (!new DAO_TAI_KHOAN().CapNhat(TaiKhoanHienTai, hoSo))
            {
                XacThucTaiKhoan.DangXuat(Context);
                ChuyenTrang("~/DangNhap.aspx?tiep=taikhoan");
                return;
            }

            ChuyenTrang("~/TaiKhoan.aspx?daluu=1");
        });
    }
}
