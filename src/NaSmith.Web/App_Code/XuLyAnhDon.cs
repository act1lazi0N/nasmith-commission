using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Web;

public sealed class AnhThamChieu
{
    public Guid TenTep { get; set; }
    public string TenGoc { get; set; }
    public string LoaiNoiDung { get; set; }
    public int KichThuoc { get; set; }
    public string DuongDan { get; set; }
}

public static class XuLyAnhDon
{
    private const int GioiHanByte = 5 * 1024 * 1024;
    private const int GioiHanCanh = 6000;
    private static readonly byte[] DauPng = { 137, 80, 78, 71, 13, 10, 26, 10 };
    private static readonly byte[] DauJpeg = { 255, 216, 255 };
    private static readonly Regex TenAnhTienDo = new Regex(
        @"\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|png)\z",
        RegexOptions.CultureInvariant);

    public static bool ThuLuu(HttpRequest request, HttpServerUtility server, List<AnhThamChieu> daLuu, out string loi)
    {
        var tep = Enumerable.Range(0, request.Files.Count).Select(i => request.Files[i])
            .Where(t => !string.IsNullOrEmpty(t.FileName) || t.ContentLength > 0).ToArray();
        loi = null;
        if (tep.Length > 5)
        {
            loi = "Chọn tối đa 5 ảnh tham chiếu.";
            return false;
        }

        foreach (HttpPostedFile t in tep)
        {
            if (t.ContentLength <= 0 || t.ContentLength > GioiHanByte)
            {
                loi = "Mỗi ảnh tham chiếu phải có nội dung và tối đa 5 MB.";
                return false;
            }

            string loai;
            byte[] anh = MaHoaLai(t.InputStream, out loai);
            if (anh == null)
            {
                loi = "Chọn ảnh JPEG hoặc PNG hợp lệ, cạnh dài tối đa 6000 px và dung lượng tối đa 5 MB sau khi xử lý.";
                return false;
            }

            var muc = new AnhThamChieu { TenTep = Guid.NewGuid(), LoaiNoiDung = loai, KichThuoc = anh.Length };
            string ten = t.FileName.Replace('\\', '/');
            ten = ten.Substring(ten.LastIndexOf('/') + 1);
            muc.TenGoc = ten.Length > 255 ? ten.Substring(0, 255) : ten;
            muc.DuongDan = DuongDanThamChieu(server, muc.TenTep, loai);
            Directory.CreateDirectory(Path.GetDirectoryName(muc.DuongDan));
            using (var tepLuu = new FileStream(muc.DuongDan, FileMode.CreateNew, FileAccess.Write))
            {
                daLuu.Add(muc);
                tepLuu.Write(anh, 0, anh.Length);
            }
        }
        return true;
    }

    public static string DuongDanThamChieu(HttpServerUtility server, Guid ma, string loai)
    {
        return server.MapPath("~/App_Data/Uploads/tham-chieu/" + ma.ToString("D") + (loai == "image/png" ? ".png" : ".jpg"));
    }

    public static string DuongDanTienDo(HttpServerUtility server, string ten)
    {
        return ten != null && TenAnhTienDo.IsMatch(ten) ? server.MapPath("~/App_Data/Uploads/tien-do/" + ten) : null;
    }

    public static byte[] MaHoaTienDo(HttpPostedFile tep, out string loai)
    {
        loai = null;
        return tep.ContentLength > 0 && tep.ContentLength <= GioiHanByte ? MaHoaLai(tep.InputStream, out loai) : null;
    }

    public static string DuongDanBanGiao(HttpServerUtility server, Guid ma, string loai)
    {
        return server.MapPath("~/App_Data/Uploads/ban-giao/" + ma.ToString("D") + DuoiAnh(loai));
    }

    public static string DuoiAnh(string loai)
    {
        return loai == "image/png" ? ".png" : ".jpg";
    }

