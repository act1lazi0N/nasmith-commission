using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;

public partial class QuanTriDonTienDo : TrangQuanTriDon
{
    private int? TienDoId
    {
        get
        {
            string giaTri = Request.QueryString["id"];
            int id;
            return giaTri == null ? (int?)null : DocSo(giaTri, out id) ? id : 0;
        }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        Form.Enctype = "multipart/form-data";
        if (!HienThiDon.MaHopLe(Ma) || TienDoId == 0)
        {
            pnl_tien_do.Visible = false;
            BaoLoi(lit_loi, "Không tìm thấy đơn hoặc cập nhật tiến độ.", 404);
            return;
        }
        lnk_quay_lai.NavigateUrl = lnk_huy.NavigateUrl = HienThiDon.ChiTietQuanTri(Ma);
        lnk_quay_lai.Text = "← " + Ma;
        lit_tieu_de.Text = TienDoId.HasValue ? "Sửa cập nhật tiến độ" : "Đăng cập nhật tiến độ";
        if (!IsPostBack) XuLy(lit_loi, Nap);
    }

    protected void Luu(object sender, EventArgs e)
    {
        if (!KiemTraPost(lit_loi)) return;
        if (!HienThiDon.MaHopLe(Ma) || Ma != ViewState["MaDon"] as string
            || TienDoId != (int?)ViewState["TienDoId"] || ViewState["PhienBan"] == null)
        {
            BaoLoi(lit_loi, "Biểu mẫu không khớp với cập nhật. Vui lòng tải lại trang.", 409);
            return;
        }

        string tieuDe = txt_tieu_de.Text.Trim();
        string ghiChu = txt_ghi_chu.Text.Trim();
        if (tieuDe.Length == 0 || tieuDe.Length > 120 || ghiChu.Length == 0 || ghiChu.Length > 2000)
        {
            BaoLoi(lit_loi, "Nhập tiêu đề tối đa 120 ký tự và ghi chú tối đa 2000 ký tự.");
            return;
        }

        XuLy(lit_loi, () => LuuCapNhat(tieuDe, ghiChu));
    }

    private void Nap()
    {
        DataSet duLieu = Dao.ChiTiet(Ma);
        if (duLieu.Tables[0].Rows.Count == 0)
        {
            BaoLoi(lit_loi, "Không tìm thấy đơn commission.", 404);
            return;
        }

        DataRow don = duLieu.Tables[0].Rows[0];
        string trangThai = (string)don["TrangThai"];
        lit_don.Text = Ma + " · " + (string)don["TieuDe"];
        if ((bool)don["LuuTru"] || (!TienDoId.HasValue && (trangThai == "da_giao" || trangThai == "da_huy" || trangThai == "tu_choi")))
        {
            BaoLoi(lit_loi, "Trạng thái hiện tại của đơn không cho phép thao tác này.", 409);
            return;
        }

        if (TienDoId.HasValue)
        {
            DataRow tienDo = duLieu.Tables[5].Rows.Cast<DataRow>().SingleOrDefault(row => (int)row["Id"] == TienDoId.Value);
            if (tienDo == null)
            {
                BaoLoi(lit_loi, "Không tìm thấy cập nhật tiến độ của đơn.", 404);
                return;
            }
            txt_tieu_de.Text = (string)tienDo["TieuDe"];
            txt_ghi_chu.Text = (string)tienDo["GhiChu"];
            chk_hien_thi.Checked = (bool)tienDo["HienThi"];
            ph_anh.Visible = (bool)tienDo["CoAnh"];
            lnk_anh.NavigateUrl = img_anh.ImageUrl = HienThiDon.Anh(TienDoId.Value, true);
        }

        ViewState["MaDon"] = Ma;
        ViewState["TienDoId"] = TienDoId;
        ViewState["PhienBan"] = don["PhienBan"];
        pnl_tien_do.Visible = true;
    }

    private void LuuCapNhat(string tieuDe, string ghiChu)
    {
        string tenTep = null;
        string duongDan = null;
        bool thuDonAnh = false;
        try
        {
            var tep = fu_anh.PostedFile;
            if (tep != null && !string.IsNullOrEmpty(tep.FileName))
            {
                if (chk_go_anh.Checked)
                {
                    BaoLoi(lit_loi, "Chọn thay ảnh hoặc gỡ ảnh hiện tại.");
                    return;
                }
                string loai;
                byte[] anh = XuLyAnhDon.MaHoaTienDo(tep, out loai);
                if (anh == null)
                {
                    BaoLoi(lit_loi, "Chọn một ảnh JPEG hoặc PNG hợp lệ, tối đa 5 MB và cạnh dài tối đa 6000 px.");
                    return;
                }
                tenTep = Guid.NewGuid().ToString("D") + (loai == "image/png" ? ".png" : ".jpg");
                duongDan = XuLyAnhDon.DuongDanTienDo(Server, tenTep);
                Directory.CreateDirectory(Path.GetDirectoryName(duongDan));
                using (var t = new FileStream(duongDan, FileMode.CreateNew, FileAccess.Write))
                {
                    thuDonAnh = true;
                    t.Write(anh, 0, anh.Length);
                }
            }

            string tepCu = Dao.LuuTienDo(Ma, (int)ViewState["PhienBan"], TienDoId,
                tieuDe, ghiChu, chk_hien_thi.Checked, tenTep, chk_go_anh.Checked);
            thuDonAnh = false;
            XoaTep(XuLyAnhDon.DuongDanTienDo(Server, tepCu));
            ChuyenTrang(HienThiDon.ChiTietQuanTri(Ma) + "&tb=tien_do");
        }
        catch (SqlException ex)
        {
            // Khi mất kết nối, giao dịch có thể đã commit và đang tham chiếu ảnh mới.
            if (ex.Number != 1205 && (ex.Number < 56001 || ex.Number > 56006)) thuDonAnh = false;
            throw;
        }
        finally
        {
            if (thuDonAnh) XoaTep(duongDan);
        }
    }
}
