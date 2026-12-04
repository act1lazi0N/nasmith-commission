using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangTaiKhoan : TrangCoCsrf
{
    protected DanhTinhTaiKhoan TaiKhoanHienTai
    {
        get { return XacThucTaiKhoan.HienTai(Context); }
    }

    protected void ThucHien(Literal thongBao, Action thaoTac)
    {
        if (Request.HttpMethod != "POST")
            throw new HttpException(405, "Thao tác yêu cầu POST.");

        try
        {
            thaoTac();
        }
        catch (SqlException ex)
        {
            if (ex.Number == 2601 || ex.Number == 2627)
                BaoLoi(thongBao, "Email hoặc số điện thoại đã được sử dụng.", 409);
            else if (ex.Number == 1205)
                BaoLoi(thongBao, "Có thao tác khác đang xử lý. Vui lòng thử lại.", 409);
            else
                BaoLoiDuLieu(thongBao, ex);
        }
        catch (ConfigurationErrorsException ex)
        {
            BaoLoiDuLieu(thongBao, ex);
        }
    }

    protected void BaoLoi(Literal thongBao, string noiDung, int ma = 400)
    {
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        Response.SuppressFormsAuthenticationRedirect = true;
        thongBao.Text = noiDung;
    }

    private void BaoLoiDuLieu(Literal thongBao, Exception ex)
    {
        Trace.Warn(GetType().Name, "Không xử lý được thao tác tài khoản.", ex);
        BaoLoi(thongBao, "Tài khoản tạm thời chưa sẵn sàng. Vui lòng thử lại sau.", 503);
    }
}
