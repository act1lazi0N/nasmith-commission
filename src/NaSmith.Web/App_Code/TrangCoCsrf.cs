using System;
using System.Security.Cryptography;
using System.Web;
using System.Web.UI;

public abstract class TrangCoCsrf : Page
{
    public const string KhoaCsrf = "NaSmith.Csrf";
    protected const string TruongCsrf = "nasmith_csrf";

    protected override void OnInit(EventArgs e)
    {
        string token = Session[KhoaCsrf] as string;
        if (Request.HttpMethod == "POST" && !BangNhau(token, Request.Form[TruongCsrf]))
            throw new HttpException(403, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");

        if (token == null)
        {
            var duLieu = new byte[32];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
                rng.GetBytes(duLieu);
            token = Convert.ToBase64String(duLieu);
            Session[KhoaCsrf] = token;
        }

        Response.Cache.SetNoStore();
        ViewStateUserKey = token;
        ClientScript.RegisterHiddenField(TruongCsrf, token);
        base.OnInit(e);
    }

    protected override void OnError(EventArgs e)
    {
        Exception loi = Server.GetLastError();
        if (loi != null)
        {
            var yeuCau = loi.GetBaseException() as HttpException;
            if (yeuCau is HttpRequestValidationException)
            {
                TraLoi(400, "Dữ liệu gửi lên không hợp lệ.");
                return;
            }
            if (yeuCau != null && yeuCau.GetHttpCode() == 403)
            {
                TraLoi(403, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
                return;
            }
        }

        base.OnError(e);
    }

    protected void ChuyenTrang(string duongDan)
    {
        Response.Redirect(ResolveUrl(duongDan), false);
        Context.ApplicationInstance.CompleteRequest();
    }

    private void TraLoi(int ma, string noiDung)
    {
        Server.ClearError();
        Response.Clear();
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        Response.SuppressFormsAuthenticationRedirect = true;
        Response.Cache.SetNoStore();
        Response.ContentType = "text/plain";
        Response.Write(noiDung);
        Context.ApplicationInstance.CompleteRequest();
    }

    private static bool BangNhau(string token, string nhanDuoc)
    {
        if (token == null || nhanDuoc == null || token.Length != nhanDuoc.Length)
            return false;

        int khac = 0;
        for (int i = 0; i < token.Length; i++)
            khac |= token[i] ^ nhanDuoc[i];
        return khac == 0;
    }
}
