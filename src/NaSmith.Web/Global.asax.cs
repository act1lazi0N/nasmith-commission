using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

public partial class UngDung : HttpApplication
{
    protected void Application_Start(object sender, EventArgs e)
    {
        ScriptManager.ScriptResourceMapping.AddDefinition("jquery", new ScriptResourceDefinition
        {
            Path = "~/Scripts/vendor/jquery-3.7.1.min.js",
            DebugPath = "~/Scripts/vendor/jquery-3.7.1.js"
        });
    }

    protected void Application_PostAuthenticateRequest(object sender, EventArgs e)
    {
        try
        {
            XacThucTaiKhoan.NapDanhTinh(Context);
            KiemTraTruyCap();
        }
        catch (SqlException ex)
        {
            BaoLoiXacThuc(ex);
        }
        catch (ConfigurationErrorsException ex)
        {
            BaoLoiXacThuc(ex);
        }
    }

    private void KiemTraTruyCap()
    {
        string trang = Request.AppRelativeCurrentExecutionFilePath;
        bool quanTri = string.Equals(trang, "~/Admin", StringComparison.OrdinalIgnoreCase)
            || trang.StartsWith("~/Admin/", StringComparison.OrdinalIgnoreCase);
        bool matKhau = LaTrang(trang, "~/DoiMatKhau.aspx");
        bool dat = LaTrang(trang, "~/DatCommission.aspx");
        bool don = LaTrang(trang, "~/DonCuaToi.aspx") || LaTrang(trang, "~/ChiTietDon.aspx")
            || LaTrang(trang, "~/DanhGiaDon.aspx");
        bool canTaiKhoan = quanTri || matKhau || dat || don || LaTrang(trang, "~/TaiKhoan.aspx") || LaTrang(trang, "~/DangXuat.aspx");
        DanhTinhTaiKhoan taiKhoan = XacThucTaiKhoan.HienTai(Context);

        if (canTaiKhoan || taiKhoan != null || LaTrang(trang, "~/DangNhap.aspx") || LaTrang(trang, "~/DangKy.aspx"))
            Response.Cache.SetNoStore();

        if (canTaiKhoan && taiKhoan == null)
        {
            string tiep = quanTri ? "quantri" : matKhau ? "matkhau" : dat ? "dat" : don ? "don" : "taikhoan";
            Response.Redirect(VirtualPathUtility.ToAbsolute("~/DangNhap.aspx") + "?tiep=" + tiep, false);
            CompleteRequest();
            return;
        }

        if (quanTri && !XacThucTaiKhoan.LaQuanTri(taiKhoan.VaiTro))
        {
            TraLoi(403, "Bạn không có quyền truy cập khu vực quản trị.");
            return;
        }

        if (quanTri && taiKhoan.VaiTro != "admin"
            && (LaTrang(trang, "~/Admin/TaiKhoan.aspx") || LaTrang(trang, "~/Admin/TaiKhoanSua.aspx")
                || LaTrang(trang, "~/Admin/TaiKhoanXacNhan.aspx")))
            TraLoi(403, "Chỉ quản trị viên được quản lý tài khoản.");
        if (quanTri && taiKhoan.VaiTro != "admin"
            && (LaTrang(trang, "~/Admin/DieuKhoan.aspx") || LaTrang(trang, "~/Admin/DieuKhoanSua.aspx")
                || LaTrang(trang, "~/Admin/LienHe.aspx")))
            TraLoi(403, "Chỉ quản trị viên có quyền truy cập trang này.");
    }

    private static bool LaTrang(string trang, string duongDan)
    {
        return string.Equals(trang, duongDan, StringComparison.OrdinalIgnoreCase);
    }

    private void BaoLoiXacThuc(Exception ex)
    {
        Context.Trace.Warn("TaiKhoan", "Không đọc được danh tính.", ex);
        TraLoi(503, "Tài khoản tạm thời chưa sẵn sàng. Vui lòng thử lại sau.");
    }

    private void TraLoi(int ma, string noiDung)
    {
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        Response.SuppressFormsAuthenticationRedirect = true;
        Response.Cache.SetNoStore();
        Response.ContentType = "text/plain";
        Response.Write(noiDung);
        CompleteRequest();
    }
}
