using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangQuanTriCatalog : TrangTaiKhoan
{
    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (TaiKhoanHienTai == null || !XacThucTaiKhoan.LaQuanTri(TaiKhoanHienTai.VaiTro))
            throw new HttpException(403, "Bạn không có quyền truy cập khu vực quản trị.");
    }

    protected bool LaAdmin
    {
        get { return TaiKhoanHienTai.VaiTro == "admin"; }
    }

    protected DAO_QUAN_TRI_CATALOG Dao
    {
        get { return new DAO_QUAN_TRI_CATALOG(TaiKhoanHienTai.Id); }
    }

    protected int? IdTrenUrl()
    {
        string giaTri = Request.QueryString["id"];
        if (giaTri == null) return null;
        int id;
        return int.TryParse(giaTri, NumberStyles.None, CultureInfo.InvariantCulture, out id) && id > 0 ? id : 0;
    }

    protected void DocQuanTri(Literal thongBao, Action thaoTac)
    {
        try { thaoTac(); }
        catch (SqlException ex) { BaoLoiSql(thongBao, ex); }
        catch (ConfigurationErrorsException ex) { BaoLoiHeThong(thongBao, ex); }
    }

    protected void GhiQuanTri(Literal thongBao, Action thaoTac)
    {
        if (Request.HttpMethod != "POST")
            throw new HttpException(405, "Thao tác yêu cầu POST.");
        DocQuanTri(thongBao, thaoTac);
    }

    protected void BaoLoiHeThong(Literal thongBao, Exception ex)
    {
        Trace.Warn(GetType().Name, "Không xử lý được dữ liệu quản trị.", ex);
        BaoLoi(thongBao, "Dữ liệu quản trị tạm thời chưa sẵn sàng. Vui lòng thử lại sau.", 503);
    }

    private void BaoLoiSql(Literal thongBao, SqlException ex)
    {
        switch (ex.Number)
        {
            case 53001: BaoLoi(thongBao, "Bạn không có quyền thực hiện thao tác này.", 403); break;
            case 53002: BaoLoi(thongBao, "Không tìm thấy bản ghi.", 404); break;
            case 53003: BaoLoi(thongBao, "Mã đã được sử dụng.", 409); break;
            case 53004: BaoLoi(thongBao, "Dữ liệu vừa được người khác cập nhật, hãy tải lại.", 409); break;
            case 53006: BaoLoi(thongBao, "Chọn danh mục đang hoạt động."); break;
            case 53007: BaoLoi(thongBao, "Số slot không được nhỏ hơn số slot đang dùng."); break;
            case 53008: BaoLoi(thongBao, "Thông tin danh mục, gói hoặc tùy chọn không hợp lệ."); break;
            case 53009: BaoLoi(thongBao, "Thông tin ảnh portfolio không hợp lệ hoặc vượt quá 6 ảnh."); break;
            case 1205: BaoLoi(thongBao, "Có thao tác khác đang xử lý. Vui lòng thử lại.", 409); break;
            default: BaoLoiHeThong(thongBao, ex); break;
        }
    }

    protected static string TimKiem(TextBox o, int toiDa)
    {
        string tuKhoa = o.Text.Trim();
        return tuKhoa.Length <= toiDa ? tuKhoa : tuKhoa.Substring(0, toiDa);
    }

    protected static bool KiemTraO(Literal loi, bool hopLe, string noiDung)
    {
        loi.Text = hopLe ? "" : noiDung;
        return hopLe;
    }

    protected static string MaHopLe(string ma, string ten, int toiDa)
    {
        if (ma.Length == 0)
        {
            var khongDau = new StringBuilder();
            foreach (char c in ten.ToLowerInvariant().Replace('đ', 'd').Normalize(NormalizationForm.FormD))
                if (CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark) khongDau.Append(c);

            ma = Regex.Replace(khongDau.ToString(), "[^a-z0-9]+", "-").Trim('-');
            if (ma.Length > toiDa) ma = ma.Substring(0, toiDa).TrimEnd('-');
        }
        return ma.Length <= toiDa && Regex.IsMatch(ma, @"\A[a-z0-9-]+\z") ? ma : null;
    }

    protected static string So(object giaTri)
    {
        return Convert.ToString(giaTri, CultureInfo.InvariantCulture);
    }

    protected static void ChuanHoaBang(GridView bang)
    {
        if (bang.HeaderRow != null) bang.HeaderRow.TableSection = TableRowSection.TableHeader;
    }

    protected static string UrlSua(string trang, object id)
    {
        return "~/Admin/" + trang + "Sua.aspx?id=" + So(id);
    }

    protected static void NapDanhMuc(DropDownList danhMuc, object bang, string nhanDau)
    {
        danhMuc.DataSource = bang;
        danhMuc.DataTextField = "Ten";
        danhMuc.DataValueField = "Id";
        danhMuc.DataBind();
        danhMuc.Items.Insert(0, new ListItem(nhanDau, ""));
    }
}
