using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangQuanTriDon : TrangTaiKhoan
{
    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (TaiKhoanHienTai == null || !XacThucTaiKhoan.LaQuanTri(TaiKhoanHienTai.VaiTro))
            throw new HttpException(403, "Bạn không có quyền quản trị đơn commission.");
    }

    protected bool LaAdmin { get { return TaiKhoanHienTai.VaiTro == "admin"; } }
    protected string Ma { get { return Request.QueryString["ma"]; } }
    protected DAO_QUAN_TRI_DON Dao { get { return new DAO_QUAN_TRI_DON(TaiKhoanHienTai.Id); } }

    protected void XuLy(Literal thongBao, Action thaoTac)
    {
        try { thaoTac(); }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 56001: BaoLoi(thongBao, "Bạn không có quyền thực hiện thao tác này.", 403); break;
                case 56002: BaoLoi(thongBao, "Không tìm thấy đơn hoặc cập nhật tiến độ.", 404); break;
                case 56003: BaoLoi(thongBao, "Đơn vừa thay đổi. Tải lại trang trước khi tiếp tục.", 409); break;
                case 56004: BaoLoi(thongBao, "Trạng thái hiện tại của đơn không cho phép thao tác này.", 409); break;
                case 56005: BaoLoi(thongBao, "Kiểm tra lại số tiền, mã chuyển khoản và các khoản đã xác nhận.", 409); break;
                case 56006: BaoLoi(thongBao, "Cập nhật tiến độ có thông tin không hợp lệ."); break;
                case 1205: BaoLoi(thongBao, "Có thao tác khác đang xử lý. Vui lòng tải lại và thử lại.", 409); break;
                default: BaoLoiHeThong(thongBao, ex); break;
            }
        }
        catch (ConfigurationErrorsException ex) { BaoLoiHeThong(thongBao, ex); }
        catch (IOException ex) { BaoLoiTep(thongBao, ex); }
        catch (UnauthorizedAccessException ex) { BaoLoiTep(thongBao, ex); }
    }

    protected bool KiemTraPost(Literal thongBao)
    {
        if (Request.HttpMethod == "POST") return true;
        BaoLoi(thongBao, "Thao tác yêu cầu POST.", 405);
        return false;
    }

    protected void XoaTep(string duongDan)
    {
        if (duongDan == null) return;
        try { File.Delete(duongDan); }
        catch (IOException ex) { Trace.Warn(GetType().Name, "Chưa dọn được ảnh của đơn.", ex); }
        catch (UnauthorizedAccessException ex) { Trace.Warn(GetType().Name, "Chưa dọn được ảnh của đơn.", ex); }
    }

    protected static bool DocSo(string giaTri, out int so)
    {
        return int.TryParse(giaTri, NumberStyles.None, CultureInfo.InvariantCulture, out so) && so > 0;
    }

    protected static string UrlTienDo(object ma, object id = null)
    {
        return "~/Admin/DonTienDo.aspx?ma=" + Convert.ToString(ma)
            + (id == null ? "" : "&id=" + Convert.ToString(id, CultureInfo.InvariantCulture));
    }

    private void BaoLoiHeThong(Literal thongBao, Exception ex)
    {
        Trace.Warn(GetType().Name, "Không xử lý được dữ liệu đơn commission.", ex);
        BaoLoi(thongBao, "Dữ liệu đơn tạm thời chưa sẵn sàng. Vui lòng thử lại.", 503);
    }

    private void BaoLoiTep(Literal thongBao, Exception ex)
    {
        Trace.Warn(GetType().Name, "Không lưu được ảnh của đơn commission.", ex);
        BaoLoi(thongBao, "Chưa lưu được ảnh. Vui lòng thử lại.", 503);
    }
}
