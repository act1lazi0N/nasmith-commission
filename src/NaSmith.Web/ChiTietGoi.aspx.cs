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

            var tuyChon = new Dictionary<int, int>();
            if (dangThem && ThuThemVaoGio(id, goiHienHanh, out tuyChon))
                return;

            DataSet duLieu = new DAO_GOI_COMMISSION().ChiTiet(id);
            if (duLieu.Tables[0].Rows.Count == 0)
            {
                BaoLoi(dangThem ? 400 : 404, "Gói commission này hiện không còn trong bảng giá.");
                return;
            }

            DataRow goi = duLieu.Tables[0].Rows[0];
            lnk_danh_muc.NavigateUrl = HienThiGoi.DanhMuc(goi["DanhMucId"]);
            lnk_danh_muc.Text = HttpUtility.HtmlEncode(Convert.ToString(goi["TenDanhMuc"]));
            lit_ten.Text = Convert.ToString(goi["Ten"]);
            lit_gia.Text = HienThiGoi.Gia(goiHienHanh.Gia);
            lit_mo_ta.Text = HtmlAnToan.TuMoTa(Convert.ToString(goi["MoTa"]));
            lbl_slot.Text = HienThiGoi.Slot(goiHienHanh.SlotCon);
            if (goiHienHanh.SlotCon > 0) lbl_slot.CssClass += " slot-open";

            var anh = duLieu.Tables[1].DefaultView.Cast<DataRowView>()
                .Where(hang => HienThiGoi.Anh(hang["TenTep"]).Length > 0).ToArray();
            pnl_thieu_anh.Visible = anh.Length == 0;
            rpt_anh.DataSource = anh;
            rpt_anh.DataBind();
            pnl_tuy_chon.Visible = goiHienHanh.TuyChon.Count > 0;
            rpt_tuy_chon.DataSource = goiHienHanh.TuyChon.Select(tc =>
            {
                int soLuong;
                tuyChon.TryGetValue(tc.Id, out soLuong);
                return new { TuyChon = tc, SoLuong = soLuong };
            });
            rpt_tuy_chon.DataBind();
            pnl_them.Visible = goiHienHanh.SlotCon > 0;
            danh_gia.Nap(new DAO_DANH_GIA().CongKhai(id, 6));
        });
    }

    private bool ThuThemVaoGio(int id, GoiTrongGio goi, out Dictionary<int, int> tuyChon)
    {
        bool tuyChonHopLe = GioCommission.ThuDocTuyChon(Request.Form, goi.TuyChon, out tuyChon);
        if (Request.Form["btn_them"] != "1" || !tuyChonHopLe)
        {
            BaoLoiThem("Tùy chọn hoặc số lượng đã gửi không hợp lệ.");
            return false;
        }

        var gio = GioCommission.Lay(Session);
        if (gio.Count >= GioCommission.SoDongToiDa)
        {
            BaoLoiThem("Giỏ chỉ chứa tối đa 6 tác phẩm.");
            return false;
        }
        if (gio.Count(dong => dong.GoiId == id) >= goi.SlotCon)
        {
            BaoLoiThem("Gói commission này không đủ slot cho tác phẩm mới.");
            return false;
        }

        gio.Add(new DongGioCommission { Ma = Guid.NewGuid(), GoiId = id, TenLuu = goi.Ten, TuyChon = tuyChon });
        GioCommission.Luu(Session, gio);
        ChuyenTrang("~/GioCommission.aspx?tb=them");
        return true;
    }

    private void BaoLoiThem(string thongBao)
    {
        Response.StatusCode = 400;
        Response.TrySkipIisCustomErrors = true;
        lit_loi_them.Text = thongBao;
        pnl_loi_them.Visible = true;
    }
}
