using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web;

public partial class ChiTietGoi : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        int id;
        if (!int.TryParse(Request.QueryString["id"], NumberStyles.None, CultureInfo.InvariantCulture, out id) || id < 1)
        {
            BaoLoi(400, "Mã gói commission không hợp lệ.");
            return;
        }

        bool dangThem = Request.HttpMethod == "POST";
        DocDuLieu(() =>
        {
            GoiTrongGio goiHienHanh;
            var bangGia = new DAO_GIO_COMMISSION().GiaHienHanh(new[] { id });
            if (!bangGia.TryGetValue(id, out goiHienHanh))
            {
                BaoLoi(dangThem ? 400 : 404, "Gói commission này hiện không còn trong bảng giá.");
                return;
            }

            if (dangThem)
            {
                ThemVaoGio(id, goiHienHanh);
                return;
            }

            DataSet duLieu = new DAO_GOI_COMMISSION().ChiTiet(id);
            if (duLieu.Tables[0].Rows.Count == 0)
            {
                BaoLoi(404, "Gói commission này hiện không còn trong bảng giá.");
                return;
            }

            DataRow goi = duLieu.Tables[0].Rows[0];
            lnk_danh_muc.NavigateUrl = HienThiGoi.DanhMuc(goi["DanhMucId"]);
            lnk_danh_muc.Text = HttpUtility.HtmlEncode(Convert.ToString(goi["TenDanhMuc"]));
            lit_ten.Text = Convert.ToString(goi["Ten"]);
            lit_gia.Text = HienThiGoi.Gia(goiHienHanh.Gia);
            lit_mo_ta.Text = Convert.ToString(goi["MoTa"]);
            lbl_slot.Text = HienThiGoi.Slot(goiHienHanh.SlotCon);
            if (goiHienHanh.SlotCon > 0) lbl_slot.CssClass += " slot-open";

            var anh = duLieu.Tables[1].DefaultView.Cast<DataRowView>()
                .Where(hang => HienThiGoi.Anh(hang["TenTep"]).Length > 0).ToArray();
            pnl_thieu_anh.Visible = anh.Length == 0;
            rpt_anh.DataSource = anh;
            rpt_anh.DataBind();
            pnl_tuy_chon.Visible = goiHienHanh.TuyChon.Count > 0;
            rpt_tuy_chon.DataSource = goiHienHanh.TuyChon;
            rpt_tuy_chon.DataBind();
            pnl_them.Visible = goiHienHanh.SlotCon > 0;
        });
    }

    private void ThemVaoGio(int id, GoiTrongGio goi)
    {
        Dictionary<int, int> tuyChon;
        if (Request.Form["btn_them"] != "1" || !GioCommission.ThuDocTuyChon(Request.Form, goi.TuyChon, out tuyChon))
        {
            BaoLoi(400, "Tùy chọn hoặc số lượng đã gửi không hợp lệ.");
            return;
        }

        var gio = GioCommission.Lay(Session);
        if (gio.Count >= GioCommission.SoDongToiDa)
        {
            BaoLoi(400, "Giỏ chỉ chứa tối đa 6 tác phẩm.");
            return;
        }
        if (gio.Count(dong => dong.GoiId == id) >= goi.SlotCon)
        {
            BaoLoi(400, "Gói commission này không đủ slot cho tác phẩm mới.");
            return;
        }

        gio.Add(new DongGioCommission { Ma = Guid.NewGuid(), GoiId = id, TenLuu = goi.Ten, TuyChon = tuyChon });
        GioCommission.Luu(Session, gio);
        ChuyenTrang("~/GioCommission.aspx?tb=them");
    }
}
