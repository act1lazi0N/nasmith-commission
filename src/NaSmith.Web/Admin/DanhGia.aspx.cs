using System;
using System.Data;
using System.Web;

public partial class QuanTriDanhGia : TrangQuanTriDanhGia
{
    protected void Page_Load(object sender, EventArgs e)
    {
        lnk_them.Visible = LaAdmin;
        if (IsPostBack) return;

        string tim = (Request.QueryString["tim"] ?? "").Trim();
        txt_tim.Text = tim.Length > 120 ? tim.Substring(0, 120) : tim;
        string trangThai = Request.QueryString["trangThai"] ?? "";
        if (ddl_trang_thai.Items.FindByValue(trangThai) != null) ddl_trang_thai.SelectedValue = trangThai;
        if (Request.QueryString["tb"] == "them") lit_thong_bao.Text = "Đã thêm đánh giá. Bài đang chờ duyệt.";
        if (Request.QueryString["tb"] == "xoa") lit_thong_bao.Text = "Đã xóa đánh giá.";

        int trang;
        XuLy(lit_loi, () => Nap(DocSo(Request.QueryString["trang"], out trang) ? trang : 1));
    }

    protected void Loc(object sender, EventArgs e)
    {
        if (Request.HttpMethod != "POST") return;
        if (txt_tim.Text.Trim().Length > 120)
        {
            BaoLoi(lit_loi, "Từ khóa tối đa 120 ký tự.");
            return;
        }
        ChuyenTrang(UrlLoc(1));
    }

    private void Nap(int trang)
    {
        string tim = txt_tim.Text.Trim();
        string trangThai = ddl_trang_thai.SelectedValue;
        DataSet duLieu = Dao.DanhSach(TaiKhoanHienTai.Id, tim.Length == 0 ? null : tim,
            trangThai.Length == 0 ? null : trangThai, trang);
        DataTable bang = duLieu.Tables[0];
        DataRow ketQua = duLieu.Tables[1].Rows[0];
        int tong = (int)ketQua["Tong"];
        int hienTai = (int)ketQua["Trang"];
        int soTrang = (tong + 9) / 10;
        lit_so_ket_qua.Text = tong + " đánh giá";
        ph_bang.Visible = bang.Rows.Count > 0;
        ph_trong.Visible = !ph_bang.Visible;
        rpt_danh_gia.DataSource = bang;
        rpt_danh_gia.DataBind();

        pnl_trang.Visible = soTrang > 1;
        lit_trang.Text = "Trang " + hienTai + " / " + soTrang;
        lnk_truoc.Visible = hienTai > 1;
        lnk_sau.Visible = hienTai < soTrang;
        lnk_truoc.NavigateUrl = UrlLoc(hienTai - 1);
        lnk_sau.NavigateUrl = UrlLoc(hienTai + 1);
    }

    private string UrlLoc(int trang)
    {
        return "~/Admin/DanhGia.aspx?tim=" + HttpUtility.UrlEncode(txt_tim.Text.Trim())
            + "&trangThai=" + ddl_trang_thai.SelectedValue + "&trang=" + trang;
    }
}
