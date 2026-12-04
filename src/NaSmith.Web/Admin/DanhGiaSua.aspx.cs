using System;
using System.Data;
using System.Globalization;
using System.Web.UI.WebControls;

public partial class QuanTriDanhGiaSua : TrangQuanTriDanhGia
{
    private int? Id
    {
        get
        {
            string giaTri = Request.QueryString["id"];
            int id;
            return giaTri == null ? (int?)null : DocSo(giaTri, out id) ? id : 0;
        }
    }
    private int? PhienBan { get { return (int?)ViewState["PhienBan"]; } }
    private bool XacNhanXoa { get { return Request.QueryString["xoa"] == "1"; } }

    protected override void OnPreRender(EventArgs e)
    {
        ph_noi_dung.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (Id == 0 || (XacNhanXoa && !Id.HasValue))
                BaoLoi(lit_loi, "Không tìm thấy đánh giá.", 404);
            else if ((!Id.HasValue || XacNhanXoa) && !LaAdmin)
                BaoLoi(lit_loi, "Chỉ quản trị viên có thể thêm, sửa hoặc xóa đánh giá.", 403);
            else
                XuLy(lit_loi, Nap);
        }
        base.OnPreRender(e);
    }

    protected void Luu(object sender, EventArgs e)
    {
        if (!KiemTraBieuMau(true)) return;

        int? goiId = null;
        if (!Id.HasValue)
        {
            int goi;
            if (!DocSo(ddl_goi.SelectedValue, out goi))
            {
                BaoLoi(lit_loi, "Chọn gói commission của đánh giá.");
                return;
            }
            goiId = goi;
        }

        string ten = txt_ten.Text.Trim();
        string noiDung = txt_noi_dung.Text.Trim();
        byte sao;
        string loi = HienThiDanhGia.LoiNoiDung(ten, noiDung, ddl_sao.SelectedValue, out sao);
        if (loi != null)
        {
            BaoLoi(lit_loi, loi);
            return;
        }
        XuLy(lit_loi, () =>
        {
            Dao.QuanTriLuu(TaiKhoanHienTai.Id, Id, PhienBan, goiId, ten, sao, noiDung);
            ChuyenTrang(Id.HasValue ? HienThiDanhGia.UrlQuanTri(Id.Value) + "&tb=sua" : "~/Admin/DanhGia.aspx?tb=them");
        });
    }

    protected void KiemDuyet(object sender, EventArgs e)
    {
        if (!KiemTraBieuMau(false) || !Id.HasValue) return;
        string thaoTac = ((Button)sender).CommandArgument;
        XuLy(lit_loi, () =>
        {
            Dao.QuanTriXuLy(TaiKhoanHienTai.Id, Id.Value, PhienBan.Value, thaoTac);
            ChuyenTrang(HienThiDanhGia.UrlQuanTri(Id.Value) + "&tb=" + thaoTac);
        });
    }

    protected void Xoa(object sender, EventArgs e)
    {
        if (!KiemTraBieuMau(true, true) || !Id.HasValue) return;
        XuLy(lit_loi, () =>
        {
            Dao.QuanTriXuLy(TaiKhoanHienTai.Id, Id.Value, PhienBan.Value, "xoa");
            ChuyenTrang("~/Admin/DanhGia.aspx?tb=xoa");
        });
    }

    private bool KiemTraBieuMau(bool canAdmin, bool laXoa = false)
    {
        if (Request.HttpMethod != "POST")
        {
            BaoLoi(lit_loi, "Thao tác yêu cầu POST.", 405);
            return false;
        }
        if (canAdmin && !LaAdmin)
        {
            BaoLoi(lit_loi, "Chỉ quản trị viên có thể thêm, sửa hoặc xóa đánh giá.", 403);
            return false;
        }
        if (Id == 0 || (int?)ViewState["Id"] != Id.GetValueOrDefault()
            || (Id.HasValue && !PhienBan.HasValue) || laXoa != XacNhanXoa)
        {
            BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.", 409);
            return false;
        }
        return true;
    }

    private void Nap()
    {
        DataTable bang = Dao.Lay(TaiKhoanHienTai.Id, Id);
        if (!IsPostBack)
        {
            ViewState["Id"] = Id.GetValueOrDefault();
            HienThiDanhGia.NapSoSao(ddl_sao);
        }
        if (!Id.HasValue)
        {
            lit_tieu_de.Text = "Thêm đánh giá";
            lit_goi.Text = "Nhập phản hồi khách đã đồng ý cho đăng.";
            ph_chon_goi.Visible = pnl_sua.Visible = ph_noi_dung.Visible = true;
            string cu = ddl_goi.SelectedValue;
            ddl_goi.DataSource = bang;
            ddl_goi.DataTextField = "Ten";
            ddl_goi.DataValueField = "Id";
            ddl_goi.DataBind();
            ddl_goi.Items.Insert(0, new ListItem("Chọn gói", ""));
            if (ddl_goi.Items.FindByValue(cu) != null) ddl_goi.SelectedValue = cu;
            return;
        }
        if (bang.Rows.Count == 0)
        {
            BaoLoi(lit_loi, "Không tìm thấy đánh giá.", 404);
            return;
        }
        NapDanhGia(bang.Rows[0]);
    }

    private void NapDanhGia(DataRow danhGia)
    {
        int phienBanHienTai = (int)danhGia["PhienBan"];
        bool daXoa = (bool)danhGia["DaXoa"];
        if (!IsPostBack)
        {
            ViewState["PhienBan"] = phienBanHienTai;
            txt_ten.Text = (string)danhGia["TenHienThi"];
            txt_noi_dung.Text = (string)danhGia["NoiDung"];
            ddl_sao.SelectedValue = Convert.ToString(danhGia["SoSao"], CultureInfo.InvariantCulture);
        }

        bool vuaThayDoi = PhienBan != phienBanHienTai || (int?)ViewState["Id"] != Id;
        bool coTheXuLy = !daXoa && !vuaThayDoi && !XacNhanXoa;
        if (vuaThayDoi && lit_loi.Text.Length == 0)
            BaoLoi(lit_loi, "Đánh giá vừa thay đổi. Tải lại trang trước khi tiếp tục.", 409);

        ph_noi_dung.Visible = ph_nguon.Visible = true;
        lit_tieu_de.Text = XacNhanXoa ? "Xóa đánh giá" : coTheXuLy && LaAdmin ? "Sửa đánh giá" : "Đánh giá";
        lit_goi.Text = (string)danhGia["TenGoi"];
        lit_nguon.Text = HienThiDanhGia.Nguon(danhGia["Nguon"]);
        lbl_trang_thai.Visible = true;
        lbl_trang_thai.CssClass = "admin-badge " + HienThiDanhGia.KieuTrangThai(danhGia["TrangThai"], daXoa);
        lbl_trang_thai.Text = HienThiDanhGia.TrangThai(danhGia["TrangThai"], daXoa);
        lnk_don.Visible = !danhGia.IsNull("MaDon");
        if (lnk_don.Visible)
        {
            lnk_don.Text = "Đơn " + (string)danhGia["MaDon"];
            lnk_don.NavigateUrl = HienThiDon.ChiTietQuanTri(danhGia["MaDon"]);
        }
        lit_ten.Text = (string)danhGia["TenHienThi"];
        lit_noi_dung.Text = (string)danhGia["NoiDung"];
        lit_diem.Text = danhGia["SoSao"] + "/5 sao";
        if (!danhGia.IsNull("NguoiSua"))
            lit_cap_nhat.Text = "Cập nhật " + HienThiDon.NgayGio(danhGia["NgayCapNhat"]) + " · " + danhGia["NguoiSua"];
        pnl_sua.Visible = coTheXuLy && LaAdmin;
        ph_doc.Visible = !pnl_sua.Visible;
        ph_duyet.Visible = coTheXuLy;
        btn_duyet.Visible = (string)danhGia["TrangThai"] != "da_duyet";
        btn_an.Visible = (string)danhGia["TrangThai"] != "da_an";
        ph_xoa.Visible = coTheXuLy && LaAdmin;
        pnl_xac_nhan.Visible = !daXoa && !vuaThayDoi && XacNhanXoa;
        string url = HienThiDanhGia.UrlQuanTri(Id.Value);
        lnk_xoa.NavigateUrl = url + "&xoa=1";
        lnk_huy_xoa.NavigateUrl = url;

        if (!IsPostBack)
        {
            switch (Request.QueryString["tb"])
            {
                case "sua": lit_thong_bao.Text = "Đã lưu nội dung đánh giá."; break;
                case "duyet": lit_thong_bao.Text = "Đã duyệt công khai đánh giá."; break;
                case "an": lit_thong_bao.Text = "Đã ẩn đánh giá."; break;
            }
        }
    }
}
