using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI.WebControls;

public partial class TrangDanhGiaDon : TrangTaiKhoan
{
    private readonly DAO_DANH_GIA dao = new DAO_DANH_GIA();
    private string Ma { get { return Request.QueryString["ma"]; } }
    private bool LaKhach { get { return TaiKhoanHienTai != null && TaiKhoanHienTai.VaiTro == "khach"; } }

    protected override void OnPreRender(EventArgs e)
    {
        ph_don.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (!LaKhach) BaoLoi(lit_loi, "Chỉ khách hàng có thể đánh giá đơn của mình.", 403);
            else if (!HienThiDon.MaHopLe(Ma)) BaoLoi(lit_loi, "Không tìm thấy đơn đã giao.", 404);
            else XuLy(Nap);
        }
        base.OnPreRender(e);
    }

    protected void Gui(object sender, EventArgs e)
    {
        if (Request.HttpMethod != "POST" || !LaKhach)
        {
            BaoLoi(lit_loi, "Bạn không có quyền gửi đánh giá này.", 403);
            return;
        }
        if (!HienThiDon.MaHopLe(Ma) || Ma != ViewState["MaDon"] as string)
        {
            BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Hãy mở lại đơn đã giao.", 409);
            return;
        }

        int goiId;
        if (!int.TryParse(ddl_goi.SelectedValue, NumberStyles.None, CultureInfo.InvariantCulture, out goiId) || goiId < 1)
        {
            BaoLoi(lit_loi, "Chọn một gói trong đơn để đánh giá.");
            return;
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
        XuLy(() =>
        {
            dao.KhachTao(TaiKhoanHienTai.Id, Ma, goiId, ten, sao, noiDung);
            ChuyenTrang(HienThiDanhGia.UrlKhach(Ma) + "&tb=da_gui");
        });
    }

    protected static string TrangThai(object id, object trangThai, object daXoa, object soSao)
    {
        if (id == DBNull.Value) return "Có thể đánh giá";
        if ((bool)daXoa) return "Đánh giá đã được gỡ";
        return soSao + "/5 sao · " + HienThiDanhGia.TrangThai(trangThai, daXoa);
    }

    private void Nap()
    {
        DataSet duLieu = dao.CuaToi(TaiKhoanHienTai.Id, Ma);
        if (duLieu.Tables[0].Rows.Count == 0)
        {
            BaoLoi(lit_loi, "Không tìm thấy đơn đã giao.", 404);
            return;
        }

        lit_don.Text = Ma + " · " + duLieu.Tables[0].Rows[0]["TieuDe"];
        lnk_quay_lai.NavigateUrl = HienThiDon.ChiTiet(Ma);
        lnk_quay_lai.Text = "← " + Ma;
        pnl_thanh_cong.Visible = Request.QueryString["tb"] == "da_gui" && lit_loi.Text.Length == 0;
        ph_don.Visible = true;
        if (!IsPostBack)
        {
            ViewState["MaDon"] = Ma;
            HienThiDanhGia.NapSoSao(ddl_sao);
        }
        rpt_goi.DataSource = duLieu.Tables[1];
        rpt_goi.DataBind();

        string cu = ddl_goi.SelectedValue;
        ddl_goi.Items.Clear();
        foreach (DataRow dong in duLieu.Tables[1].Rows)
        {
            if (dong.IsNull("DanhGiaId"))
                ddl_goi.Items.Add(new ListItem((string)dong["TenGoi"], Convert.ToString(dong["GoiId"], CultureInfo.InvariantCulture)));
        }
        pnl_gui.Visible = ddl_goi.Items.Count > 0;
        if (ddl_goi.Items.FindByValue(cu) != null) ddl_goi.SelectedValue = cu;
    }

    private void XuLy(Action thaoTac)
    {
        try { thaoTac(); }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 57001: BaoLoi(lit_loi, "Tài khoản không có quyền gửi đánh giá.", 403); break;
                case 57002: BaoLoi(lit_loi, "Không tìm thấy đơn đã giao.", 404); break;
                case 57004: BaoLoi(lit_loi, "Kiểm tra lại gói và nội dung đánh giá."); break;
                case 57005: BaoLoi(lit_loi, "Bạn đã gửi đánh giá cho gói này trong đơn.", 409); break;
                case 1205: BaoLoi(lit_loi, "Đơn đang được xử lý. Vui lòng thử lại.", 409); break;
                default: BaoLoiHeThong(ex); break;
            }
        }
        catch (ConfigurationErrorsException ex) { BaoLoiHeThong(ex); }
    }

    private void BaoLoiHeThong(Exception loi)
    {
        Trace.Warn("DanhGiaDon", "Không xử lý được đánh giá của đơn.", loi);
        BaoLoi(lit_loi, "Đánh giá tạm thời chưa sẵn sàng. Vui lòng thử lại.", 503);
    }
}
