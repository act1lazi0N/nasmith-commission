using System;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;

public partial class QuanTriDieuKhoanSua : TrangQuanTriNoiDung
{
    private readonly DAO_DIEU_KHOAN dao = new DAO_DIEU_KHOAN();
    private string ThaoTac { get { return Request.QueryString["action"] ?? "luu"; } }
    private static readonly Regex MauPhienBan = new Regex(@"\A[a-zA-Z0-9][a-zA-Z0-9.\-]{0,19}\z", RegexOptions.CultureInvariant);

    protected override void OnPreRender(EventArgs e)
    {
        ph_sua.Visible = pnl_xac_nhan.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (Id == 0 || (ThaoTac != "luu" && (!Id.HasValue || (ThaoTac != "ap" && ThaoTac != "xoa"))))
                BaoLoi(lit_loi, "Không tìm thấy bản nháp.", 404);
            else XuLy(lit_loi, Nap);
        }
        base.OnPreRender(e);
    }

    protected void Luu(object sender, EventArgs e)
    {
        if (ThaoTac != "luu" || !KiemTraDieuKhoan()) return;
        string phienBan = txt_phien_ban.Text.Trim();
        string tieuDe = txt_tieu_de.Text.Trim();
        DataTable muc = TaoBang();
        if (!MauPhienBan.IsMatch(phienBan) || tieuDe.Length == 0 || tieuDe.Length > 120
            || !DocMuc(txt_noi_dung.Text, muc))
        {
            BaoLoi(lit_loi, "Nhập mã phiên bản hợp lệ, tiêu đề tối đa 120 ký tự và 1–12 mục. Tên mỗi mục tối đa 120 ký tự, nội dung tối đa 4000 ký tự.");
            return;
        }
        Ghi(phienBan, tieuDe, muc);
    }

    protected void XacNhan(object sender, EventArgs e)
    {
        if ((ThaoTac != "ap" && ThaoTac != "xoa") || !KiemTraDieuKhoan() || !Id.HasValue) return;
        Ghi(null, null, TaoBang());
    }

    private bool KiemTraDieuKhoan()
    {
        if (!KiemTraBieuMau(lit_loi)) return false;
        if (ThaoTac == ViewState["ThaoTac"] as string) return true;
        BaoLoi(lit_loi, "Biểu mẫu không khớp với thao tác.", 409);
        return false;
    }

    private void Ghi(string phienBan, string tieuDe, DataTable muc)
    {
        XuLy(lit_loi, () =>
        {
            dao.Ghi(TaiKhoanHienTai.Id, ThaoTac, Id, (int?)ViewState["LanSua"], phienBan, tieuDe, muc);
            ChuyenTrang("~/Admin/DieuKhoan.aspx?tb=" + ThaoTac);
        });
    }

    private void Nap()
    {
        if (!IsPostBack)
        {
            ViewState["Id"] = Id.GetValueOrDefault();
            ViewState["ThaoTac"] = ThaoTac;
        }
        if (!Id.HasValue)
        {
            lit_tieu_de.Text = "Tạo bản nháp";
            ph_sua.Visible = true;
            if (!IsPostBack) txt_noi_dung.Text = "## Phạm vi dịch vụ\r\n";
            return;
        }

        DataSet duLieu = dao.QuanTriLay(TaiKhoanHienTai.Id, Id);
        if (duLieu.Tables[0].Rows.Count == 0) { BaoLoi(lit_loi, "Không tìm thấy bản nháp.", 404); return; }
        DataRow ban = duLieu.Tables[0].Rows[0];
        if ((string)ban["TrangThai"] != "nhap")
        {
            BaoLoi(lit_loi, "Chỉ có thể chỉnh sửa hoặc xóa bản nháp.", 409);
            return;
        }
        if (!IsPostBack) ViewState["LanSua"] = (int)ban["LanSua"];
        if ((int?)ViewState["LanSua"] != (int)ban["LanSua"])
        {
            BaoLoi(lit_loi, "Bản nháp vừa thay đổi. Hãy tải lại trang.", 409);
            return;
        }
        if (ThaoTac == "luu")
        {
            lit_tieu_de.Text = "Sửa bản nháp";
            ph_sua.Visible = true;
            if (IsPostBack) return;
            txt_phien_ban.Text = (string)ban["PhienBan"];
            txt_tieu_de.Text = (string)ban["TieuDe"];
            txt_noi_dung.Text = string.Join("\r\n\r\n", duLieu.Tables[1].Rows.Cast<DataRow>()
                .Select(muc => "## " + muc["TieuDe"] + "\r\n" + muc["NoiDung"]));
            return;
        }

        bool apDung = ThaoTac == "ap";
        lit_tieu_de.Text = apDung ? "Áp dụng điều khoản" : "Xóa bản nháp";
        lit_ban.Text = (string)ban["TieuDe"] + " · " + ban["PhienBan"];
        lit_xac_nhan.Text = apDung ? "Bản này sẽ áp dụng cho đơn mới. Đơn đã tạo vẫn mở đúng phiên bản khách đã đồng ý."
            : "Bản nháp và toàn bộ nội dung của bản nháp sẽ bị xóa.";
        btn_xac_nhan.Text = apDung ? "Xác nhận áp dụng" : "Xác nhận xóa";
        btn_xac_nhan.CssClass = apDung ? "button" : "button button-danger";
        rpt_muc.DataSource = duLieu.Tables[1];
        rpt_muc.DataBind();
        pnl_xac_nhan.Visible = true;
    }

    private static DataTable TaoBang()
    {
        var bang = new DataTable();
        bang.Columns.Add("ThuTu", typeof(int));
        bang.Columns.Add("TieuDe", typeof(string));
        bang.Columns.Add("NoiDung", typeof(string));
        return bang;
    }

    private static bool DocMuc(string noiDung, DataTable bang)
    {
        if (noiDung.Length > 50000) return false;
        string[] cacMuc = Regex.Split(noiDung.Replace("\r\n", "\n").Trim(), @"(?m)^## ");
        if (cacMuc.Length < 2 || cacMuc.Length > 13 || cacMuc[0].Length != 0) return false;
        for (int i = 1; i < cacMuc.Length; i++)
        {
            int ketThucTieuDe = cacMuc[i].IndexOf('\n');
            if (ketThucTieuDe < 1) return false;
            string tieuDe = cacMuc[i].Substring(0, ketThucTieuDe).Trim();
            string chiTiet = cacMuc[i].Substring(ketThucTieuDe + 1).Trim();
            if (tieuDe.Length == 0 || tieuDe.Length > 120 || chiTiet.Length == 0 || chiTiet.Length > 4000) return false;
            bang.Rows.Add(i, tieuDe, chiTiet);
        }
        return true;
    }
}
