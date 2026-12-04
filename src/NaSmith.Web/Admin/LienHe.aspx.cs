using System;
using System.Data;
using System.Globalization;

public partial class QuanTriLienHe : TrangQuanTriNoiDung
{
    private readonly DAO_LIEN_HE dao = new DAO_LIEN_HE();
    private bool ChuaDoc { get { return Request.QueryString["chuaDoc"] == "1"; } }

    protected override void OnPreRender(EventArgs e)
    {
        ph_thu.Visible = ph_danh_sach.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (Id == 0) BaoLoi(lit_loi, "Không tìm thấy tin nhắn.", 404);
            else XuLy(lit_loi, Nap);
        }
        base.OnPreRender(e);
    }

    protected void DaDoc(object sender, EventArgs e)
    {
        if (!KiemTraBieuMau(lit_loi) || !Id.HasValue) return;
        XuLy(lit_loi, () =>
        {
            dao.DaDoc(TaiKhoanHienTai.Id, Id.Value);
            ChuyenTrang(UrlThu(Id.Value) + "&tb=da_doc");
        });
    }

    protected static string UrlThu(object id)
    {
        return "~/Admin/LienHe.aspx?id=" + Convert.ToString(id, CultureInfo.InvariantCulture);
    }

    private void Nap()
    {
        int trang;
        int.TryParse(Request.QueryString["trang"], NumberStyles.None, CultureInfo.InvariantCulture, out trang);
        DataSet duLieu = dao.Lay(TaiKhoanHienTai.Id, Id, ChuaDoc, trang);
        DataTable bang = duLieu.Tables[0];
        if (Id.HasValue)
        {
            if (bang.Rows.Count == 0) { BaoLoi(lit_loi, "Không tìm thấy tin nhắn.", 404); return; }
            DataRow thu = bang.Rows[0];
            if (!IsPostBack) ViewState["Id"] = Id.Value;
            ph_thu.Visible = true;
            lit_tieu_de.Text = (string)thu["TieuDe"];
            lit_ten.Text = (string)thu["HoTen"];
            lit_email.Text = (string)thu["Email"];
            lit_noi_dung.Text = (string)thu["NoiDung"];
            lit_ngay.Text = HienThiDon.NgayGio(thu["NgayTao"]);
            btn_doc.Visible = thu.IsNull("DocLuc");
            if (Request.QueryString["tb"] == "da_doc" && !btn_doc.Visible) lit_ket_qua.Text = "Đã đánh dấu tin nhắn là đã đọc.";
            return;
        }

        ph_danh_sach.Visible = true;
        (ChuaDoc ? lnk_chua_doc : lnk_tat_ca).Attributes["aria-current"] = "page";
        ph_bang.Visible = bang.Rows.Count > 0;
        ph_trong.Visible = !ph_bang.Visible;
        rpt_thu.DataSource = bang;
        rpt_thu.DataBind();
        DataRow phanTrang = duLieu.Tables[1].Rows[0];
        int soTrang = ((int)phanTrang["Tong"] + 14) / 15;
        int hienTai = (int)phanTrang["Trang"];
        pnl_trang.Visible = soTrang > 1;
        lit_trang.Text = "Trang " + hienTai + " / " + soTrang;
        lnk_truoc.Visible = hienTai > 1;
        lnk_sau.Visible = hienTai < soTrang;
        lnk_truoc.NavigateUrl = UrlTrang(hienTai - 1);
        lnk_sau.NavigateUrl = UrlTrang(hienTai + 1);
    }

    private string UrlTrang(int trang)
    {
        return "~/Admin/LienHe.aspx?trang=" + trang + (ChuaDoc ? "&chuaDoc=1" : "");
    }
}
