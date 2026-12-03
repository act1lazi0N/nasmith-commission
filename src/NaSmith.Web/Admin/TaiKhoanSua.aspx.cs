using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

public partial class QuanTriTaiKhoanSua : TrangQuanTriTaiKhoan
{
    private const string QuyTacMatKhau = "Nhập mật khẩu từ 12 đến 128 ký tự và xác nhận khớp.";
    private DataRow banGhi;

    protected void Page_Load(object sender, EventArgs e)
    {
        int? id = IdTrenUrl();
        lit_tieu_de.Text = id.HasValue ? "Hồ sơ tài khoản" : "Thêm tài khoản";
        lit_mo_ta.Text = id.HasValue ? "Cập nhật thông tin và quyền truy cập của người dùng." : "Nhập thông tin hồ sơ và thiết lập quyền đăng nhập.";
        if (!id.HasValue)
        {
            pnl_ho_so.Visible = ph_mat_khau_moi.Visible = true;
            ph_trang_thai.Visible = false;
            return;
        }

        DocTaiKhoan(lit_loi, () =>
        {
            banGhi = TaiKhoanDao.Lay(id.Value);
            NapTomTat();
            if ((bool)banGhi["DaXoa"]) return;
            if (!IsPostBack) NapHoSo();
            HienXacNhan();
        });
    }

    private void NapTomTat()
    {
        bool daXoa = (bool)banGhi["DaXoa"];
        bool hoatDong = (bool)banGhi["HoatDong"];
        int soDonMo = (int)banGhi["SoDonMo"];
        lit_tieu_de.Text = (string)banGhi["HoTen"];
        lit_ngay_tao.Text = Ngay(banGhi["NgayTao"]);
        lit_so_don.Text = So(banGhi["SoDon"]);
        lit_so_don_mo.Text = So(soDonMo);
        ph_tom_tat.Visible = true;
        ph_da_xoa.Visible = daXoa;
        pnl_ho_so.Visible = pnl_nguy_hiem.Visible = !daXoa;
        ph_trang_thai_moi.Visible = false;
        ddl_vai_tro.Enabled = ddl_hoat_dong.Enabled = !LaCuaToi(banGhi["Id"]);
        lit_goi_y_vai_tro.Text = ddl_vai_tro.Enabled ? "Đổi vai trò sẽ kết thúc các phiên đăng nhập hiện tại."
            : "Bạn có thể sửa hồ sơ của mình. Vai trò và trạng thái được giữ nguyên.";
        ph_khoa_xoa.Visible = CoTheDoiTrangThai(banGhi);
        lnk_khoa_mo.NavigateUrl = UrlXacNhan(banGhi["Id"], hoatDong ? "khoa" : "mo");
        lnk_khoa_mo.Text = hoatDong ? "Khóa tài khoản" : "Mở khóa tài khoản";
        lnk_xoa.NavigateUrl = UrlXacNhan(banGhi["Id"], "xoa");
        lnk_xoa.Visible = soDonMo == 0;
        lit_chan_xoa.Text = soDonMo > 0 ? "Tài khoản còn " + So(soDonMo) + " đơn đang mở. Hãy khóa tài khoản thay thế." : "";
    }

    private void NapHoSo()
    {
        ViewState["PhienBan"] = banGhi["PhienBanHoSo"];
        ViewState["HoatDongCu"] = banGhi["HoatDong"];
        txt_ho_ten.Text = (string)banGhi["HoTen"];
        txt_email.Text = (string)banGhi["Email"];
        txt_dien_thoai.Text = (string)banGhi["DienThoai"];
        ddl_vai_tro.SelectedValue = (string)banGhi["VaiTro"];
        ddl_hoat_dong.SelectedValue = (bool)banGhi["HoatDong"] ? "1" : "0";
    }

    protected void Luu(object sender, EventArgs e) { LuuHoSo(false); }
    protected void XacNhanLuu(object sender, EventArgs e) { LuuHoSo(true); }

