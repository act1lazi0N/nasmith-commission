using System;
using System.Configuration;
using System.Data.SqlClient;

public partial class TrangLienHe : TrangTaiKhoan
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;
        ViewState["MaGui"] = Guid.NewGuid();
        pnl_thanh_cong.Visible = Session["NaSmith.LienHeDaGui"] is bool;
        Session.Remove("NaSmith.LienHeDaGui");
        if (TaiKhoanHienTai != null) txt_ten.Text = TaiKhoanHienTai.HoTen;
    }

    protected void Gui(object sender, EventArgs e)
    {
        if (Request.HttpMethod != "POST" || !(ViewState["MaGui"] is Guid))
        {
            BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Vui lòng tải lại.", 409);
            return;
        }
        string ten = txt_ten.Text.Trim();
        string email = HoSoTaiKhoan.ChuanHoaEmail(txt_email.Text);
        string tieuDe = txt_tieu_de.Text.Trim();
        string noiDung = txt_noi_dung.Text.Trim();
        if (ten.Length == 0 || ten.Length > 100 || email == null || tieuDe.Length == 0 || tieuDe.Length > 120
            || noiDung.Length < 10 || noiDung.Length > 2000)
        {
            BaoLoi(lit_loi, "Kiểm tra họ tên, email, tiêu đề và nội dung từ 10 đến 2000 ký tự.");
            return;
        }

        try
        {
            new DAO_LIEN_HE().Gui((Guid)ViewState["MaGui"], ten, email, tieuDe, noiDung);
            Session["NaSmith.LienHeDaGui"] = true;
            ChuyenTrang("~/LienHe.aspx");
        }
        catch (SqlException ex) { BaoLoiHeThong(ex); }
        catch (ConfigurationErrorsException ex) { BaoLoiHeThong(ex); }
    }

    private void BaoLoiHeThong(Exception ex)
    {
        Trace.Warn("LienHe", "Không lưu được tin nhắn liên hệ.", ex);
        BaoLoi(lit_loi, "Chưa gửi được tin nhắn. Vui lòng thử lại.", 503);
    }
}
