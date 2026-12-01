using System;
using System.Collections.Specialized;
using System.Data;
using System.Globalization;
using System.Web.UI.WebControls;

public partial class BangGia : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (IsPostBack) return;

        BoLocGoi loc;
        try
        {
            loc = BoLocGoi.Doc(Request.QueryString);
        }
        catch (FormatException ex)
        {
            BaoLoi(400, ex.Message);
            return;
        }

        DocDuLieu(() => NapDanhSach(loc));
    }

    protected void ApDungLoc(object sender, EventArgs e)
    {
        BoLocGoi loc;
        try
        {
            loc = BoLocGoi.Doc(new NameValueCollection
            {
                { "q", txt_tu_khoa.Text }, { "danhmuc", ddl_danh_muc.SelectedValue },
                { "min", txt_gia_tu.Text }, { "max", txt_gia_den.Text }, { "sort", ddl_sap_xep.SelectedValue }
            });
        }
        catch (FormatException ex)
        {
            pnl_loi_loc.Visible = true;
            lit_loi_loc.Text = ex.Message;
            Response.StatusCode = 400;
            Response.TrySkipIisCustomErrors = true;
            return;
        }

        Response.Redirect(ResolveUrl(loc.DiaChi(1)), false);
        Context.ApplicationInstance.CompleteRequest();
    }

    private void NapDanhSach(BoLocGoi loc)
    {
        var dao = new DAO_GOI_COMMISSION();
        ddl_danh_muc.DataSource = dao.DanhMuc();
        ddl_danh_muc.DataTextField = "Ten";
        ddl_danh_muc.DataValueField = "Id";
        ddl_danh_muc.DataBind();
        ddl_danh_muc.Items.Insert(0, new ListItem("Tất cả danh mục", ""));

        txt_tu_khoa.Text = loc.TuKhoa;
        txt_gia_tu.Text = Convert.ToString(loc.GiaTu, CultureInfo.InvariantCulture);
        txt_gia_den.Text = Convert.ToString(loc.GiaDen, CultureInfo.InvariantCulture);
        string danhMuc = Convert.ToString(loc.DanhMucId, CultureInfo.InvariantCulture);
        if (ddl_danh_muc.Items.FindByValue(danhMuc) != null)
            ddl_danh_muc.SelectedValue = danhMuc;
        ddl_sap_xep.SelectedValue = loc.SapXep;

        DataSet duLieu = dao.DanhSach(loc);
        DataRow ketQua = duLieu.Tables[0].Rows[0];
        int tong = Convert.ToInt32(ketQua["Tong"]);
        int trang = Convert.ToInt32(ketQua["Trang"]);
        int soTrang = Convert.ToInt32(ketQua["SoTrang"]);
        lit_tong.Text = tong + " gói";
        pnl_trong.Visible = tong == 0;
        rpt_goi.DataSource = duLieu.Tables[1];
        rpt_goi.DataBind();

        pnl_phan_trang.Visible = soTrang > 1;
        lit_phan_trang.Text = "Trang " + trang + " / " + soTrang;
        lnk_truoc.Visible = trang > 1;
        lnk_truoc.NavigateUrl = loc.DiaChi(trang - 1);
        lnk_sau.Visible = trang < soTrang;
        lnk_sau.NavigateUrl = loc.DiaChi(trang + 1);
    }
}
