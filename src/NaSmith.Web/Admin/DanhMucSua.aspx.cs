using System;
using System.Data;
using System.Globalization;

public partial class QuanTriDanhMucSua : TrangQuanTriCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        int? id = IdTrenUrl();
        lit_tieu_de.Text = id.HasValue ? "Sửa danh mục" : "Thêm danh mục";
        if (IsPostBack || !id.HasValue) return;

        pnl_sua.Visible = false;
        DocQuanTri(lit_loi, () =>
        {
            DataRow danhMuc = id > 0 ? Dao.LayDanhMuc(id.Value) : null;
            if (danhMuc == null)
            {
                BaoLoi(lit_loi, "Không tìm thấy danh mục.", 404);
                return;
            }
            ViewState["Id"] = id.Value;
            ViewState["PhienBan"] = (int)danhMuc["PhienBan"];
            txt_ten.Text = (string)danhMuc["Ten"];
            txt_ma.Text = (string)danhMuc["Ma"];
            txt_mo_ta.Text = (string)danhMuc["MoTa"];
            txt_thu_tu.Text = So(danhMuc["ThuTu"]);
            chk_hoat_dong.Checked = (bool)danhMuc["HoatDong"];
            pnl_sua.Visible = true;
        });
    }

    protected void Luu(object sender, EventArgs e)
    {
        GhiQuanTri(lit_loi, () =>
        {
            int? id = ViewState["Id"] as int?;
            if (IdTrenUrl() != id || !pnl_sua.Visible)
            {
                BaoLoi(lit_loi, "Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
                return;
            }
            string ten = txt_ten.Text.Trim();
            string ma = MaHopLe(txt_ma.Text.Trim(), ten, 40);
            string moTa = txt_mo_ta.Text.Trim();
            int thuTu;
            bool hopLe = KiemTraO(loi_ten, ten.Length > 0 && ten.Length <= 100, "Nhập tên danh mục tối đa 100 ký tự.");
            hopLe &= KiemTraO(loi_ma, ma != null, "Nhập mã tối đa 40 ký tự, chỉ dùng a–z, 0–9 và dấu gạch ngang.");
            hopLe &= KiemTraO(loi_mo_ta, moTa.Length <= 300, "Mô tả tối đa 300 ký tự.");
            hopLe &= KiemTraO(loi_thu_tu, int.TryParse(txt_thu_tu.Text, NumberStyles.Integer,
                CultureInfo.InvariantCulture, out thuTu), "Nhập thứ tự là số nguyên.");
            if (!hopLe)
            {
                BaoLoi(lit_loi, "Kiểm tra các ô được đánh dấu.");
                return;
            }

            Dao.LuuDanhMuc(id, ViewState["PhienBan"] as int?, ma, ten, moTa, thuTu, chk_hoat_dong.Checked);
            ChuyenTrang("~/Admin/DanhMuc.aspx?tb=luu");
        });
    }
}
