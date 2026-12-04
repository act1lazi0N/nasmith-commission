using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;

public partial class TrangChiTietDon : TrangCatalog
{
    private readonly DAO_DON_COMMISSION dao = new DAO_DON_COMMISSION();
    private readonly DAO_BAN_GIAO banGiao = new DAO_BAN_GIAO();
    protected string Ma { get; private set; }
    protected int PhienBan { get; private set; }

    protected void Page_Load(object sender, EventArgs e)
    {
        Ma = Request.QueryString["ma"];
        if (!HienThiDon.MaHopLe(Ma))
        {
            KhongTimThay();
            return;
        }

        DocDuLieu(() =>
        {
            int taiKhoanId = XacThucTaiKhoan.HienTai(Context).Id;
            if (Request.HttpMethod == "POST")
            {
                string thaoTac = Request.Form["phan_hoi"];
                if (thaoTac == null) Huy(taiKhoanId);
                else PhanHoi(taiKhoanId, thaoTac);
            }
            else
                HienThi(taiKhoanId);
        });
    }

    private void PhanHoi(int taiKhoanId, string thaoTac)
    {
        int phienBan;
        string ghiChu = (Request.Form["ghi_chu_phac_thao"] ?? "").Trim();
        bool duyet = thaoTac == "duyet";
        if ((!duyet && thaoTac != "sua") || ghiChu.Length > 500 || (!duyet && ghiChu.Length == 0)
            || !int.TryParse(Request.Form["phien_ban"], NumberStyles.None, CultureInfo.InvariantCulture, out phienBan))
        {
            BaoPhanHoi(taiKhoanId, 400, "Nhập yêu cầu sửa từ 1 đến 500 ký tự.");
            return;
        }
        try
        {
            banGiao.PhanHoi(taiKhoanId, Ma, phienBan, duyet, ghiChu);
            ChuyenTrang(HienThiDon.ChiTiet(Ma) + (duyet ? "&tb=da_duyet_phac_thao" : "&tb=da_yeu_cau_sua"));
        }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 56002: KhongTimThay(); break;
                case 56003: BaoPhanHoi(taiKhoanId, 409, "Đơn vừa thay đổi. Hãy xem phác thảo và trạng thái mới."); break;
                case 56004: BaoPhanHoi(taiKhoanId, 409, "Phản hồi chưa hợp lệ hoặc đơn đã hết lượt sửa."); break;
                default: throw;
            }
        }
    }

    private void BaoPhanHoi(int taiKhoanId, int ma, string noiDung)
    {
        HienThi(taiKhoanId);
        if (!pnl_don.Visible) return;
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        pnl_thong_bao.Visible = true;
        pnl_thong_bao.CssClass = "flash flash-error";
        lit_thong_bao.Text = noiDung;
    }

    private void Huy(int taiKhoanId)
    {
        int phienBan;
        if (Request.Form["btn_huy"] != "1"
            || !int.TryParse(Request.Form["phien_ban"], NumberStyles.None, CultureInfo.InvariantCulture, out phienBan))
        {
            BaoLoi(400, "Thao tác hủy đơn không hợp lệ.");
            return;
        }

        try
        {
            dao.KhachHuy(taiKhoanId, Ma, phienBan);
            ChuyenTrang(HienThiDon.ChiTiet(Ma) + "&tb=da_huy");
        }
        catch (SqlException ex)
        {
            if (ex.Number == 52005) { KhongTimThay(); return; }
            if (ex.Number != 52006) throw;

            Response.StatusCode = 409;
            Response.TrySkipIisCustomErrors = true;
            HienThi(taiKhoanId);
            pnl_thong_bao.Visible = true;
            pnl_thong_bao.CssClass = "flash flash-error";
            lit_thong_bao.Text = "Đơn đã thay đổi hoặc không thể hủy ở trạng thái hiện tại.";
        }
    }

    private void HienThi(int taiKhoanId)
    {
        DataSet ketQua = dao.ChiTietCuaToi(taiKhoanId, Ma);
        if (ketQua.Tables.Count == 0 || ketQua.Tables[0].Rows.Count == 0)
        {
            KhongTimThay();
            return;
        }

        DataRow don = ketQua.Tables[0].Rows[0];
        string trangThai = (string)don["TrangThai"];
        lnk_danh_gia.Visible = trangThai == "da_giao";
        lnk_danh_gia.NavigateUrl = HienThiDanhGia.UrlKhach(Ma);
        PhienBan = (int)don["PhienBan"];
        lit_tieu_de.Text = (string)don["TieuDe"];
        lit_ngay_tao.Text = HienThiDon.NgayGio(don["NgayTao"]);
        lit_brief.Text = (string)don["Brief"];
        pnl_han.Visible = !don.IsNull("HanMongMuon");
        if (pnl_han.Visible) lit_han.Text = HienThiDon.Ngay(don["HanMongMuon"]);
        pnl_lien_he.Visible = !don.IsNull("LienHeThem");
        lit_lien_he.Text = don["LienHeThem"] as string;
        lit_luot_sua.Text = Convert.ToString(don["SoLuotSuaCon"], CultureInfo.InvariantCulture);
        lit_phien_ban.Text = (string)don["PhienBanDieuKhoan"];
        lnk_dieu_khoan.HRef = HienThiDon.DieuKhoan(don["DieuKhoanId"]);
        pnl_huy.Visible = (bool)don["CoTheHuy"];

        if (Request.QueryString["tb"] == "da_gui") lit_thong_bao.Text = "Đã gửi yêu cầu commission.";
        if (Request.QueryString["tb"] == "da_huy" && trangThai == "da_huy") lit_thong_bao.Text = "Đã hủy đơn và trả lại slot.";
        if (Request.QueryString["tb"] == "da_duyet_phac_thao") lit_thong_bao.Text = "Đã duyệt phác thảo.";
        if (Request.QueryString["tb"] == "da_yeu_cau_sua") lit_thong_bao.Text = "Đã gửi yêu cầu sửa phác thảo.";
        pnl_thong_bao.Visible = lit_thong_bao.Text.Length > 0;

        var lichSu = ketQua.Tables[4].Rows.Cast<DataRow>().GroupBy(hang => (string)hang["TrangThaiMoi"])
            .ToDictionary(nhom => nhom.Key, nhom => (DateTime)nhom.Last()["ThoiDiem"]);
        pnl_ket_thuc.Visible = trangThai == "tu_choi" || trangThai == "da_huy";
        if (pnl_ket_thuc.Visible)
        {
            DateTime thoiDiem;
            lit_ket_thuc.Text = HienThiDon.TrangThai(trangThai);
            lit_ngay_ket_thuc.Text = HienThiDon.NgayGio(lichSu.TryGetValue(trangThai, out thoiDiem) ? thoiDiem : don["NgayCapNhat"]);
        }
        rpt_buoc.DataSource = HienThiDon.CacBuoc(trangThai, lichSu);
        rpt_buoc.DataBind();
        var phanHoi = ketQua.Tables[4].DefaultView.Cast<DataRowView>().Where(hang => (bool)hang["CuaKhach"]
            && (hang["TrangThaiCu"] as string) == "cho_duyet_phac_thao").Reverse().ToArray();
        ph_lich_su_phac_thao.Visible = phanHoi.Length > 0;
        rpt_phan_hoi.DataSource = phanHoi;
        rpt_phan_hoi.DataBind();
        ph_duyet_phac_thao.Visible = trangThai == "cho_duyet_phac_thao";
        ph_yeu_cau_sua.Visible = ph_nut_sua.Visible = (int)don["SoLuotSuaCon"] > 0;

        pnl_chua_tien_do.Visible = ketQua.Tables[5].Rows.Count == 0;
        rpt_tien_do.Visible = !pnl_chua_tien_do.Visible;
        rpt_tien_do.DataSource = ketQua.Tables[5];
        rpt_tien_do.DataBind();

        var tuyChon = ketQua.Tables[2].Rows.Cast<DataRow>().ToLookup(hang => (int)hang["ChiTietId"]);
        rpt_tac_pham.DataSource = ketQua.Tables[1].Rows.Cast<DataRow>().Select(hang => new
        {
            TenGoi = hang["TenGoi"], TenDanhMuc = hang["TenDanhMuc"], GiaGoi = hang["GiaGoi"],
            ThanhTien = hang["ThanhTien"], TuyChon = tuyChon[(int)hang["Id"]].Select(tc => new
            {
                TenTuyChon = tc["TenTuyChon"], GiaThem = tc["GiaThem"], SoLuong = tc["SoLuong"]
            })
        });
        rpt_tac_pham.DataBind();
        rpt_anh.DataSource = ketQua.Tables[3];
        rpt_anh.DataBind();

        HienThiThanhToan(don, trangThai);
        if (trangThai == "cho_thanh_toan" || trangThai == "da_giao")
        {
            DataSet duLieu = banGiao.DanhSach(taiKhoanId, Ma, false);
            ph_ban_giao.Visible = true;
            ph_file_cho.Visible = duLieu.Tables[1].Rows.Count == 0;
            lit_file_cho.Text = Equals(duLieu.Tables[0].Rows[0]["DuTien"], true)
                ? "Chưa có file bàn giao." : "File sẽ mở tải khi đơn được thanh toán đủ.";
            rpt_file.DataSource = duLieu.Tables[1];
            rpt_file.DataBind();
        }
        pnl_don.Visible = true;
    }

    private void HienThiThanhToan(DataRow don, string trangThai)
    {
        decimal conLai = Math.Max(0, (decimal)don["TongTien"] - (decimal)don["DaThanhToan"]);
        lit_tong.Text = HienThiGoi.Gia(don["TongTien"]);
        lit_coc.Text = HienThiGoi.Gia(don["TienCoc"]);
        lit_da_tra.Text = HienThiGoi.Gia(don["DaThanhToan"]);
        lit_con_lai.Text = HienThiGoi.Gia(conLai);
        bool coc = trangThai == "cho_dat_coc";
        decimal canChuyen = coc ? (decimal)don["TienCoc"] : conLai;
        pnl_chuyen_khoan.Visible = (coc || trangThai == "cho_thanh_toan") && canChuyen > 0;
        if (!pnl_chuyen_khoan.Visible) return;

        lit_tien_chuyen.Text = HienThiGoi.Gia(canChuyen);
        lit_noi_dung_ck.Text = Ma + (coc ? " COC" : " CONLAI");
        lit_ngan_hang.Text = ConfigurationManager.AppSettings["NaSmith.NganHang"];
        lit_so_tai_khoan.Text = ConfigurationManager.AppSettings["NaSmith.SoTaiKhoan"];
        lit_chu_tai_khoan.Text = ConfigurationManager.AppSettings["NaSmith.ChuTaiKhoan"];
        pnl_ngan_hang_demo.Visible = ConfigurationManager.AppSettings["NaSmith.NganHangDemo"] == "true";
    }

    private void KhongTimThay()
    {
        BaoLoi(404, "Không tìm thấy đơn commission.");
    }
}
