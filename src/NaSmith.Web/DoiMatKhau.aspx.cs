using System;

public partial class DoiMatKhau : TrangTaiKhoan
{
    protected void LuuMatKhau(object sender, EventArgs e)
    {
        ThucHien(lit_loi, () =>
        {
            string matKhauMoi = txt_mat_khau_moi.Text;
            if (!XacThucTaiKhoan.MatKhauMoiHopLe(matKhauMoi, txt_xac_nhan.Text))
            {
                BaoLoi(lit_loi, "Mật khẩu mới cần có từ 12 đến 128 ký tự và khớp với ô nhập lại.");
                return;
            }

            string matKhauCu = txt_mat_khau_cu.Text;
            var dao = new DAO_TAI_KHOAN();
            string bam = dao.MatKhau(TaiKhoanHienTai);
            if (bam == null)
            {
                XacThucTaiKhoan.DangXuat(Context);
                ChuyenTrang("~/DangNhap.aspx");
                return;
            }
            if (matKhauCu.Length == 0 || matKhauCu.Length > 128 || !XacThucTaiKhoan.KiemTraMatKhau(matKhauCu, bam))
            {
                BaoLoi(lit_loi, "Mật khẩu hiện tại không đúng.");
                return;
            }

            bool daDoi = dao.DoiMatKhau(TaiKhoanHienTai, XacThucTaiKhoan.Bam(matKhauMoi));
            XacThucTaiKhoan.DangXuat(Context);
            ChuyenTrang(daDoi ? "~/DangNhap.aspx?doimatkhau=1" : "~/DangNhap.aspx");
        });
    }
}
