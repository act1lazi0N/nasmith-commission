using System;

public partial class DangKy : TrangTaiKhoan
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (TaiKhoanHienTai != null)
            ChuyenTrang("~/TaiKhoan.aspx");
    }

    protected void XuLyDangKy(object sender, EventArgs e)
    {
        if (TaiKhoanHienTai != null) return;

        ThucHien(lit_loi, () =>
        {
            HoSoTaiKhoan hoSo;
            string loi;
            if (!HoSoTaiKhoan.ThuDoc(txt_ho_ten.Text, txt_email.Text, txt_dien_thoai.Text, out hoSo, out loi))
            {
                BaoLoi(lit_loi, loi);
                return;
            }

            if (!XacThucTaiKhoan.MatKhauMoiHopLe(txt_mat_khau.Text, txt_xac_nhan.Text))
            {
                BaoLoi(lit_loi, "Mật khẩu cần có từ 12 đến 128 ký tự và khớp với ô nhập lại.");
                return;
            }

            new DAO_TAI_KHOAN().DangKy(hoSo, XacThucTaiKhoan.Bam(txt_mat_khau.Text));
            ChuyenTrang("~/DangNhap.aspx?moi=1");
        });
    }
}
