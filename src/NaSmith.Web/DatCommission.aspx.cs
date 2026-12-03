using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Linq;

public partial class TrangDatCommission : TrangCatalog
{
    private readonly DAO_DON_COMMISSION dao = new DAO_DON_COMMISSION();
    protected BanDatDon Ban { get; private set; }
    protected string TieuDe { get; private set; }
    protected string Brief { get; private set; }
    protected string LienHe { get; private set; }
    protected string Han { get; private set; }
    protected bool DongY { get; private set; }
    protected string NgayToiThieu { get { return HienThiDon.HomNay.AddDays(7).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        var taiKhoan = XacThucTaiKhoan.HienTai(Context);
        if (taiKhoan.VaiTro != "khach")
        {
            BaoLoi(403, "Chỉ tài khoản khách hàng có thể gửi yêu cầu commission.");
            return;
        }

        DocDuLieu(() =>
        {
            if (Request.HttpMethod == "POST")
                Gui(taiKhoan.Id);
            else
                HienThi(taiKhoan.Id);
        });
    }

    private void HienThi(int taiKhoanId)
    {
        var gio = GioCommission.Lay(Session);
        if (gio.Count == 0)
        {
            ChuyenTrang("~/GioCommission.aspx");
            return;
        }

        var gia = new DAO_GIO_COMMISSION().GiaHienHanh(gio.Select(dong => dong.GoiId));
        var tinhTien = GioCommission.CacDongTinhTien(gio, gia);
        if (tinhTien.Count == 0)
        {
            ChuyenTrang("~/GioCommission.aspx?tb=het_slot");
            return;
        }

        DataTable dieuKhoan = new DAO_DIEU_KHOAN().Lay().Tables[0];
        if (dieuKhoan.Rows.Count == 0)
        {
            BaoLoi(503, "Điều khoản dịch vụ tạm thời chưa sẵn sàng. Vui lòng thử lại sau.");
            return;
        }

        var dongDat = gio.Where(dong => tinhTien.Contains(dong.Ma)).ToList();
        var tomTat = dongDat.Select(dong =>
        {
            var goi = gia[dong.GoiId];
            var canhBao = new List<string>();
            decimal phuPhi = GioCommission.CapNhatTuyChon(dong, goi, canhBao);
            return new
            {
                goi.Ten,
                goi.Anh,
                goi.MoTaAnh,
                ThanhTien = goi.Gia + phuPhi,
                CanhBao = string.Join(" ", canhBao),
                TuyChon = goi.TuyChon.Where(tc => dong.TuyChon.ContainsKey(tc.Id))
                    .Select(tc => new { tc.Ten, SoLuong = dong.TuyChon[tc.Id] }).ToArray()
            };
        }).ToArray();
        GioCommission.Luu(Session, gio);

        decimal tong = tomTat.Sum(dong => dong.ThanhTien);
        int dieuKhoanId = (int)dieuKhoan.Rows[0]["Id"];
        string dauGio = BanDatDon.Dau(gio);
        var cu = Session[BanDatDon.Khoa] as BanDatDon;
        bool cungBan = cu != null && cu.TaiKhoanId == taiKhoanId && cu.DieuKhoanId == dieuKhoanId
            && cu.Tong == tong && cu.DauGio == dauGio && BanDatDon.Dau(cu.Dong) == BanDatDon.Dau(dongDat);
        if (!cungBan) DongY = false;

        Ban = cungBan ? cu : new BanDatDon
        {
            MaYeuCau = Guid.NewGuid(),
            TaiKhoanId = taiKhoanId,
            DieuKhoanId = dieuKhoanId,
            Tong = tong,
            DauGio = dauGio,
            Dong = dongDat.Select(dong => new DongGioCommission
            {
                Ma = dong.Ma,
                GoiId = dong.GoiId,
                TuyChon = new Dictionary<int, int>(dong.TuyChon)
            }).ToList()
        };
        Session[BanDatDon.Khoa] = Ban;
        lnk_dieu_khoan.HRef = HienThiDon.DieuKhoan(dieuKhoanId);
        lit_phien_ban.Text = (string)dieuKhoan.Rows[0]["PhienBan"];
        lit_tong.Text = HienThiGoi.Gia(tong);
        lit_coc.Text = HienThiGoi.Gia(Math.Ceiling(tong / 2));
        rpt_tom_tat.DataSource = tomTat;
        rpt_tom_tat.DataBind();
        pnl_dat.Visible = true;
    }

    private void Gui(int taiKhoanId)
    {
        Guid maYeuCau;
        var cu = Session[BanDatDon.Khoa] as BanDatDon;
        if (!Guid.TryParseExact(Request.Form["ma_yeu_cau"], "D", out maYeuCau)
            || cu == null || maYeuCau != cu.MaYeuCau || taiKhoanId != cu.TaiKhoanId)
        {
            if (maYeuCau != Guid.Empty)
            {
                DataTable donCu = dao.TimYeuCau(taiKhoanId, maYeuCau).Tables[0];
                if (donCu.Rows.Count != 0)
                {
                    ChuyenTrang(HienThiDon.ChiTiet(donCu.Rows[0]["Ma"]) + "&tb=da_gui");
                    return;
                }
            }
            ChuyenTrang("~/GioCommission.aspx");
            return;
        }

        if (cu.DauGio != BanDatDon.Dau(GioCommission.Lay(Session)))
        {
            ChuyenTrang("~/GioCommission.aspx?tb=gia_doi");
            return;
        }

        TieuDe = (Request.Form["tieu_de"] ?? "").Trim();
        Brief = (Request.Form["brief"] ?? "").Trim();
        LienHe = (Request.Form["lien_he_them"] ?? "").Trim();
        Han = Request.Form["han_mong_muon"] ?? "";
        DongY = Request.Form["dong_y"] == "1";
        int dieuKhoanId;
        decimal tong;
        if (!int.TryParse(Request.Form["dieu_khoan_id"], NumberStyles.None, CultureInfo.InvariantCulture, out dieuKhoanId)
            || dieuKhoanId != cu.DieuKhoanId)
        {
            DieuKhoanDoi(taiKhoanId);
            return;
        }
        if (!decimal.TryParse(Request.Form["tong_da_xem"], NumberStyles.None, CultureInfo.InvariantCulture, out tong)
            || tong != cu.Tong)
        {
            ChuyenTrang("~/GioCommission.aspx?tb=gia_doi");
            return;
        }

        DateTime han;
        if (TieuDe.Length == 0 || TieuDe.Length > 120) lit_loi_tieu_de.Text = "Nhập tiêu đề từ 1 đến 120 ký tự.";
        if (Brief.Length < 30 || Brief.Length > 4000) lit_loi_brief.Text = "Nhập brief từ 30 đến 4000 ký tự.";
        if (LienHe.Length > 200) lit_loi_lien_he.Text = "Thông tin liên hệ tối đa 200 ký tự.";
        bool hanHopLe = DateTime.TryParseExact(Han, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out han);
        if (Han.Length != 0 && (!hanHopLe || han < HienThiDon.HomNay.AddDays(7)))
            lit_loi_han.Text = "Chọn ngày hợp lệ, cách hôm nay ít nhất 7 ngày.";
        if (!DongY) lit_loi_dong_y.Text = "Bạn cần đọc và đồng ý Điều khoản dịch vụ.";

        if (lit_loi_tieu_de.Text.Length + lit_loi_brief.Text.Length + lit_loi_lien_he.Text.Length
            + lit_loi_han.Text.Length + lit_loi_dong_y.Text.Length > 0)
        {
            HienThiLoi(taiKhoanId, 400);
            return;
        }

        var anh = new List<AnhThamChieu>();
        try
        {
            string loiAnh;
            if (!XuLyAnhDon.ThuLuu(Request, Server, anh, out loiAnh))
            {
                lit_loi_anh.Text = loiAnh;
                HienThiLoi(taiKhoanId, 400);
                return;
            }

            bool daTao;
            string ma = dao.Tao(taiKhoanId, cu, TieuDe, Brief, LienHe.Length == 0 ? null : LienHe,
                hanHopLe ? (DateTime?)han : null, DongY, anh, out daTao);
            if (daTao) anh.Clear(); // Các tệp đã thuộc đơn.
            HoanTat(ma);
        }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 52001: ChuyenTrang("~/GioCommission.aspx?tb=het_slot"); break;
                case 52002:
                case 52004: ChuyenTrang("~/GioCommission.aspx?tb=gia_doi"); break;
                case 52003: DieuKhoanDoi(taiKhoanId); break;
                case 52005: BaoLoi(403, "Tài khoản này không thể gửi yêu cầu commission."); break;
                default:
                    // Kiểm tra lại khi mất kết nối hoặc không nhận được kết quả COMMIT.
                    if (!ThuKhoiPhuc(taiKhoanId, cu.MaYeuCau, anh)) throw;
                    break;
            }
        }
        catch (IOException)
        {
            lit_loi_anh.Text = "Chưa lưu được ảnh tham chiếu. Vui lòng thử lại.";
            HienThiLoi(taiKhoanId, 503);
        }
        catch (UnauthorizedAccessException)
        {
            lit_loi_anh.Text = "Chưa lưu được ảnh tham chiếu. Vui lòng thử lại.";
            HienThiLoi(taiKhoanId, 503);
        }
        finally
        {
            foreach (AnhThamChieu muc in anh)
            {
                try { File.Delete(muc.DuongDan); }
                catch (IOException ex) { Trace.Warn("DatCommission", "Chưa dọn được ảnh tham chiếu.", ex); }
                catch (UnauthorizedAccessException ex) { Trace.Warn("DatCommission", "Chưa dọn được ảnh tham chiếu.", ex); }
            }
        }
    }

    private bool ThuKhoiPhuc(int taiKhoanId, Guid maYeuCau, List<AnhThamChieu> anh)
    {
        DataSet daLuu;
        try { daLuu = dao.TimYeuCau(taiKhoanId, maYeuCau); }
        catch (SqlException) { anh.Clear(); return false; }
        catch (ConfigurationErrorsException) { anh.Clear(); return false; }

        if (daLuu.Tables[0].Rows.Count == 0) return false;
        var tenTep = new HashSet<Guid>(daLuu.Tables[1].Rows.Cast<DataRow>().Select(hang => (Guid)hang["TenTep"]));
        anh.RemoveAll(muc => tenTep.Contains(muc.TenTep));
        HoanTat((string)daLuu.Tables[0].Rows[0]["Ma"]);
        return true;
    }

    private void HoanTat(string ma)
    {
        GioCommission.Luu(Session, new List<DongGioCommission>());
        Session.Remove(BanDatDon.Khoa);
        ChuyenTrang(HienThiDon.ChiTiet(ma) + "&tb=da_gui");
    }

    private void DieuKhoanDoi(int taiKhoanId)
    {
        DongY = false;
        lit_loi_dong_y.Text = "Điều khoản vừa cập nhật. Hãy đọc và đồng ý phiên bản đang áp dụng.";
        HienThiLoi(taiKhoanId, 409);
    }

    private void HienThiLoi(int taiKhoanId, int ma)
    {
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        pnl_loi_gui.Visible = true;
        HienThi(taiKhoanId);
    }
}