    private void LuuHoSo(bool xacNhan)
    {
        GhiTaiKhoan(lit_loi, () =>
        {
            string email = txt_email.Text;

            HoSoTaiKhoan hoSo;
            string loi;
            if (!HoSoTaiKhoan.ThuDoc(txt_ho_ten.Text, email, txt_dien_thoai.Text, out hoSo, out loi))
            {
                if (HoSoTaiKhoan.ChuanHoaEmail(email) == null && !loi.StartsWith("Họ tên", StringComparison.Ordinal))
                    BaoLoi(loi_email, loi);
                else if (HoSoTaiKhoan.ChuanHoaDienThoai(txt_dien_thoai.Text) == null && !loi.StartsWith("Họ tên", StringComparison.Ordinal))
                    BaoLoi(loi_dien_thoai, loi);
                else
                    BaoLoi(loi_ho_ten, loi);
                return;
            }

            string vaiTro = ddl_vai_tro.SelectedValue;
            if (!IdTrenUrl().HasValue)
            {
                if (!KiemTraO(loi_mat_khau, XacThucTaiKhoan.MatKhauMoiHopLe(txt_mat_khau.Text, txt_xac_nhan.Text), QuyTacMatKhau))
                    return;
                TaiKhoanDao.Them(hoSo, vaiTro, XacThucTaiKhoan.Bam(txt_mat_khau.Text));
                ChuyenTrang("~/Admin/TaiKhoan.aspx?tb=them");
                return;
            }

            if (!KiemTraPhienBan()) return;
            bool hoatDong = ddl_hoat_dong.SelectedValue == "1";
            if (LaCuaToi(banGhi["Id"]) && (!hoatDong || vaiTro != "admin"))
            {
                BaoLoi(lit_loi, "Bạn không thể tự khóa hoặc tự hạ vai trò.", 409);
                return;
            }

            if (hoatDong != (bool)ViewState["HoatDongCu"])
            {
                if (!xacNhan || (ViewState["XacNhanHoatDong"] as bool?) != hoatDong)
                {
                    ViewState["XacNhanHoatDong"] = hoatDong;
                    HienXacNhan();
                    btn_xac_nhan.Focus();
                    return;
                }
            }
            else if (xacNhan)
            {
                ViewState.Remove("XacNhanHoatDong");
                HienXacNhan();
                BaoLoi(lit_loi, "Trạng thái đã đổi trong biểu mẫu. Kiểm tra rồi lưu lại.", 409);
                return;
            }

            TaiKhoanDao.Sua((int)banGhi["Id"], (byte[])ViewState["PhienBan"], hoSo, vaiTro, hoatDong);
            ChuyenTrang("~/Admin/TaiKhoan.aspx?tb=luu");
        }, LoiTrung);
    }

    protected void HuyDoiTrangThai(object sender, EventArgs e)
    {
        if (ViewState["HoatDongCu"] == null) return;
        ddl_hoat_dong.SelectedValue = (bool)ViewState["HoatDongCu"] ? "1" : "0";
        ViewState.Remove("XacNhanHoatDong");
        HienXacNhan();
    }

    private void HienXacNhan()
    {
        bool? trangThai = ViewState["XacNhanHoatDong"] as bool?;
        ph_xac_nhan.Visible = trangThai.HasValue;
        pnl_nut_luu.Visible = !trangThai.HasValue;
        pnl_ho_so.DefaultButton = trangThai.HasValue ? "btn_xac_nhan" : "btn_luu";
        if (!trangThai.HasValue) return;
        lit_xac_nhan.Text = trangThai.Value ? "Tài khoản có thể đăng nhập lại."
            : "Tài khoản sẽ bị đăng xuất và không thể đăng nhập cho đến khi được mở khóa.";
    }

    protected void DatMatKhau(object sender, EventArgs e)
    {
        GhiTaiKhoan(lit_loi, () =>
        {
            if (!KiemTraPhienBan() ||
                !KiemTraO(loi_dat_mat_khau, XacThucTaiKhoan.MatKhauMoiHopLe(txt_dat_mat_khau.Text, txt_dat_xac_nhan.Text), QuyTacMatKhau))
                return;
            TaiKhoanDao.DatMatKhau((int)banGhi["Id"], (byte[])ViewState["PhienBan"], XacThucTaiKhoan.Bam(txt_dat_mat_khau.Text));
            if (LaCuaToi(banGhi["Id"]))
            {
                XacThucTaiKhoan.DangXuat(Context);
                ChuyenTrang("~/DangNhap.aspx?tiep=quantri");
                return;
            }
            ChuyenTrang("~/Admin/TaiKhoan.aspx?tb=matkhau");
        });
    }

    private bool KiemTraPhienBan()
    {
        byte[] phienBan = ViewState["PhienBan"] as byte[];
        if (banGhi != null && !(bool)banGhi["DaXoa"] && phienBan != null
            && phienBan.SequenceEqual((byte[])banGhi["PhienBanHoSo"])) return true;
        BaoLoi(lit_loi, "Dữ liệu vừa được người khác cập nhật, hãy tải lại.", 409);
        return false;
    }

    private bool LoiTrung(SqlException ex)
    {
        if (ex.Number == 55004) BaoLoi(loi_email, "Email đã được sử dụng.", 409);
        else if (ex.Number == 55005) BaoLoi(loi_dien_thoai, "Số điện thoại đã được sử dụng.", 409);
        else return false;
        return true;
    }
}
