using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;

public partial class QuanTriDonTao : TrangQuanTriDon
{
    private readonly DAO_GIO_COMMISSION daoGio = new DAO_GIO_COMMISSION();
    private readonly DAO_DON_COMMISSION daoDon = new DAO_DON_COMMISSION();
    private Dictionary<int, int> tuyChonVuaNhap = new Dictionary<int, int>();
    private BanDatDon Ban { get { return ViewState["BanDatDon"] as BanDatDon; } }
    private int GoiDangChon { get { return (int?)ViewState["GoiDangChon"] ?? 0; } }

    protected void Page_Load(object sender, EventArgs e)
    {
        Form.Enctype = "multipart/form-data";
        if (!IsPostBack)
        {
            XuLy(lit_loi, () =>
            {
                NapGoi();
                ViewState["BanDatDon"] = new BanDatDon { MaYeuCau = Guid.NewGuid(), Dong = new List<DongGioCommission>() };
                pnl_tao.Visible = true;
            });
        }
    }

    protected override void OnPreRender(EventArgs e)
    {
        if (pnl_tao.Visible && Ban != null && !Response.IsRequestBeingRedirected)
            XuLy(lit_loi, NapBan);
        base.OnPreRender(e);
    }

    protected void TimKhach(object sender, EventArgs e)
    {
        if (!KiemTraBan()) return;
        Ban.TaiKhoanId = 0;
        ViewState.Remove("DinhDanh");
        lit_khach.Text = "";
        string dinhDanh = DinhDanhKhach();
        if (dinhDanh == null)
        {
            BaoLoi(lit_loi, "Nhập email hoặc số điện thoại hợp lệ.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            DataTable bang = Dao.TimKhach(dinhDanh);
            if (bang.Rows.Count != 1)
            {
                BaoLoi(lit_loi, "Không tìm thấy tài khoản khách hàng đang hoạt động.");
                return;
            }
            DataRow khach = bang.Rows[0];
            Ban.TaiKhoanId = (int)khach["Id"];
            ViewState["DinhDanh"] = dinhDanh;
            lit_khach.Text = (string)khach["HoTen"] + " · " + (string)khach["Email"] + " · " + (string)khach["DienThoai"];
        });
    }

    protected void ChonGoi(object sender, EventArgs e)
    {
        if (!KiemTraBan()) return;
        int id;
        if (!DocSo(ddl_goi.SelectedValue, out id))
        {
            BaoLoi(lit_loi, "Chọn một gói còn slot.");
            return;
        }
        ViewState["GoiDangChon"] = id;
    }

    protected void ThemTacPham(object sender, EventArgs e)
    {
        if (!KiemTraBan()) return;
        int id;
        if (!DocSo(ddl_goi.SelectedValue, out id) || id != GoiDangChon)
        {
            BaoLoi(lit_loi, "Bấm Chọn gói trước khi thêm tác phẩm.");
            return;
        }
        if (Ban.Dong.Count >= GioCommission.SoDongToiDa)
        {
            BaoLoi(lit_loi, "Mỗi đơn chứa tối đa 6 tác phẩm.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            GoiTrongGio goi;
            if (!daoGio.GiaHienHanh(new[] { id }).TryGetValue(id, out goi)
                || goi.SlotCon <= Ban.Dong.Count(dong => dong.GoiId == id))
            {
                BaoLoi(lit_loi, "Gói vừa hết slot hoặc đã ngừng nhận.", 409);
                return;
            }
            if (!GioCommission.ThuDocTuyChon(Request.Form, goi.TuyChon, out tuyChonVuaNhap))
            {
                BaoLoi(lit_loi, "Kiểm tra lại số lượng tùy chọn của gói.");
                return;
            }
            Ban.Dong.Add(new DongGioCommission { Ma = Guid.NewGuid(), GoiId = id, TuyChon = tuyChonVuaNhap });
            ViewState.Remove("GoiDangChon");
            ddl_goi.SelectedValue = "";
        });
    }

    protected void XoaTacPham(object sender, RepeaterCommandEventArgs e)
    {
        Guid ma;
        if (e.CommandName == "Xoa" && KiemTraBan() && Guid.TryParse((string)e.CommandArgument, out ma))
            Ban.Dong.RemoveAll(dong => dong.Ma == ma);
    }

    protected int SoLuongVuaNhap(int id)
    {
        int soLuong;
        return tuyChonVuaNhap.TryGetValue(id, out soLuong) ? soLuong : 0;
    }

