<%@ WebHandler Language="C#" Class="TaiTepBanGiao" %>

using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web;

public sealed class TaiTepBanGiao : IHttpHandler
{
    public bool IsReusable { get { return false; } }

    public void ProcessRequest(HttpContext context)
    {
        HttpResponse response = context.Response;
        response.Cache.SetCacheability(HttpCacheability.Private);
        response.Cache.SetNoStore();
        response.AppendHeader("X-Content-Type-Options", "nosniff");
        response.SuppressFormsAuthenticationRedirect = true;
        response.TrySkipIisCustomErrors = true;

        int id;
        var taiKhoan = XacThucTaiKhoan.HienTai(context);
        if (context.Request.HttpMethod != "GET" && context.Request.HttpMethod != "HEAD")
        {
            response.StatusCode = 405;
            response.AppendHeader("Allow", "GET, HEAD");
            return;
        }
        if (taiKhoan == null || !int.TryParse(context.Request.QueryString["id"], NumberStyles.None,
            CultureInfo.InvariantCulture, out id) || id <= 0)
        {
            response.StatusCode = 404;
            return;
        }

        try
        {
            DataTable tep = new DAO_BAN_GIAO().LayTep(taiKhoan.Id, id);
            if (tep.Rows.Count == 0)
            {
                response.StatusCode = 404;
                return;
            }
            DataRow dong = tep.Rows[0];
            string loai = (string)dong["LoaiNoiDung"];
            string duongDan = XuLyAnhDon.DuongDanBanGiao(context.Server, (Guid)dong["TenTep"], loai);
            if (!File.Exists(duongDan))
            {
                response.StatusCode = 404;
                return;
            }
            response.ContentType = loai;
            response.AppendHeader("Content-Disposition", "attachment; filename=\"NaSmith" + XuLyAnhDon.DuoiAnh(loai)
                + "\"; filename*=UTF-8''" + Uri.EscapeDataString((string)dong["TenGoc"]));
            if (context.Request.HttpMethod == "GET") response.TransmitFile(duongDan);
        }
        catch (IOException) { response.StatusCode = 404; }
        catch (UnauthorizedAccessException) { response.StatusCode = 404; }
        catch (SqlException ex) { BaoLoi(context, ex); }
        catch (ConfigurationErrorsException ex) { BaoLoi(context, ex); }
    }

    private static void BaoLoi(HttpContext context, Exception ex)
    {
        context.Trace.Warn("TaiFile", "Không đọc được file bàn giao.", ex);
        context.Response.StatusCode = 503;
    }
}
