<%@ WebHandler Language="C#" Class="PhucVuAnhDon" %>

using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Web;

public class PhucVuAnhDon : IHttpHandler
{
    public bool IsReusable { get { return false; } }

    public void ProcessRequest(HttpContext context)
    {
        HttpResponse response = context.Response;
        response.Cache.SetCacheability(HttpCacheability.Private);
        response.Cache.SetNoStore();
        response.AppendHeader("X-Content-Type-Options", "nosniff");

        int id;
        var taiKhoan = XacThucTaiKhoan.HienTai(context);
        if (taiKhoan == null || !int.TryParse(context.Request.QueryString["id"], NumberStyles.None,
            CultureInfo.InvariantCulture, out id) || id < 1)
        {
            TraLoi(response, 404);
            return;
        }

        try
        {
            bool tienDo = context.Request.QueryString["tienDo"] == "1";
            DataTable anh = new DAO_DON_COMMISSION().LayAnh(id, taiKhoan.Id, XacThucTaiKhoan.LaQuanTri(taiKhoan.VaiTro), tienDo);
            if (anh.Rows.Count == 0)
            {
                TraLoi(response, 404);
                return;
            }

            DataRow dong = anh.Rows[0];
            string loai = tienDo ? "image/png" : (string)dong["LoaiNoiDung"];
            string tep = tienDo ? XuLyAnhDon.DuongDanTienDo(context.Server, (string)dong["TenTepAnh"])
                : XuLyAnhDon.DuongDanThamChieu(context.Server, (Guid)dong["TenTep"], loai);
            if (!File.Exists(tep))
            {
                TraLoi(response, 404);
                return;
            }

            response.ContentType = loai;
            if (tienDo)
            {
                using (Stream goc = File.OpenRead(tep))
                    response.BinaryWrite(XuLyAnhDon.DongDauTienDo(goc));
            }
            else
            {
                response.TransmitFile(tep);
            }
        }
        catch (IOException) { TraLoi(response, 404); }
        catch (UnauthorizedAccessException) { TraLoi(response, 404); }
        catch (ArgumentException) { TraLoi(response, 404); }
        catch (SqlException ex)
        {
            context.Trace.Warn("AnhThamChieu", "Không truy vấn được ảnh của đơn.", ex);
            TraLoi(response, 503);
        }
        catch (ExternalException) { TraLoi(response, 404); }
        catch (ConfigurationErrorsException ex)
        {
            context.Trace.Warn("AnhThamChieu", "Không truy vấn được ảnh của đơn.", ex);
            TraLoi(response, 503);
        }
    }

    private static void TraLoi(HttpResponse response, int ma)
    {
        response.StatusCode = ma;
        response.TrySkipIisCustomErrors = true;
        response.SuppressFormsAuthenticationRedirect = true;
        response.ContentType = "text/plain";
    }
}
