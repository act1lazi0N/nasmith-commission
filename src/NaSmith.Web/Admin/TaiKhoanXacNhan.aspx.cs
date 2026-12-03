using System;
using System.Data;

public partial class QuanTriTaiKhoanXacNhan : TrangQuanTriTaiKhoan
{
    private DataRow banGhi;
    private string thaoTac;

    protected void Page_Load(object sender, EventArgs e)
    {
        thaoTac = Request.QueryString["thaoTac"];
        int id = IdTrenUrl() ?? 0;
        if (id == 0 || (thaoTac != "khoa" && thaoTac != "mo" && thaoTac != "xoa"))
        {
            BaoLoi(lit_loi, "Không tìm thấy thao tác này.", 404);
            return;
        }

        DocTaiKhoan(lit_loi, () =>
        {
            banGhi = TaiKhoanDao.Lay(id);
            HienNoiDung();
            if (!IsPostBack)
            {
                ViewState["PhienBan"] = banGhi["PhienBanHoSo"];
                ViewState["ThaoTac"] = thaoTac;
            }
        });
    }

    private void HienNoiDung()
    {
        ph_xac_nhan.Visible = true;
        lit_ho_ten.Text = (string)banGhi["HoTen"];
        bool hoatDong = (bool)banGhi["HoatDong"];
        int soDonMo = (int)banGhi["SoDonMo"];
        bool coTheDoi = CoTheDoiTrangThai(banGhi);
        lit_don_mo.Text = "Đơn đang mở: " + So(soDonMo) + ".";
        lnk_khoa.Visible = false;
        btn_xac_nhan.Visible = coTheDoi;

        switch (thaoTac)
        {
            case "khoa":
                btn_xac_nhan.Text = "Khóa tài khoản";
                lit_hau_qua.Text = "Tài khoản sẽ bị đăng xuất và không thể đăng nhập cho đến khi được mở khóa.";
                btn_xac_nhan.Visible = coTheDoi && hoatDong;
                break;
            case "mo":
                btn_xac_nhan.Text = "Mở khóa tài khoản";
                lit_hau_qua.Text = "Tài khoản có thể đăng nhập lại bằng mật khẩu hiện tại.";
                btn_xac_nhan.Visible = coTheDoi && !hoatDong;
                break;
            case "xoa":
                btn_xac_nhan.Text = "Xóa tài khoản";
                lit_hau_qua.Text = "Tài khoản sẽ bị đăng xuất và mất quyền truy cập. Hồ sơ đơn hàng và tên khách vẫn được giữ.";
                btn_xac_nhan.Visible = coTheDoi && soDonMo == 0;
                lnk_khoa.Visible = coTheDoi && hoatDong && soDonMo > 0;
                lnk_khoa.NavigateUrl = UrlXacNhan(banGhi["Id"], "khoa");
                break;
        }
        lit_tieu_de.Text = btn_xac_nhan.Text;

        if (!coTheDoi)
            BaoLoi(lit_loi, (bool)banGhi["DaXoa"] ? "Tài khoản đã xóa."
                : "Bạn không thể thực hiện thao tác này với tài khoản của mình hoặc quản trị viên cuối cùng.", 409);
        else if (thaoTac == "xoa" && soDonMo > 0)
            BaoLoi(lit_loi, "Không thể xóa tài khoản còn " + So(soDonMo) + " đơn đang mở. Hãy khóa tài khoản thay thế.", 409);
        else if (!btn_xac_nhan.Visible)
            BaoLoi(lit_loi, "Tài khoản đã ở trạng thái yêu cầu.", 409);
    }

    protected void XacNhan(object sender, EventArgs e)
    {
        if (banGhi == null || !btn_xac_nhan.Visible) return;
        GhiTaiKhoan(lit_loi, () =>
        {
            byte[] phienBan = ViewState["PhienBan"] as byte[];
            if (phienBan == null || (string)ViewState["ThaoTac"] != thaoTac)
            {
                BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.", 409);
                return;
            }
            int id = (int)banGhi["Id"];
            if (thaoTac == "xoa") TaiKhoanDao.Xoa(id, phienBan);
            else TaiKhoanDao.KhoaMo(id, phienBan, thaoTac == "mo");
            ChuyenTrang("~/Admin/TaiKhoan.aspx?tb=" + thaoTac);
        }, ex =>
        {
            if (ex.Number != 55009) return false;
            banGhi = TaiKhoanDao.Lay((int)banGhi["Id"]);
            HienNoiDung();
            return (int)banGhi["SoDonMo"] > 0;
        });
    }
}
