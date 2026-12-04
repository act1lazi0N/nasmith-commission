using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangQuanTriNoiDung : TrangTaiKhoan
{
    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (TaiKhoanHienTai == null || TaiKhoanHienTai.VaiTro != "admin")
            throw new HttpException(403, "Chỉ quản trị viên có quyền truy cập.");
    }

    protected int? Id
    {
        get
        {
            string giaTri = Request.QueryString["id"];
            int id;
            return giaTri == null ? (int?)null
                : int.TryParse(giaTri, NumberStyles.None, CultureInfo.InvariantCulture, out id) && id > 0 ? id : 0;
        }
    }

    protected void XuLy(Literal loi, Action thaoTac)
    {
        try { thaoTac(); }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 56001: BaoLoi(loi, "Chỉ quản trị viên có quyền thực hiện thao tác này.", 403); break;
                case 56002: BaoLoi(loi, "Không tìm thấy bản ghi.", 404); break;
                case 56003: BaoLoi(loi, "Bản ghi vừa thay đổi. Hãy tải lại trang.", 409); break;
                case 56004: BaoLoi(loi, "Kiểm tra thông tin và trạng thái của bản ghi."); break;
                case 56007: BaoLoi(loi, "Mã phiên bản đã được sử dụng.", 409); break;
                case 1205: BaoLoi(loi, "Có thao tác khác đang xử lý. Vui lòng thử lại.", 409); break;
                default: BaoLoiDuLieu(loi, ex); break;
            }
        }
        catch (ConfigurationErrorsException ex) { BaoLoiDuLieu(loi, ex); }
    }

    protected bool KiemTraBieuMau(Literal loi)
    {
        if (Request.HttpMethod == "POST" && Id != 0 && (int?)ViewState["Id"] == Id.GetValueOrDefault()) return true;
        BaoLoi(loi, "Biểu mẫu không khớp. Vui lòng tải lại trang.", 409);
        return false;
    }

    private void BaoLoiDuLieu(Literal loi, Exception ex)
    {
        Trace.Warn(GetType().Name, "Không xử lý được dữ liệu quản trị.", ex);
        BaoLoi(loi, "Dữ liệu tạm thời chưa sẵn sàng. Vui lòng thử lại.", 503);
    }
}
