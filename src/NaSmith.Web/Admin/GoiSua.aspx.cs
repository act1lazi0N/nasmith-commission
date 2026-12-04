using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web;

public partial class QuanTriGoiSua : TrangQuanTriCatalog
{
    private const int SoAnhToiDa = 6;
    private bool moTaQuaDai;
    protected readonly List<TuyChonNhap> TuyChon = new List<TuyChonNhap>();
    protected readonly List<AnhNhap> AnhHienCo = new List<AnhNhap>();
    protected readonly List<AnhNhap> AnhMoi = new List<AnhNhap>();
    protected bool MoTaiAnh;

    private int[] IdTuyChon { get { return (int[])ViewState["IdTuyChon"] ?? new int[0]; } }
    private string[] MaTuyChon { get { return (string[])ViewState["MaTuyChon"] ?? new string[0]; } }
    private decimal[] GiaTuyChon { get { return (decimal[])ViewState["GiaTuyChon"] ?? new decimal[0]; } }
    private int[] IdAnh { get { return (int[])ViewState["IdAnh"] ?? new int[0]; } }
    private string[] TenTepAnh { get { return (string[])ViewState["TenTepAnh"] ?? new string[0]; } }

    protected void Page_Init(object sender, EventArgs e)
    {
        TrinhSoanThao.BatCheDoSoanThao(ftb_mota);
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        Form.Enctype = "multipart/form-data";
        if (!LaAdmin) txt_gia.Attributes["readonly"] = "readonly";
        int? id = IdTrenUrl();
        lit_tieu_de.Text = id.HasValue ? "Sửa gói commission" : "Thêm gói commission";
        if (!id.HasValue && !LaAdmin)
        {
            ph_sua.Visible = false;
            BaoLoi(lit_loi, "Chỉ quản trị viên được thêm gói commission.", 403);
            return;
        }

        if (IsPostBack)
        {
            string moTa = ftb_mota.Text ?? "";
            moTaQuaDai = moTa.Length > HtmlAnToan.GioiHanDauVao;
            ftb_mota.Text = HtmlAnToan.Loc(moTa);
            DocBieuMau();
            return;
        }

        ph_sua.Visible = false;
        DocQuanTri(lit_loi, () =>
        {
            NapDanhMuc(ddl_danh_muc, Dao.DanhMuc(hoatDong: true), "Chọn danh mục");
            if (id.HasValue && (id.Value == 0 || !NapGoi(id.Value)))
            {
                BaoLoi(lit_loi, "Không tìm thấy gói commission.", 404);
                return;
            }

            for (int i = 0; i < SoAnhToiDa; i++)
                AnhMoi.Add(new AnhNhap { ThuTu = So(AnhHienCo.Count + i + 1) });
            ph_sua.Visible = true;
        });
    }

    protected void Luu(object sender, EventArgs e)
    {
        if (!ph_sua.Visible) return;
        GhiQuanTri(lit_loi, () =>
        {
            int? id = ViewState["Id"] as int?;
            if (IdTrenUrl() != id)
            {
                BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
                return;
            }

            decimal gia;
            bool giaHopLe = ThuDocGia(txt_gia.Text, out gia);
            if (!LaAdmin && (!giaHopLe || gia != (decimal)ViewState["Gia"] || StaffDaSuaGiaThem()))
            {
                BaoLoi(lit_loi, "Chỉ quản trị viên được thay đổi giá.", 403);
                return;
            }

            var goi = new GoiQuanTri
            {
                Ten = txt_ten.Text.Trim(),
                TomTat = txt_tom_tat.Text.Trim(),
                MoTa = ftb_mota.Text,
                Gia = gia,
                NoiBat = chk_noi_bat.Checked,
                HoatDong = chk_hoat_dong.Checked
            };
            goi.Ma = MaHopLe(txt_ma.Text.Trim(), goi.Ten, 60);
            bool hopLe = KiemTraO(loi_ten, goi.Ten.Length > 0 && goi.Ten.Length <= 120, "Nhập tên gói tối đa 120 ký tự.");
            hopLe &= KiemTraO(loi_ma, goi.Ma != null, "Nhập mã tối đa 60 ký tự, chỉ dùng a–z, 0–9 và dấu gạch ngang.");
            hopLe &= KiemTraO(loi_tom_tat, goi.TomTat.Length <= 240, "Tóm tắt tối đa 240 ký tự.");
            bool coMoTa = HtmlAnToan.VanBanThuan(goi.MoTa).Any(c => !char.IsWhiteSpace(c) && char.GetUnicodeCategory(c) != UnicodeCategory.Format);
            hopLe &= KiemTraO(loi_mo_ta, coMoTa && !moTaQuaDai && goi.MoTa.Length <= 4000,
                coMoTa || moTaQuaDai ? "Mô tả tối đa 4000 ký tự sau khi lọc." : "Nhập mô tả");
            hopLe &= KiemTraO(loi_gia, giaHopLe, "Nhập giá nguyên từ 0 đến 1.000.000.000.000 đồng.");
            hopLe &= KiemTraO(loi_slot, ThuDocSo(txt_slot.Text, out goi.SoSlot) && goi.SoSlot >= 0, "Nhập tổng số slot không âm.");
            bool coDanhMuc = ThuDocSo(ddl_danh_muc.SelectedValue, out goi.DanhMucId) && goi.DanhMucId > 0;
            DataRow danhMuc = coDanhMuc ? Dao.LayDanhMuc(goi.DanhMucId) : null;
            hopLe &= KiemTraO(loi_danh_muc, danhMuc != null && (bool)danhMuc["HoatDong"], "Chọn danh mục đang hoạt động.");

            DataTable tuyChon = BangTuyChon();
            hopLe &= tuyChon != null;
            if (!hopLe)
            {
                BaoLoi(lit_loi, "Kiểm tra các ô được đánh dấu.");
                return;
            }
            var tepMoi = new Dictionary<string, byte[]>();
            DataTable anh = BangAnh(tepMoi);
            if (anh == null)
            {
                BaoLoi(lit_loi, "Kiểm tra thông tin ảnh portfolio.");
                return;
            }
            LuuVaChuyenTrang(id, goi, tuyChon, anh, tepMoi);
        });
    }

