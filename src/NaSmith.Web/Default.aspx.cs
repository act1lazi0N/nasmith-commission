using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.IO;
using System.Web;
using System.Web.Caching;

public partial class TrangChu : TrangCatalog
{
    protected bool ConSlot { get; private set; }

    protected void Page_Load(object sender, EventArgs e)
    {
        DocDuLieu(() =>
        {
            DataSet duLieu = new DAO_GOI_COMMISSION().TrangChu();
            DataRow soLieu = duLieu.Tables[0].Rows[0];
            ConSlot = Convert.ToBoolean(soLieu["ConSlot"]);
            lit_so_goi.Text = Convert.ToString(soLieu["SoGoi"]);
            lit_so_danh_muc.Text = Convert.ToString(soLieu["SoDanhMuc"]);
            lit_tong_slot.Text = Convert.ToString(soLieu["TongSlotCon"]);
            lit_gia_tu.Text = soLieu.IsNull("GiaTu") ? "—" : HienThiGoi.Gia(soLieu["GiaTu"]);
            lnk_dat_commission.Text = ConSlot ? "Đặt commission" : "Xem bảng giá";

            pnl_danh_muc.Visible = duLieu.Tables[1].Rows.Count > 0;
            rpt_danh_muc.DataSource = duLieu.Tables[1];
            rpt_danh_muc.DataBind();
            pnl_noi_bat.Visible = duLieu.Tables[2].Rows.Count > 0;
            rpt_noi_bat.DataSource = duLieu.Tables[2];
            rpt_noi_bat.DataBind();

            var anhMoi = ChuanBiAnh(duLieu.Tables[3]);
            pnl_moi.Visible = anhMoi.Length > 0;
            lnk_anh_mau.Visible = pnl_moi.Visible;
            rpt_moi.DataSource = anhMoi;
            rpt_moi.DataBind();

            rpt_anh_mo_dau.DataSource = ChuanBiAnh(duLieu.Tables[4]);
            rpt_anh_mo_dau.DataBind();
            danh_gia.Nap(new DAO_DANH_GIA().CongKhai(null, 3));
        });
    }

    private DataRowView[] ChuanBiAnh(DataTable bangAnh)
    {
        bangAnh.Columns.Add("RongAnh", typeof(int));
        bangAnh.Columns.Add("CaoAnh", typeof(int));

        var ketQua = new List<DataRowView>();
        foreach (DataRowView dong in bangAnh.DefaultView)
        {
            string duongDanAo = HienThiGoi.Anh(dong["TenTep"]);
            if (duongDanAo.Length == 0)
                continue;

            Size kichThuoc = DocKichThuocAnh(duongDanAo);
            dong.Row["RongAnh"] = kichThuoc.Width;
            dong.Row["CaoAnh"] = kichThuoc.Height;
            ketQua.Add(dong);
        }
        return ketQua.ToArray();
    }

    private Size DocKichThuocAnh(string duongDanAo)
    {
        string khoa = "TrangChu.KichThuocAnh:" + duongDanAo;
        object daLuu = HttpRuntime.Cache[khoa];
        if (daLuu is Size)
            return (Size)daLuu;

        CacheDependency phuThuoc = null;
        try
        {
            string duongDan = Server.MapPath(duongDanAo);
            phuThuoc = new CacheDependency(duongDan);
            using (Image anh = Image.FromFile(duongDan))
            {
                Size kichThuoc = anh.Size;
                const int MaHuongExif = 0x0112;
                if (Array.IndexOf(anh.PropertyIdList, MaHuongExif) >= 0)
                {
                    byte[] huong = anh.GetPropertyItem(MaHuongExif).Value;
                    // Cả hai thứ tự byte của EXIF đều mã hóa hướng 5–8 bằng một byte 0.
                    if (huong.Length == 2 && (huong[0] == 0 || huong[1] == 0)
                        && huong[0] + huong[1] >= 5 && huong[0] + huong[1] <= 8)
                        kichThuoc = new Size(kichThuoc.Height, kichThuoc.Width);
                }
                HttpRuntime.Cache.Insert(khoa, kichThuoc, phuThuoc);
                phuThuoc = null;
                return kichThuoc;
            }
        }
        catch (Exception loi)
        {
            // GDI+ báo OutOfMemoryException khi tệp ảnh không hợp lệ.
            if (!(loi is IOException || loi is UnauthorizedAccessException || loi is HttpException
                || loi is ArgumentException || loi is OutOfMemoryException))
                throw;

            return new Size(8, 5);
        }
        finally
        {
            if (phuThuoc != null)
                phuThuoc.Dispose();
        }
    }
}
