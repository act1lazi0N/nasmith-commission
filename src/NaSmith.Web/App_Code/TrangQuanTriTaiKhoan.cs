using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangQuanTriTaiKhoan : TrangQuanTriCatalog
{
    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (!LaAdmin)
            throw new HttpException(403, "Chỉ quản trị viên đang hoạt động được quản lý tài khoản.");
    }

    protected DAO_QUAN_TRI_TAI_KHOAN TaiKhoanDao
    {
        get { return new DAO_QUAN_TRI_TAI_KHOAN(TaiKhoanHienTai.Id); }
    }

    protected void DocTaiKhoan(Literal loi, Action thaoTac)
    {
        DocQuanTri(loi, () => XuLyLoi(loi, thaoTac));
    }

    protected void GhiTaiKhoan(Literal loi, Action thaoTac, Func<SqlException, bool> xuLyRieng = null)
    {
        GhiQuanTri(loi, () => XuLyLoi(loi, thaoTac, xuLyRieng));
    }

    private void XuLyLoi(Literal loi, Action thaoTac, Func<SqlException, bool> xuLyRieng = null)
    {
        try { thaoTac(); }
        catch (SqlException ex)
        {
            if (xuLyRieng != null && xuLyRieng(ex)) return;
            switch (ex.Number)
            {
                case 55001: BaoLoi(loi, "Chỉ quản trị viên đang hoạt động được quản lý tài khoản.", 403); break;
                case 55002: BaoLoi(loi, "Không tìm thấy tài khoản.", 404); break;
                case 55003: BaoLoi(loi, "Dữ liệu vừa được người khác cập nhật, hãy tải lại.", 409); break;
                case 55004: BaoLoi(loi, "Email đã được sử dụng.", 409); break;
                case 55005: BaoLoi(loi, "Số điện thoại đã được sử dụng.", 409); break;
                case 55006: BaoLoi(loi, "Thông tin tài khoản hoặc mật khẩu đã băm không hợp lệ."); break;
                case 55007: BaoLoi(loi, "Bạn không thể tự khóa, tự xóa hoặc tự hạ vai trò.", 409); break;
                case 55008: BaoLoi(loi, "Phải giữ ít nhất một quản trị viên đang hoạt động.", 409); break;
                case 55009: BaoLoi(loi, "Tài khoản còn đơn đang mở. Hãy khóa tài khoản thay thế.", 409); break;
                default: throw;
            }
        }
    }

    protected bool LaCuaToi(object id)
    {
        return (int)id == TaiKhoanHienTai.Id;
    }

    protected bool CoTheDoiTrangThai(object id, object vaiTro, object hoatDong, object daXoa, object soAdmin)
    {
        return !(bool)daXoa && !LaCuaToi(id)
            && !((string)vaiTro == "admin" && (bool)hoatDong && (int)soAdmin <= 1);
    }

    protected bool CoTheDoiTrangThai(DataRow dong)
    {
        return CoTheDoiTrangThai(dong["Id"], dong["VaiTro"], dong["HoatDong"], dong["DaXoa"], dong["SoAdminHoatDong"]);
    }

    protected static string UrlXacNhan(object id, string thaoTac)
    {
        return "~/Admin/TaiKhoanXacNhan.aspx?id=" + So(id) + "&thaoTac=" + thaoTac;
    }

    protected static string Ngay(object ngay)
    {
        return ((DateTime)ngay).AddHours(7).ToString("dd/MM/yyyy", CultureInfo.InvariantCulture);
    }

    protected static string TenTrangThai(bool hoatDong, bool daXoa)
    {
        return daXoa ? "Đã xóa" : hoatDong ? "Hoạt động" : "Đã khóa";
    }

    protected static string KieuTrangThai(bool hoatDong, bool daXoa)
    {
        return daXoa ? "admin-badge-muted" : hoatDong ? "admin-badge-ok" : "admin-badge-warn";
    }
}