    public static byte[] DongDauTienDo(Stream tep)
    {
        using (Image goc = Image.FromStream(tep, true, true))
        using (var anh = new Bitmap(goc))
        using (Graphics ve = Graphics.FromImage(anh))
        using (var chu = new Font(FontFamily.GenericSansSerif, Math.Max(10, anh.Width / 28f), FontStyle.Bold, GraphicsUnit.Pixel))
        using (var nen = new SolidBrush(Color.FromArgb(150, Color.Black)))
        using (var canh = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
        using (var ketQua = new MemoryStream())
        {
            float cao = Math.Min(anh.Height, chu.Height * 1.6f);
            var vung = new RectangleF(0, anh.Height - cao, anh.Width, cao);
            ve.FillRectangle(nen, vung);
            ve.DrawString("NaSmith • Tiến độ", chu, Brushes.White, vung, canh);
            anh.Save(ketQua, ImageFormat.Png);
            return ketQua.ToArray();
        }
    }

    public static byte[] MaHoaPortfolio(HttpPostedFile tep)
    {
        if (tep == null || tep.ContentLength <= 0 || tep.ContentLength > GioiHanByte) return null;
        string loai;
        return MaHoaLai(tep.InputStream, out loai, true);
    }

    private static byte[] MaHoaLai(Stream tep, out string loai, bool portfolio = false)
    {
        loai = null;
        byte[] dau = new byte[DauPng.Length];
        if (tep.Read(dau, 0, dau.Length) != dau.Length) return null;
        tep.Position = 0;
        bool png = dau.SequenceEqual(DauPng);
        if (!png && !dau.Take(DauJpeg.Length).SequenceEqual(DauJpeg)) return null;

        ImageFormat dinhDang = png ? ImageFormat.Png : ImageFormat.Jpeg;
        try
        {
            using (Image goc = Image.FromStream(tep, true, true))
            {
                if (goc.RawFormat.Guid != dinhDang.Guid || goc.Width > GioiHanCanh || goc.Height > GioiHanCanh)
                    return null;

                // Xoay theo EXIF trước khi bỏ metadata, để ảnh chụp dọc bằng điện thoại không bị nằm ngang.
                XoayTheoExif(goc);
                if (portfolio) return DongDauPortfolio(goc);
                PixelFormat mau = png ? PixelFormat.Format32bppArgb : PixelFormat.Format24bppRgb;
                using (var sach = new Bitmap(goc.Width, goc.Height, mau))
                using (Graphics ve = Graphics.FromImage(sach))
                using (var ketQua = new MemoryStream())
                {
                    // Vẽ theo điểm ảnh, không theo DPI: ảnh 72 dpi vẽ "unscaled" sẽ bị phóng to và cắt.
                    ve.DrawImage(goc, new Rectangle(0, 0, goc.Width, goc.Height));
                    sach.Save(ketQua, dinhDang);
                    if (ketQua.Length > GioiHanByte) return null;
                    loai = png ? "image/png" : "image/jpeg";
                    return ketQua.ToArray();
                }
            }
        }
        catch (ArgumentException) { return null; }
        catch (ExternalException) { return null; }
        catch (OutOfMemoryException) { return null; } // GDI+ báo lỗi này khi không giải mã được ảnh.
    }

    private static byte[] DongDauPortfolio(Image goc)
    {
        double tiLe = Math.Min(1.0, 1600.0 / Math.Max(goc.Width, goc.Height));
        int rong = Math.Max(1, (int)Math.Round(goc.Width * tiLe));
        int cao = Math.Max(1, (int)Math.Round(goc.Height * tiLe));
        using (var anh = new Bitmap(rong, cao, PixelFormat.Format24bppRgb))
        using (Graphics ve = Graphics.FromImage(anh))
        using (var chu = new Font(FontFamily.GenericSansSerif,
            Math.Max(1, Math.Min(cao / 3f, rong / 25f)), FontStyle.Bold, GraphicsUnit.Pixel))
        using (var nen = new SolidBrush(Color.FromArgb(150, Color.Black)))
        using (var canh = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
        using (var ketQua = new MemoryStream())
        {
            ve.Clear(Color.White);
            ve.InterpolationMode = InterpolationMode.HighQualityBicubic;
            ve.DrawImage(goc, new Rectangle(0, 0, rong, cao));
            float caoDau = Math.Min(cao, chu.Height * 1.6f);
            var vung = new RectangleF(0, cao - caoDau, rong, caoDau);
            ve.FillRectangle(nen, vung);
            ve.DrawString("Ảnh mẫu · NaSmith", chu, Brushes.White, vung, canh);
            anh.Save(ketQua, ImageFormat.Jpeg);
            return ketQua.ToArray();
        }
    }

    private static void XoayTheoExif(Image anh)
    {
        const int MaHuong = 0x0112;
        if (Array.IndexOf(anh.PropertyIdList, MaHuong) < 0) return;

        PropertyItem huong = anh.GetPropertyItem(MaHuong);
        if (huong.Value == null || huong.Value.Length < 2) return;

        switch (BitConverter.ToUInt16(huong.Value, 0))
        {
            case 2: anh.RotateFlip(RotateFlipType.RotateNoneFlipX); break;
            case 3: anh.RotateFlip(RotateFlipType.Rotate180FlipNone); break;
            case 4: anh.RotateFlip(RotateFlipType.Rotate180FlipX); break;
            case 5: anh.RotateFlip(RotateFlipType.Rotate90FlipX); break;
            case 6: anh.RotateFlip(RotateFlipType.Rotate90FlipNone); break;
            case 7: anh.RotateFlip(RotateFlipType.Rotate270FlipX); break;
            case 8: anh.RotateFlip(RotateFlipType.Rotate270FlipNone); break;
        }
    }
}