    protected void Tao(object sender, EventArgs e)
    {
        if (!KiemTraBan()) return;
        string tieuDe = txt_tieu_de.Text.Trim();
        string brief = txt_brief.Text.Trim();
        string lienHe = txt_lien_he.Text.Trim();
        string dinhDanh = DinhDanhKhach();
        DateTime han;
        bool coHan = !string.IsNullOrEmpty(txt_han.Text);
        bool hanHopLe = DateTime.TryParseExact(txt_han.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture,
            DateTimeStyles.None, out han) && han >= HienThiDon.HomNay.AddDays(7);

        if (Ban.TaiKhoanId <= 0 || dinhDanh == null || dinhDanh != ViewState["DinhDanh"] as string)
            BaoLoi(lit_loi, "Tìm và kiểm tra tài khoản khách hàng trước khi tạo đơn.");
        else if (Ban.Dong.Count == 0 || (bool?)ViewState["CoBaoGia"] != true)
            BaoLoi(lit_loi, "Thêm tác phẩm và kiểm tra gói hoặc tùy chọn còn hiệu lực.");
        else if (tieuDe.Length == 0 || tieuDe.Length > 120 || brief.Length < 30 || brief.Length > 4000
            || lienHe.Length > 200 || (coHan && !hanHopLe))
            BaoLoi(lit_loi, "Kiểm tra tiêu đề, mô tả, liên hệ bổ sung và hạn mong muốn.");
        else if (!chk_dong_y.Checked || Ban.DieuKhoanId <= 0)
            BaoLoi(lit_loi, "Cần xác nhận khách đã đồng ý điều khoản đang áp dụng.");
        else
            XuLy(lit_loi, () => Gui(tieuDe, brief, lienHe.Length == 0 ? null : lienHe, coHan ? (DateTime?)han : null));
    }

