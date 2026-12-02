using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public partial class TrangGioCommission : TrangCatalog
{
    protected void Page_Load(object sender, EventArgs e)
    {
        var gio = GioCommission.Lay(Session);
        if (Request.HttpMethod == "POST")
        {
            DocDuLieu(() => XuLyThaoTac(gio));
            return;
        }

        switch (Request.QueryString["tb"])
        {
            case "them": lit_thong_bao.Text = "Đã thêm tác phẩm vào giỏ."; break;
            case "luu": lit_thong_bao.Text = "Đã lưu tùy chọn."; break;
            case "xoa": lit_thong_bao.Text = "Đã xóa tác phẩm khỏi giỏ."; break;
            case "trong": lit_thong_bao.Text = "Đã xóa toàn bộ giỏ."; break;
        }
        pnl_thong_bao.Visible = lit_thong_bao.Text.Length > 0;
        pnl_gio_trong.Visible = gio.Count == 0;
        if (gio.Count > 0)
            DocDuLieu(() => HienThiGio(gio));
    }

    private void XuLyThaoTac(List<DongGioCommission> gio)
    {
        string luu = Request.Form["btn_luu"];
        string xoa = Request.Form["btn_xoa"];
        string xoaHet = Request.Form["btn_xoa_het"];
        int soThaoTac = new[] { luu, xoa, xoaHet }.Count(giaTri => giaTri != null);
        if (soThaoTac != 1)
        {
            BaoLoi(400, "Thao tác giỏ commission không hợp lệ.");
            return;
        }

        Dictionary<int, int> tuyChon;
        if (luu == null && !GioCommission.ThuDocTuyChon(Request.Form, new TuyChonTrongGio[0], out tuyChon))
        {
            BaoLoi(400, "Thao tác xóa không nhận tùy chọn.");
            return;
        }

        if (xoaHet == "1")
        {
            gio.Clear();
            LuuVaChuyenTrang(gio, "trong");
            return;
        }

        Guid ma;
        DongGioCommission dong;
        if (!Guid.TryParseExact(luu ?? xoa, "D", out ma) || (dong = gio.Find(muc => muc.Ma == ma)) == null)
        {
            BaoLoi(400, "Không tìm thấy dòng này trong giỏ.");
            return;
        }
        if (xoa != null)
        {
            gio.Remove(dong);
            LuuVaChuyenTrang(gio, "xoa");
            return;
        }

        GoiTrongGio goi;
        var bangGia = new DAO_GIO_COMMISSION().GiaHienHanh(new[] { dong.GoiId });
        if (!bangGia.TryGetValue(dong.GoiId, out goi))
        {
            BaoLoi(400, "Gói của tác phẩm này không còn trong bảng giá.");
            return;
        }
        if (!GioCommission.ThuDocTuyChon(Request.Form, goi.TuyChon, out tuyChon))
        {
            BaoLoi(400, "Tùy chọn hoặc số lượng đã gửi không hợp lệ.");
            return;
        }

        dong.TuyChon = tuyChon;
        LuuVaChuyenTrang(gio, "luu");
    }

    private void LuuVaChuyenTrang(List<DongGioCommission> gio, string thongBao)
    {
        GioCommission.Luu(Session, gio);
        ChuyenTrang("~/GioCommission.aspx?tb=" + thongBao);
    }

    private void HienThiGio(List<DongGioCommission> gio)
    {
        var bangGia = new DAO_GIO_COMMISSION().GiaHienHanh(gio.Select(dong => dong.GoiId));
        var soDongTheoGoi = new Dictionary<int, int>();
        decimal tongGoi = 0, tongTuyChon = 0;

        var cacDong = gio.Select(dong =>
        {
            GoiTrongGio goi;
            bool congKhai = bangGia.TryGetValue(dong.GoiId, out goi);
            int daCo;
            soDongTheoGoi.TryGetValue(dong.GoiId, out daCo);
            soDongTheoGoi[dong.GoiId] = daCo + 1;
            bool tinhTien = congKhai && daCo < goi.SlotCon;
            var canhBao = new List<string>();
            decimal giaGoi = 0, giaTuyChon = 0;

            if (congKhai)
            {
                giaGoi = goi.Gia;
                giaTuyChon = CapNhatTuyChon(dong, goi, canhBao);
                if (!tinhTien)
                    canhBao.Add("Không còn slot cho tác phẩm này. Dòng này không tính vào tạm tính.");
            }
            else
            {
                canhBao.Add("Gói đã được gỡ khỏi bảng giá. Dòng này không tính vào tạm tính.");
            }

            if (tinhTien)
            {
                tongGoi += giaGoi;
                tongTuyChon += giaTuyChon;
            }
            string ma = dong.Ma.ToString("D");
            return new
            {
                Ma = ma,
                Ten = congKhai ? goi.Ten : dong.TenLuu,
                TenDanhMuc = congKhai ? goi.TenDanhMuc : "",
                Anh = congKhai ? goi.Anh : "",
                MoTaAnh = congKhai ? goi.MoTaAnh : "",
                CongKhai = congKhai,
                TinhTien = tinhTien,
                CoLuaChon = congKhai && goi.TuyChon.Count > 0,
                GiaGoi = giaGoi,
                ThanhTien = giaGoi + giaTuyChon,
                CanhBao = string.Join(" ", canhBao),
                LuaChon = congKhai ? goi.TuyChon.Select(tc => new
                {
                    TuyChon = tc,
                    SoLuong = SoLuongCua(dong, tc.Id),
                    TienTo = ma + "-"
                }).ToArray() : null
            };
        }).ToArray();

        GioCommission.Luu(Session, gio);
        rpt_dong.DataSource = cacDong;
        rpt_dong.DataBind();
        int soTinhTien = cacDong.Count(dong => dong.TinhTien);
        int soChuaTinh = cacDong.Length - soTinhTien;
        lit_so_dong.Text = soTinhTien.ToString(CultureInfo.InvariantCulture);
        lit_chua_tinh.Text = soChuaTinh.ToString(CultureInfo.InvariantCulture);
        pnl_chua_tinh.Visible = soChuaTinh > 0;
        lit_tong_gia_goi.Text = HienThiGoi.Gia(tongGoi);
        lit_tong_tuy_chon.Text = HienThiGoi.Gia(tongTuyChon);
        lit_tam_tinh.Text = HienThiGoi.Gia(tongGoi + tongTuyChon);
        pnl_gio.Visible = true;
    }

    private static decimal CapNhatTuyChon(DongGioCommission dong, GoiTrongGio goi, List<string> canhBao)
    {
        int soTuyChonCu = dong.TuyChon.Count;
        var hienHanh = new Dictionary<int, int>();
        decimal phuPhi = 0;
        bool daGiam = false;

        foreach (TuyChonTrongGio tc in goi.TuyChon)
        {
            int cu = SoLuongCua(dong, tc.Id);
            if (cu == 0) continue;

            int sl = Math.Min(cu, tc.SoLuongToiDa);
            daGiam |= sl < cu;
            hienHanh.Add(tc.Id, sl);
            phuPhi += tc.GiaThem * sl;
        }

        if (hienHanh.Count < soTuyChonCu)
            canhBao.Add("Đã bỏ tùy chọn ngừng cung cấp.");
        if (daGiam)
            canhBao.Add("Đã giảm số lượng tùy chọn theo giới hạn hiện hành.");
        dong.TuyChon = hienHanh;
        return phuPhi;
    }

    private static int SoLuongCua(DongGioCommission dong, int tuyChonId)
    {
        int sl;
        return dong.TuyChon.TryGetValue(tuyChonId, out sl) ? sl : 0;
    }
}
