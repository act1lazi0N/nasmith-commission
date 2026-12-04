using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;
using System.Web.UI.WebControls;

public abstract class TrangQuanTriDanhGia : TrangTaiKhoan
{
    protected readonly DAO_DANH_GIA Dao = new DAO_DANH_GIA();
    protected bool LaAdmin { get { return TaiKhoanHienTai.VaiTro == "admin"; } }

    protected override void OnInit(EventArgs e)
    {
        base.OnInit(e);
        if (TaiKhoanHienTai == null || !XacThucTaiKhoan.LaQuanTri(TaiKhoanHienTai.VaiTro))
            throw new HttpException(403, "Bạn không có quyền quản trị đánh giá.");
    }

    protected static bool DocSo(string giaTri, out int so)
    {
        return int.TryParse(giaTri, NumberStyles.None, CultureInfo.InvariantCulture, out so) && so > 0;
    }

    protected void XuLy(Literal thongBao, Action thaoTac)
    {
        try { thaoTac(); }
        catch (SqlException ex)
        {
            switch (ex.Number)
            {
                case 57001: BaoLoi(thongBao, "Bạn không có quyền thực hiện thao tác này.", 403); break;
                case 57002: BaoLoi(thongBao, "Không tìm thấy đánh giá.", 404); break;
                case 57003: BaoLoi(thongBao, "Đánh giá vừa thay đổi. Tải lại trang trước khi tiếp tục.", 409); break;
                case 57004: BaoLoi(thongBao, "Kiểm tra gói và nội dung đánh giá."); break;
                case 1205: BaoLoi(thongBao, "Có thao tác khác đang xử lý đánh giá. Vui lòng thử lại.", 409); break;
                default: BaoLoiHeThong(thongBao, ex); break;
            }
        }
        catch (ConfigurationErrorsException ex) { BaoLoiHeThong(thongBao, ex); }
    }

    private void BaoLoiHeThong(Literal thongBao, Exception loi)
    {
        Trace.Warn(GetType().Name, "Không xử lý được dữ liệu đánh giá.", loi);
        BaoLoi(thongBao, "Dữ liệu đánh giá tạm thời chưa sẵn sàng. Vui lòng thử lại.", 503);
    }
}