    private bool NapGoi(int id)
    {
        DataSet duLieu = Dao.LayGoi(id);
        if (duLieu.Tables[0].Rows.Count == 0) return false;

        DataRow goi = duLieu.Tables[0].Rows[0];
        ViewState["Id"] = id;
        ViewState["PhienBan"] = goi["PhienBan"];
        ViewState["Gia"] = goi["Gia"];
        string danhMuc = So(goi["DanhMucId"]);
        if (ddl_danh_muc.Items.FindByValue(danhMuc) != null) ddl_danh_muc.SelectedValue = danhMuc;
        txt_ten.Text = (string)goi["Ten"];
        txt_ma.Text = (string)goi["Ma"];
        txt_tom_tat.Text = (string)goi["TomTat"];
        ftb_mota.Text = HtmlAnToan.TuMoTa((string)goi["MoTa"]);
        txt_gia.Text = So(goi["Gia"]);
        txt_slot.Text = So(goi["SoSlot"]);
        txt_slot_dung.Text = So(goi["SoSlotDangDung"]);
        chk_noi_bat.Checked = (bool)goi["NoiBat"];
        chk_hoat_dong.Checked = (bool)goi["HoatDong"];

        DataRow[] tuyChon = duLieu.Tables[1].Rows.Cast<DataRow>().ToArray();
        ViewState["IdTuyChon"] = tuyChon.Select(t => (int)t["Id"]).ToArray();
        ViewState["MaTuyChon"] = tuyChon.Select(t => (string)t["Ma"]).ToArray();
        ViewState["GiaTuyChon"] = tuyChon.Select(t => (decimal)t["GiaThem"]).ToArray();
        TuyChon.AddRange(tuyChon.Select(t => new TuyChonNhap
        {
            Ten = (string)t["Ten"], Gia = So(t["GiaThem"]), SoLuong = So(t["SoLuongToiDa"]),
            ThuTu = So(t["ThuTu"]), HoatDong = (bool)t["HoatDong"]
        }));

        DataRow[] anh = duLieu.Tables[2].Rows.Cast<DataRow>().ToArray();
        ViewState["IdAnh"] = anh.Select(a => (int)a["Id"]).ToArray();
        ViewState["TenTepAnh"] = anh.Select(a => (string)a["TenTep"]).ToArray();
        AnhHienCo.AddRange(anh.Select(a => new AnhNhap
        {
            TenTep = (string)a["TenTep"], MoTa = (string)a["MoTaAnh"], TacGia = Convert.ToString(a["TacGia"]),
            ThuTu = So(a["ThuTu"])
        }));
        return true;
    }

    private bool tuyChonDayDu = true;

