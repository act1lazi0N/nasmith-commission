using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;

public partial class QuanTriDonSua : TrangQuanTriDon
{
    protected DataRow Don { get; private set; }
    protected decimal ConLai { get { return (decimal)Don["TongTien"] - (decimal)Don["DaThanhToan"]; } }
    private DataTable tuyChon;
    private int PhienBan { get { return (int?)ViewState["PhienBan"] ?? 0; } }
    private bool XacNhanXoa { get { return Request.QueryString["xoa"] == "1"; } }

    protected override void OnPreRender(EventArgs e)
    {
        ph_don.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (!HienThiDon.MaHopLe(Ma)) BaoLoi(lit_loi, "Không tìm thấy đơn commission.", 404);
            else XuLy(lit_loi, Nap);
        }
        base.OnPreRender(e);
    }

    protected void Chuyen(object sender, EventArgs e)
    {
        if (!KiemTraDonPost()) return;
        string trangThai = ddl_trang_thai.SelectedValue;
        string ghiChu = txt_ghi_chu.Text.Trim();
        if (!HienThiDon.MaHopLe(Ma) || !HienThiDon.MaTrangThai.Contains(trangThai) || ghiChu.Length > 500)
        {
            BaoLoi(lit_loi, "Chọn trạng thái và nhập ghi chú tối đa 500 ký tự.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            Dao.ChuyenTrangThai(Ma, PhienBan, trangThai, ghiChu);
            ChuyenTrang(HienThiDon.ChiTietQuanTri(Ma) + "&tb=trang_thai");
        });
    }

    protected void ThanhToan(object sender, EventArgs e)
    {
        if (!KiemTraDonPost()) return;
        if (!LaAdmin)
        {
            BaoLoi(lit_loi, "Chỉ quản trị viên có thể xác nhận thanh toán.", 403);
            return;
        }
        string loai = ViewState["LoaiThanhToan"] as string;
        string maChuyenKhoan = txt_chuyen_khoan.Text.Trim();
        decimal soTien;
        if (!HienThiDon.MaHopLe(Ma) || loai == null || maChuyenKhoan.Length == 0 || maChuyenKhoan.Length > 100
            || !decimal.TryParse(txt_tien.Text.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out soTien)
            || soTien <= 0 || soTien > 999999999999999999m)
        {
            BaoLoi(lit_loi, "Nhập số tiền VND nguyên dương và mã giao dịch tối đa 100 ký tự.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            Dao.XacNhanThanhToan(Ma, PhienBan, loai, soTien, maChuyenKhoan);
            ChuyenTrang(HienThiDon.ChiTietQuanTri(Ma) + "&tb=thanh_toan");
        });
    }

    protected void LuuTru(object sender, EventArgs e)
    {
        if (!KiemTraDonPost()) return;
        if (!HienThiDon.MaHopLe(Ma) || !XacNhanXoa)
        {
            BaoLoi(lit_loi, "Mở trang xác nhận để lưu trữ đơn.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            Dao.LuuTru(Ma, PhienBan);
            ChuyenTrang("~/Admin/Don.aspx?tb=luu_tru");
        });
    }

    protected IEnumerable<DataRowView> TuyChon(object id)
    {
        return tuyChon.DefaultView.Cast<DataRowView>().Where(dong => (int)dong["ChiTietId"] == (int)id);
    }

    protected static string NguoiThucHien(object hoTen)
    {
        return hoTen == DBNull.Value ? "" : "· " + (string)hoTen;
    }

    protected static string NgaySua(object ngay)
    {
        return ngay == DBNull.Value ? "" : HienThiDon.NgayGio(ngay);
    }

    protected static string TenKhoan(object loai)
    {
        return (string)loai == "coc" ? "Tiền cọc" : "Tiền còn lại";
    }

    private bool KiemTraDonPost()
    {
        if (!KiemTraPost(lit_loi)) return false;
        if (Ma == ViewState["MaDon"] as string && PhienBan > 0) return true;
        BaoLoi(lit_loi, "Biểu mẫu không khớp với đơn. Vui lòng tải lại trang.", 409);
        return false;
    }

    private void Nap()
    {
        DataSet duLieu = Dao.ChiTiet(Ma);
        if (duLieu.Tables[0].Rows.Count == 0)
        {
            BaoLoi(lit_loi, "Không tìm thấy đơn commission.", 404);
            return;
        }

        Don = duLieu.Tables[0].Rows[0];
        if (!IsPostBack)
        {
            ViewState["MaDon"] = Ma;
            ViewState["PhienBan"] = (int)Don["PhienBan"];
        }
        bool vuaThayDoi = Ma != ViewState["MaDon"] as string || PhienBan != (int)Don["PhienBan"];
        bool luuTru = (bool)Don["LuuTru"];
        string trangThai = (string)Don["TrangThai"];
        bool coTheSua = !luuTru && !vuaThayDoi && !XacNhanXoa;

        ph_don.Visible = true;
        ph_nhan_luu_tru.Visible = luuTru;
        ph_thong_tin_luu.Visible = luuTru && !Don.IsNull("LuuTruLuc");
        ph_anh.Visible = duLieu.Tables[3].Rows.Count > 0;
        ph_chua_cap_nhat.Visible = duLieu.Tables[5].Rows.Count == 0;
        lnk_dieu_khoan.NavigateUrl = HienThiDon.DieuKhoan(Don["DieuKhoanId"]);
        lnk_dieu_khoan.Text = Server.HtmlEncode((string)Don["PhienBanDieuKhoan"]);

        tuyChon = duLieu.Tables[2];
        GanBang(rpt_tac_pham, duLieu.Tables[1]);
        GanBang(rpt_anh, duLieu.Tables[3]);
        GanBang(rpt_lich_su, duLieu.Tables[4]);
        GanBang(rpt_tien_do, duLieu.Tables[5]);
        GanBang(rpt_thanh_toan, duLieu.Tables[6]);

        string url = HienThiDon.ChiTietQuanTri(Ma);
        ph_cho_khach.Visible = !luuTru && trangThai == "cho_duyet_phac_thao";
        ph_ban_giao.Visible = !luuTru && (trangThai == "dang_hoan_thien" || trangThai == "cho_thanh_toan" || trangThai == "da_giao");
        lnk_ban_giao.NavigateUrl = "~/Admin/DonBanGiao.aspx?ma=" + Ma;
        lnk_tien_do.NavigateUrl = UrlTienDo(Ma);
        lnk_tien_do.Visible = coTheSua && trangThai != "da_huy" && trangThai != "tu_choi" && trangThai != "da_giao";
        lnk_xoa.NavigateUrl = url + "&xoa=1";
        lnk_huy_xoa.NavigateUrl = url;
        ph_xoa.Visible = coTheSua && trangThai == "da_huy";
        pnl_xac_nhan.Visible = !luuTru && !vuaThayDoi && XacNhanXoa && trangThai == "da_huy";

        NapTrangThai(coTheSua, trangThai);
        NapThanhToan(coTheSua, trangThai);
        if (vuaThayDoi && lit_loi.Text.Length == 0)
            BaoLoi(lit_loi, "Đơn vừa thay đổi. Tải lại trang trước khi tiếp tục.", 409);

        if (!IsPostBack)
        {
            switch (Request.QueryString["tb"])
            {
                case "da_tao": lit_thanh_cong.Text = "Đã tạo đơn hộ khách."; break;
                case "trang_thai": lit_thanh_cong.Text = "Đã cập nhật trạng thái đơn."; break;
                case "thanh_toan": lit_thanh_cong.Text = "Đã xác nhận khoản thanh toán."; break;
                case "tien_do": lit_thanh_cong.Text = "Đã lưu cập nhật tiến độ."; break;
            }
        }
    }

    private void NapTrangThai(bool coTheSua, string trangThai)
    {
        string luaChon = ddl_trang_thai.SelectedValue;
        ddl_trang_thai.Items.Clear();
        ddl_trang_thai.Items.Add(new ListItem("Chọn trạng thái", ""));
        if (coTheSua)
        {
            switch (trangThai)
            {
                case "cho_xac_nhan": ThemTrangThai("cho_dat_coc", "tu_choi"); break;
                case "cho_dat_coc": if ((decimal)Don["TienCoc"] == 0) ThemTrangThai("dang_phac_thao"); break;
                case "dang_phac_thao": ThemTrangThai("cho_duyet_phac_thao"); break;
                case "dang_hoan_thien": ThemTrangThai("cho_thanh_toan"); break;
                case "cho_thanh_toan": if (ConLai == 0) ThemTrangThai("da_giao"); break;
            }
            if ((trangThai == "cho_xac_nhan" || trangThai == "cho_dat_coc") && (int)Don["SoKhoan"] == 0)
                ThemTrangThai("da_huy");
        }
        if (ddl_trang_thai.Items.FindByValue(luaChon) != null) ddl_trang_thai.SelectedValue = luaChon;
        pnl_chuyen.Visible = ddl_trang_thai.Items.Count > 1;
    }

    private void ThemTrangThai(params string[] trangThai)
    {
        foreach (string ma in trangThai)
            ddl_trang_thai.Items.Add(new ListItem(HienThiDon.TrangThai(ma), ma));
    }

    private void NapThanhToan(bool coTheSua, string trangThai)
    {
        decimal canNhan = trangThai == "cho_dat_coc" && (int)Don["SoKhoan"] == 0 ? (decimal)Don["TienCoc"]
            : trangThai == "cho_thanh_toan" ? ConLai : 0;
        bool coTheXacNhan = canNhan > 0 && coTheSua;
        pnl_thanh_toan.Visible = coTheXacNhan && LaAdmin;
        ph_cho_admin.Visible = coTheXacNhan && !LaAdmin;
        if (!pnl_thanh_toan.Visible) return;

        string loai = trangThai == "cho_dat_coc" ? "coc" : "con_lai";
        if (!IsPostBack) ViewState["LoaiThanhToan"] = loai;
        lit_loai_thanh_toan.Text = TenKhoan(loai);
        lit_tien_can_nhan.Text = HienThiGoi.Gia(canNhan);
    }

    private static void GanBang(Repeater repeater, DataTable bang)
    {
        repeater.DataSource = bang;
        repeater.DataBind();
    }
}
