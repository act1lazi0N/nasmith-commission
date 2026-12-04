using System;
using System.Globalization;
using System.Text.RegularExpressions;

public static class HienThiGoi
{
    private static readonly CultureInfo TiengViet = CultureInfo.GetCultureInfo("vi-VN");
    private static readonly Regex TepAnh = new Regex(@"\A[a-z0-9-]+\.jpg\z", RegexOptions.CultureInvariant);
    private static readonly Regex TepTaiLen = new Regex(
        @"\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.jpg\z",
        RegexOptions.CultureInvariant);

    public static string Gia(object gia)
    {
        return Convert.ToDecimal(gia).ToString("N0", TiengViet) + " ₫";
    }

    public static string Slot(object slot)
    {
        int con = Convert.ToInt32(slot);
        return con == 0 ? "Hết slot" : "Còn " + con + " slot";
    }

    public static string Anh(object tenTep)
    {
        string ten = Convert.ToString(tenTep);
        if (LaAnhTaiLen(ten)) return "~/Images/portfolio/tai-len/" + ten;
        return TepAnh.IsMatch(ten) ? "~/Images/portfolio/" + ten : "";
    }

    public static bool LaAnhTaiLen(string tenTep)
    {
        return tenTep != null && TepTaiLen.IsMatch(tenTep);
    }

    public static string ChiTiet(object id)
    {
        return "~/ChiTietGoi.aspx?id=" + Convert.ToInt32(id).ToString(CultureInfo.InvariantCulture);
    }

    public static string DanhMuc(object id)
    {
        return "~/BangGia.aspx?danhmuc=" + Convert.ToInt32(id).ToString(CultureInfo.InvariantCulture);
    }

    public static string Nguon(object url)
    {
        Uri diaChi;
        return Uri.TryCreate(Convert.ToString(url), UriKind.Absolute, out diaChi)
            && diaChi.Scheme == Uri.UriSchemeHttps ? diaChi.AbsoluteUri : "";
    }
}
