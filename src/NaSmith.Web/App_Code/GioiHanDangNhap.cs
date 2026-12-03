using System;
using System.Web;
using System.Web.Caching;

public static class GioiHanDangNhap
{
    private const string TienTo = "NaSmith.DangNhap.";
    private static readonly object DongBo = new object();

    public static bool ChoPhepNguon(string diaChiIp)
    {
        return ThuTang(TienTo + "ip." + diaChiIp, 40);
    }

    public static bool ChoPhepTaiKhoan(string khoa)
    {
        return ThuTang(TienTo + "tk." + khoa, 10);
    }

    private static bool ThuTang(string khoa, int gioiHan)
    {
        lock (DongBo)
        {
            var luot = HttpRuntime.Cache[khoa] as LuotThu;
            if (luot == null)
            {
                luot = new LuotThu();
                HttpRuntime.Cache.Insert(khoa, luot, null, DateTime.UtcNow.AddMinutes(5), Cache.NoSlidingExpiration);
            }

            if (luot.SoLan >= gioiHan)
                return false;

            luot.SoLan++;
            return true;
        }
    }

    private sealed class LuotThu
    {
        public int SoLan;
    }
}