    private void Gui(string tieuDe, string brief, string lienHe, DateTime? han)
    {
        var anh = new List<AnhThamChieu>();
        try
        {
            string loiAnh;
            if (!XuLyAnhDon.ThuLuu(Request, Server, anh, out loiAnh))
            {
                BaoLoi(lit_loi, loiAnh);
                return;
            }

            bool daTao;
            string ma = daoDon.Tao(Ban.TaiKhoanId, Ban, tieuDe, brief, lienHe, han, true, anh, out daTao, TaiKhoanHienTai.Id);
            if (daTao) anh.Clear();
            ChuyenTrang(HienThiDon.ChiTietQuanTri(ma) + "&tb=da_tao");
        }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 52001:
                case 52002:
                case 52004:
                    BaoLoi(lit_loi, "Giá, tùy chọn hoặc slot vừa thay đổi. Kiểm tra lại tác phẩm trước khi tạo đơn.", 409);
                    break;
                case 52003:
                    chk_dong_y.Checked = false;
                    BaoLoi(lit_loi, "Điều khoản vừa thay đổi. Hãy xác nhận lại với khách.", 409);
                    break;
                case 52005:
                    Ban.TaiKhoanId = 0;
                    lit_khach.Text = "";
                    BaoLoi(lit_loi, "Khách không còn đủ điều kiện đặt commission. Hãy kiểm tra lại tài khoản.", 409);
                    break;
                case 56001:
                case 1205:
                    throw;
                default:
                    if (!ThuTimDonDaTao(anh)) throw;
                    break;
            }
        }
        finally
        {
            foreach (AnhThamChieu tep in anh) XoaTep(tep.DuongDan);
        }
    }

    private bool ThuTimDonDaTao(List<AnhThamChieu> anh)
    {
        DataSet duLieu;
        try { duLieu = daoDon.TimYeuCau(Ban.TaiKhoanId, Ban.MaYeuCau); }
        catch (SqlException) { anh.Clear(); return false; }
        catch (ConfigurationErrorsException) { anh.Clear(); return false; }
        if (duLieu.Tables[0].Rows.Count == 0) return false;
        var tepDaLuu = new HashSet<Guid>(duLieu.Tables[1].Rows.Cast<DataRow>().Select(dong => (Guid)dong["TenTep"]));
        anh.RemoveAll(tep => tepDaLuu.Contains(tep.TenTep));
        ChuyenTrang(HienThiDon.ChiTietQuanTri(duLieu.Tables[0].Rows[0]["Ma"]) + "&tb=da_tao");
        return true;
    }

    private void NapGoi()
    {
        ddl_goi.DataSource = Dao.DuLieuTao();
        ddl_goi.DataTextField = "Ten";
        ddl_goi.DataValueField = "Id";
        ddl_goi.DataBind();
        ddl_goi.Items.Insert(0, new ListItem("Chọn gói", ""));
    }

    private void NapBan()
    {
        var ban = Ban;
        var gia = daoGio.GiaHienHanh(ban.Dong.Select(dong => dong.GoiId).Concat(new[] { GoiDangChon }).Where(id => id > 0));
        var coSlot = GioCommission.CacDongTinhTien(ban.Dong, gia);
        decimal tong = 0;
        bool coBaoGia = ban.Dong.Count > 0;
        var tomTat = ban.Dong.Select(dong =>
        {
            GoiTrongGio goi;
            gia.TryGetValue(dong.GoiId, out goi);
            var cacLuaChon = goi == null ? new TuyChonTrongGio[0]
                : goi.TuyChon.Where(tc => dong.TuyChon.ContainsKey(tc.Id)).ToArray();
            bool tuyChonHopLe = cacLuaChon.Length == dong.TuyChon.Count
                && cacLuaChon.All(tc => dong.TuyChon[tc.Id] <= tc.SoLuongToiDa);
            bool hopLe = coSlot.Contains(dong.Ma) && tuyChonHopLe;
            decimal thanhTien = hopLe ? goi.Gia + cacLuaChon.Sum(tc => tc.GiaThem * dong.TuyChon[tc.Id]) : 0;
            tong += thanhTien;
            coBaoGia &= hopLe;
            return new
            {
                Ma = dong.Ma.ToString("D"),
                Ten = goi == null ? "Gói đã ngừng nhận" : goi.Ten,
                TuyChon = string.Join(", ", cacLuaChon.Select(tc => tc.Ten + " × " + dong.TuyChon[tc.Id])),
                HopLe = hopLe,
                Gia = hopLe ? HienThiGoi.Gia(thanhTien) : "Gói hết slot hoặc có tùy chọn đã thay đổi. Bỏ dòng này để chọn lại."
            };
        }).ToArray();
        rpt_tac_pham.DataSource = tomTat;
        rpt_tac_pham.DataBind();

        GoiTrongGio goiChon;
        pnl_tuy_chon.Visible = gia.TryGetValue(GoiDangChon, out goiChon) && goiChon.SlotCon > 0;
        if (pnl_tuy_chon.Visible)
        {
            lit_goi.Text = goiChon.Ten + " · " + HienThiGoi.Gia(goiChon.Gia);
            rpt_tuy_chon.DataSource = goiChon.TuyChon;
            rpt_tuy_chon.DataBind();
        }
        else if (GoiDangChon > 0 && lit_loi.Text.Length == 0)
        {
            BaoLoi(lit_loi, "Gói vừa hết slot hoặc đã ngừng nhận.", 409);
            NapGoi();
            ViewState.Remove("GoiDangChon");
        }

        DataTable dieuKhoan = new DAO_DIEU_KHOAN().Lay().Tables[0];
        ph_dieu_khoan.Visible = dieuKhoan.Rows.Count > 0;
        int dieuKhoanId = ph_dieu_khoan.Visible ? (int)dieuKhoan.Rows[0]["Id"] : 0;
        if (dieuKhoanId != ban.DieuKhoanId) chk_dong_y.Checked = false;
        if (ph_dieu_khoan.Visible)
        {
            lnk_dieu_khoan.NavigateUrl = HienThiDon.DieuKhoan(dieuKhoanId);
            lnk_dieu_khoan.Text = "Điều khoản · " + Server.HtmlEncode((string)dieuKhoan.Rows[0]["PhienBan"]);
        }
        else if (lit_loi.Text.Length == 0) BaoLoi(lit_loi, "Điều khoản dịch vụ tạm thời chưa sẵn sàng.", 503);

        ban.DieuKhoanId = dieuKhoanId;
        ban.Tong = tong;
        ViewState["BanDatDon"] = ban;
        ViewState["CoBaoGia"] = coBaoGia;
        ph_tam_tinh.Visible = coBaoGia;
        lit_tong.Text = HienThiGoi.Gia(tong);
        lit_coc.Text = HienThiGoi.Gia(Math.Ceiling(tong / 2));
        btn_tao.Enabled = coBaoGia && ph_dieu_khoan.Visible && ban.TaiKhoanId > 0;
    }

    private string DinhDanhKhach()
    {
        return HoSoTaiKhoan.ChuanHoaEmail(txt_khach.Text) ?? HoSoTaiKhoan.ChuanHoaDienThoai(txt_khach.Text);
    }

    private bool KiemTraBan()
    {
        if (!KiemTraPost(lit_loi)) return false;
        if (Ban != null) return true;
        BaoLoi(lit_loi, "Biểu mẫu không còn hiệu lực. Vui lòng tải lại trang.", 409);
        return false;
    }
}
