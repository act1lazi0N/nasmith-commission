using System;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI.WebControls;

public partial class QuanTriDonDanhSach : TrangQuanTriDon
{
    protected bool LuuTru { get { return ddl_luu_tru.SelectedValue == "1"; } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;

        ddl_trang_thai.Items.Add(new ListItem("Tất cả", ""));
        foreach (string trangThai in HienThiDon.MaTrangThai)
            ddl_trang_thai.Items.Add(new ListItem(HienThiDon.TrangThai(trangThai), trangThai));

        txt_tim.Text = (Request.QueryString["tim"] ?? "").Trim();
        if (txt_tim.Text.Length > 120) txt_tim.Text = txt_tim.Text.Substring(0, 120);
        string trangThaiLoc = Request.QueryString["trangThai"] ?? "";
        if (HienThiDon.MaTrangThai.Contains(trangThaiLoc)) ddl_trang_thai.SelectedValue = trangThaiLoc;
        ddl_luu_tru.SelectedValue = Request.QueryString["luuTru"] == "1" ? "1" : "0";
        if (Request.QueryString["tb"] == "luu_tru") lit_thanh_cong.Text = "Đã lưu trữ đơn commission.";

        int trang;
        XuLy(lit_loi, () => Nap(DocSo(Request.QueryString["trang"], out trang) ? trang : 1));
    }

    protected void Loc(object sender, EventArgs e)
    {
        if (!KiemTraPost(lit_loi)) return;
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
        DataSet duLieu = Dao.DanhSach(tim.Length == 0 ? null : tim, trangThai.Length == 0 ? null : trangThai, LuuTru, trang);
        DataTable bang = duLieu.Tables[0];
        DataRow phanTrang = duLieu.Tables[1].Rows[0];
        int tong = (int)phanTrang["Tong"];
        int hienTai = (int)phanTrang["Trang"];
        int soTrang = (tong + 9) / 10;
        lit_so_ket_qua.Text = tong + " đơn";
        ph_ket_qua.Visible = true;
        ph_bang.Visible = bang.Rows.Count > 0;
        ph_trong.Visible = !ph_bang.Visible;
        rpt_don.DataSource = bang;
        rpt_don.DataBind();

        pnl_trang.Visible = soTrang > 1;
        lit_trang.Text = "Trang " + hienTai + " / " + soTrang;
        lnk_truoc.Visible = hienTai > 1;
        lnk_sau.Visible = hienTai < soTrang;
        lnk_truoc.NavigateUrl = UrlLoc(hienTai - 1);
        lnk_sau.NavigateUrl = UrlLoc(hienTai + 1);
    }

    private string UrlLoc(int trang)
    {
        return "~/Admin/Don.aspx?tim=" + HttpUtility.UrlEncode(txt_tim.Text.Trim())
            + "&trangThai=" + ddl_trang_thai.SelectedValue + "&luuTru=" + ddl_luu_tru.SelectedValue + "&trang=" + trang;
    }
}
