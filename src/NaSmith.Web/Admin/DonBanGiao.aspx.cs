using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;

public partial class QuanTriDonBanGiao : TrangQuanTriDon
{
    private readonly DAO_BAN_GIAO banGiao = new DAO_BAN_GIAO();

    protected void Page_Load(object sender, EventArgs e)
    {
        Form.Enctype = "multipart/form-data";
        string go = Request.Form["go_file"];
        if (Request.HttpMethod != "POST" || go == null || !KiemTraDon()) return;
        int id;
        if (!DocSo(go, out id))
        {
            BaoLoi(lit_loi, "Mã file không hợp lệ.");
            return;
        }
        XuLy(lit_loi, () =>
        {
            DataRow tep = banGiao.Go(TaiKhoanHienTai.Id, Ma, id);
            XoaTep(XuLyAnhDon.DuongDanBanGiao(Server, (Guid)tep["TenTep"], (string)tep["LoaiNoiDung"]));
            KetThuc("go");
        });
    }

    protected override void OnPreRender(EventArgs e)
    {
        ph_ban_giao.Visible = false;
        if (!Response.IsRequestBeingRedirected)
        {
            if (!HienThiDon.MaHopLe(Ma)) BaoLoi(lit_loi, "Không tìm thấy đơn commission.", 404);
            else XuLy(lit_loi, Nap);
        }
        base.OnPreRender(e);
    }

    protected void TaiLen(object sender, EventArgs e)
    {
        if (Request.Form["go_file"] != null || !KiemTraDon()) return;
        XuLy(lit_loi, () =>
        {
            var tep = fu_file.PostedFile;
            string loai = null;
            byte[] anh = tep == null ? null : XuLyAnhDon.MaHoaTienDo(tep, out loai);
            if (anh == null)
            {
                BaoLoi(lit_loi, "Chọn ảnh PNG hoặc JPEG hợp lệ, tối đa 5 MB và cạnh dài tối đa 6000 px.");
                return;
            }
            LuuAnh(tep.FileName, loai, anh);
        });
    }

    private void Nap()
    {
        DataSet ketQua = banGiao.DanhSach(TaiKhoanHienTai.Id, Ma, true);
        DataRow don = ketQua.Tables[0].Rows[0];
        if (don.IsNull("DonId"))
        {
            BaoLoi(lit_loi, "Không tìm thấy đơn commission.", 404);
            return;
        }

        lnk_don.NavigateUrl = HienThiDon.ChiTietQuanTri(Ma);
        lnk_don.Text = "← " + Ma;
        string trangThai = (string)don["TrangThai"];
        lit_don.Text = Ma + " · " + HienThiDon.TrangThai(trangThai);
        if (trangThai != "dang_hoan_thien" && trangThai != "cho_thanh_toan" && trangThai != "da_giao")
        {
            BaoLoi(lit_loi, "Đơn chưa đến bước bàn giao.", 409);
            return;
        }
        ViewState["MaDon"] = Ma;
        ph_ban_giao.Visible = true;
        bool moTai = (bool)don["DuTien"] && (trangThai == "cho_thanh_toan" || trangThai == "da_giao");
        lit_thanh_toan.Text = moTai ? "Chủ đơn có thể tải file." : "File đang được giữ riêng cho đơn.";
        rpt_file.DataSource = ketQua.Tables[1];
        rpt_file.DataBind();
        ph_trong.Visible = ketQua.Tables[1].Rows.Count == 0;
        btn_tai.Enabled = ketQua.Tables[1].Rows.Count < 6;
        if (Request.QueryString["tb"] == "tai") lit_ket_qua.Text = "Đã tải file bàn giao.";
        if (Request.QueryString["tb"] == "go") lit_ket_qua.Text = "Đã gỡ file bàn giao.";
    }

    private bool KiemTraDon()
    {
        if (!KiemTraPost(lit_loi)) return false;
        if (HienThiDon.MaHopLe(Ma) && Ma == ViewState["MaDon"] as string) return true;
        BaoLoi(lit_loi, "Biểu mẫu không khớp với đơn. Vui lòng tải lại trang.", 409);
        return false;
    }

    private void LuuAnh(string ten, string loai, byte[] anh)
    {
        ten = ten.Replace('\\', '/');
        ten = ten.Substring(ten.LastIndexOf('/') + 1);
        int dauCham = ten.LastIndexOf('.');
        if (dauCham > 0) ten = ten.Substring(0, dauCham);
        ten = new string(ten.Where(c => char.IsLetterOrDigit(c) || c == ' ' || c == '-' || c == '_').Take(120).ToArray()).Trim();
        ten = (ten.Length == 0 ? "NaSmith" : ten) + XuLyAnhDon.DuoiAnh(loai);

        Guid maTep = Guid.NewGuid();
        string duongDan = XuLyAnhDon.DuongDanBanGiao(Server, maTep, loai);
        Directory.CreateDirectory(Path.GetDirectoryName(duongDan));
        bool donTep = false;
        try
        {
            using (var file = new FileStream(duongDan, FileMode.CreateNew, FileAccess.Write))
            {
                donTep = true;
                file.Write(anh, 0, anh.Length);
            }
            banGiao.Them(TaiKhoanHienTai.Id, Ma, maTep, ten, loai, anh.Length);
            donTep = false;
            KetThuc("tai");
        }
        catch (SqlException ex)
        {
            // Khi mất phản hồi sau COMMIT, giữ file để không làm hỏng liên kết đã lưu.
            if (ex.Number != 1205 && (ex.Number < 56001 || ex.Number > 56004)) donTep = false;
            throw;
        }
        finally
        {
            if (donTep) XoaTep(duongDan);
        }
    }

    private void KetThuc(string tb)
    {
        ChuyenTrang("~/Admin/DonBanGiao.aspx?ma=" + Ma + "&tb=" + tb);
    }
}
