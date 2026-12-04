using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;

public static class HienThiDon
{
    private static readonly CultureInfo VietNam = CultureInfo.GetCultureInfo("vi-VN");
    private static readonly TimeZoneInfo MuiGio = TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time");
    private static readonly Regex MauMa = new Regex(@"\ANS[0-9]{6}\z", RegexOptions.CultureInvariant);
    private static readonly string[] BuocChinh = {
        "cho_xac_nhan", "cho_dat_coc", "dang_phac_thao", "cho_duyet_phac_thao",
        "dang_hoan_thien", "cho_thanh_toan", "da_giao"
    };
    private static readonly IDictionary<string, string> Nhan = new Dictionary<string, string>
    {
        { "cho_xac_nhan", "Chờ xác nhận" },
        { "cho_dat_coc", "Chờ đặt cọc" },
        { "dang_phac_thao", "Đang phác thảo" },
        { "cho_duyet_phac_thao", "Chờ duyệt phác thảo" },
        { "dang_hoan_thien", "Đang hoàn thiện" },
        { "cho_thanh_toan", "Chờ thanh toán" },
        { "da_giao", "Đã giao" },
        { "tu_choi", "Từ chối" },
        { "da_huy", "Đã hủy" }
    };

    public static bool MaHopLe(string ma)
    {
        return ma != null && MauMa.IsMatch(ma);
    }

    public static string TrangThai(object trangThai)
    {
        return Nhan[Convert.ToString(trangThai)];
    }

    public static IEnumerable<string> MaTrangThai
    {
        get { return Nhan.Keys; }
    }

    public static string ChiTietQuanTri(object ma)
    {
        return "~/Admin/DonSua.aspx?ma=" + Convert.ToString(ma);
    }

    public static string LopTrangThai(object trangThai)
    {
        switch (Convert.ToString(trangThai))
        {
            case "da_giao": return "order-status order-status-ok";
            case "tu_choi":
            case "da_huy": return "order-status order-status-stopped";
            case "cho_dat_coc":
            case "cho_duyet_phac_thao":
            case "cho_thanh_toan": return "order-status order-status-wait";
            default: return "order-status";
        }
    }

    public static object CacBuoc(string hienTai, IDictionary<string, DateTime> lichSu)
    {
        return BuocChinh.Select(buoc => new
        {
            Ten = TrangThai(buoc),
            HienTai = buoc == hienTai,
            DaQua = lichSu.ContainsKey(buoc),
            ThoiDiem = lichSu.ContainsKey(buoc) ? NgayGio(lichSu[buoc]) : ""
        }).ToArray();
    }

    public static DateTime HomNay
    {
        get { return TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, MuiGio).Date; }
    }

    public static string NgayGio(object utc)
    {
        DateTime ngay = DateTime.SpecifyKind(Convert.ToDateTime(utc), DateTimeKind.Utc);
        return TimeZoneInfo.ConvertTimeFromUtc(ngay, MuiGio).ToString("dd/MM/yyyy HH:mm", VietNam);
    }

    public static string Ngay(object ngay)
    {
        return Convert.ToDateTime(ngay).ToString("dd/MM/yyyy", VietNam);
    }

    public static string ChiTiet(object ma)
    {
        return "~/ChiTietDon.aspx?ma=" + Convert.ToString(ma);
    }

    public static string DieuKhoan(object id)
    {
        return "~/DieuKhoan.aspx?id=" + Convert.ToInt32(id).ToString(CultureInfo.InvariantCulture);
    }

    public static string Anh(object id, bool tienDo = false)
    {
        return "~/AnhThamChieu.ashx?id=" + Convert.ToInt32(id).ToString(CultureInfo.InvariantCulture)
            + (tienDo ? "&tienDo=1" : "");
    }

    public static string TepBanGiao(object id)
    {
        return "~/TaiFile.ashx?id=" + Convert.ToInt32(id).ToString(CultureInfo.InvariantCulture);
    }
}
