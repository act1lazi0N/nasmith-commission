using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

public abstract class TrangCatalog : TrangCoCsrf
{
    protected void DocDuLieu(Action doc)
    {
        try
        {
            doc();
        }
        catch (SqlException ex)
        {
            BaoLoiDuLieu(ex);
        }
        catch (ConfigurationErrorsException ex)
        {
            BaoLoiDuLieu(ex);
        }
    }

    protected void BaoLoi(int ma, string thongBao)
    {
        Response.StatusCode = ma;
        Response.TrySkipIisCustomErrors = true;
        ((Panel)Master.FindControl("pnl_loi")).Visible = true;
        ((Literal)Master.FindControl("lit_loi")).Text = thongBao;
        Master.FindControl("NoiDung").Visible = false;
        Master.FindControl("NoiDungNgoaiForm").Visible = false;
    }

    private void BaoLoiDuLieu(Exception ex)
    {
        Trace.Warn("Catalog", "Không đọc được dữ liệu catalog.", ex);
        BaoLoi(503, "Danh mục commission tạm thời chưa sẵn sàng. Vui lòng thử lại sau.");
    }
}