    private void DocBieuMau()
    {
        string[] ten = Request.Form.GetValues("tc_ten") ?? new string[0];
        string[] gia = Request.Form.GetValues("tc_gia") ?? new string[0];
        string[] luong = Request.Form.GetValues("tc_luong") ?? new string[0];
        string[] thuTu = Request.Form.GetValues("tc_thutu") ?? new string[0];
        string[] ban = Request.Form.GetValues("tc_ban") ?? new string[0];
        tuyChonDayDu = ten.Length >= IdTuyChon.Length && ten.Length == gia.Length
            && ten.Length == luong.Length && ten.Length == thuTu.Length && ten.Length == ban.Length;
        if (tuyChonDayDu)
        {
            for (int i = 0; i < ten.Length; i++)
                TuyChon.Add(new TuyChonNhap
                {
                    Ten = ten[i].Trim(), Gia = gia[i].Trim(), SoLuong = luong[i].Trim(),
                    ThuTu = thuTu[i].Trim(), HoatDong = ban[i] == "1"
                });
        }

        for (int i = 0; i < IdAnh.Length; i++)
            AnhHienCo.Add(new AnhNhap
            {
                TenTep = TenTepAnh[i], MoTa = DocO("anh_mota_", i), TacGia = DocO("anh_tacgia_", i),
                ThuTu = DocO("anh_thutu_", i), Go = DocO("anh_go_", i) == "1"
            });
        for (int i = 0; i < SoAnhToiDa; i++)
            AnhMoi.Add(new AnhNhap
            {
                Tep = Request.Files["tep_" + So(i)], MoTa = DocO("moi_mota_", i),
                TacGia = DocO("moi_tacgia_", i), ThuTu = DocO("moi_thutu_", i)
            });
        MoTaiAnh = AnhMoi.Any(a => a.CoTep || a.MoTa.Length > 0 || a.TacGia.Length > 0);
    }

    private string DocO(string ten, int i)
    {
        return (Request.Form[ten + So(i)] ?? "").Trim();
    }

    private bool StaffDaSuaGiaThem()
    {
        for (int i = 0; i < TuyChon.Count; i++)
        {
            decimal gia;
            if (!ThuDocGia(TuyChon[i].Gia, out gia) || gia != (i < GiaTuyChon.Length ? GiaTuyChon[i] : 0))
                return true;
        }
        return false;
    }

    private DataTable BangTuyChon()
    {
        var bang = new DataTable();
        bang.Columns.Add("Id", typeof(int));
        bang.Columns.Add("Ma", typeof(string));
        bang.Columns.Add("Ten", typeof(string));
        bang.Columns.Add("GiaThem", typeof(decimal));
        bang.Columns.Add("SoLuongToiDa", typeof(int));
        bang.Columns.Add("ThuTu", typeof(int));
        bang.Columns.Add("HoatDong", typeof(bool));
        if (!KiemTraO(loi_tuy_chon, tuyChonDayDu, "Biểu mẫu tùy chọn không hợp lệ. Vui lòng tải lại trang.")) return null;

        for (int i = 0; i < TuyChon.Count; i++)
        {
            TuyChonNhap t = TuyChon[i];
            bool daCo = i < IdTuyChon.Length;
            if (!daCo && t.Ten.Length == 0 && t.Gia == "0" && t.SoLuong == "1" && t.ThuTu == "0") continue;

            decimal gia;
            int soLuong, thuTu;
            if (t.Ten.Length == 0 || t.Ten.Length > 120 || !ThuDocGia(t.Gia, out gia)
                || !ThuDocSo(t.SoLuong, out soLuong) || soLuong < 1 || soLuong > 5
                || !ThuDocSo(t.ThuTu, out thuTu))
            {
                loi_tuy_chon.Text = "Dòng tùy chọn " + So(i + 1) + " cần tên, giá hợp lệ, số lượng từ 1 đến 5 và thứ tự nguyên.";
                return null;
            }
            bang.Rows.Add(daCo ? (object)IdTuyChon[i] : DBNull.Value,
                daCo ? MaTuyChon[i] : "tc-" + Guid.NewGuid().ToString("N"), t.Ten, gia, soLuong, thuTu, t.HoatDong);
        }
        return bang;
    }

    private DataTable BangAnh(Dictionary<string, byte[]> tepMoi)
    {
        var bang = new DataTable();
        bang.Columns.Add("Id", typeof(int));
        bang.Columns.Add("TenTep", typeof(string));
        bang.Columns.Add("MoTaAnh", typeof(string));
        bang.Columns.Add("TacGia", typeof(string));
        bang.Columns.Add("ThuTu", typeof(int));
        if (!KiemTraO(loi_anh, AnhHienCo.Count(a => !a.Go) + AnhMoi.Count(a => a.CoTep) <= SoAnhToiDa,
            "Mỗi gói chứa tối đa 6 ảnh portfolio.")) return null;
        if (!KiemTraO(loi_anh, !AnhMoi.Any(a => !a.CoTep && (a.MoTa.Length > 0 || a.TacGia.Length > 0)),
            "Chọn tệp cho từng ảnh mới đã nhập mô tả hoặc tác giả.")) return null;

        for (int i = 0; i < AnhHienCo.Count; i++)
        {
            AnhNhap a = AnhHienCo[i];
            if (!a.Go && !ThemDongAnh(bang, a, IdAnh[i])) return null;
        }
        foreach (AnhNhap a in AnhMoi.Where(anh => anh.CoTep))
        {
            a.TenTep = Guid.NewGuid().ToString("D") + ".jpg";
            if (!ThemDongAnh(bang, a, null)) return null;
            byte[] data = XuLyAnhDon.MaHoaPortfolio(a.Tep);
            if (!KiemTraO(loi_anh, data != null, "Chọn JPEG hoặc PNG hợp lệ, tối đa 5 MB và cạnh dài tối đa 6000 px.")) return null;
            tepMoi.Add(a.TenTep, data);
        }
        return bang;
    }

    private bool ThemDongAnh(DataTable bang, AnhNhap anh, int? id)
    {
        int thuTu;
        bool coThuTu = ThuDocSo(anh.ThuTu, out thuTu);
        if (!KiemTraO(loi_anh, anh.MoTa.Length > 0 && anh.MoTa.Length <= 240 && anh.TacGia.Length <= 120 && coThuTu,
            "Nhập mô tả mỗi ảnh (tối đa 240 ký tự), tác giả tối đa 120 ký tự và thứ tự là số nguyên.")) return false;

        bang.Rows.Add((object)id ?? DBNull.Value, anh.TenTep, anh.MoTa,
            anh.TacGia.Length == 0 ? "NaSmith" : anh.TacGia, thuTu);
        return true;
    }

    private void LuuVaChuyenTrang(int? id, GoiQuanTri goi, DataTable tuyChon, DataTable anh, Dictionary<string, byte[]> tepMoi)
    {
        var daTao = new List<string>();
        try
        {
            foreach (var tep in tepMoi)
            {
                string duongDan = Server.MapPath(HienThiGoi.Anh(tep.Key));
                Directory.CreateDirectory(Path.GetDirectoryName(duongDan));
                using (var luong = new FileStream(duongDan, FileMode.CreateNew, FileAccess.Write))
                {
                    daTao.Add(tep.Key);
                    luong.Write(tep.Value, 0, tep.Value.Length);
                }
            }
        }
        catch (IOException ex)
        {
            DonTep(daTao);
            BaoLoiHeThong(lit_loi, ex);
            return;
        }
        catch (UnauthorizedAccessException ex)
        {
            DonTep(daTao);
            BaoLoiHeThong(lit_loi, ex);
            return;
        }

        DataTable daGo;
        try
        {
            daGo = Dao.LuuGoi(id, ViewState["PhienBan"] as int?, goi, tuyChon, anh);
        }
        catch (SqlException ex)
        {
            // Mất kết nối hoặc timeout có thể xảy ra sau COMMIT. Giữ ảnh trong trường hợp chưa biết kết quả.
            if ((ex.Number >= 53001 && ex.Number <= 53009) || ex.Number == 1205 || ex.Number == 2601 || ex.Number == 2627)
                DonTep(daTao);
            throw;
        }
        catch (System.Configuration.ConfigurationErrorsException)
        {
            DonTep(daTao);
            throw;
        }

        DonTep(daGo.Rows.Cast<DataRow>().Select(a => (string)a["TenTep"]));
        ChuyenTrang("~/Admin/Goi.aspx?tb=luu");
    }

    private void DonTep(IEnumerable<string> tenTep)
    {
        foreach (string ten in tenTep.Where(HienThiGoi.LaAnhTaiLen))
        {
            try { File.Delete(Server.MapPath(HienThiGoi.Anh(ten))); }
            catch (IOException ex) { Trace.Warn("Portfolio", "Chưa dọn được tệp ảnh.", ex); }
            catch (UnauthorizedAccessException ex) { Trace.Warn("Portfolio", "Chưa dọn được tệp ảnh.", ex); }
        }
    }

    private static bool ThuDocGia(string chuoi, out decimal gia)
    {
        return decimal.TryParse(chuoi.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out gia)
            && gia >= 0 && gia <= 1000000000000m;
    }

    private static bool ThuDocSo(string chuoi, out int so)
    {
        return int.TryParse(chuoi, NumberStyles.Integer, CultureInfo.InvariantCulture, out so);
    }

    protected sealed class TuyChonNhap
    {
        public string Ten = "", Gia = "0", SoLuong = "1", ThuTu = "0";
        public bool HoatDong = true;
    }

    protected sealed class AnhNhap
    {
        public string TenTep = "", MoTa = "", TacGia = "", ThuTu = "0";
        public bool Go;
        public HttpPostedFile Tep;
        public bool CoTep { get { return Tep != null && (!string.IsNullOrEmpty(Tep.FileName) || Tep.ContentLength > 0); } }
    }
}
