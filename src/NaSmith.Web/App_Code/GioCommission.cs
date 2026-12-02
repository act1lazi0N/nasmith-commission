using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Globalization;
using System.Linq;
using System.Web.SessionState;

public static class GioCommission
{
    private const string Khoa = "NaSmith.Gio";
    public const int SoDongToiDa = 6;

    public static List<DongGioCommission> Lay(HttpSessionState phien)
    {
        return phien[Khoa] as List<DongGioCommission> ?? new List<DongGioCommission>();
    }

    public static void Luu(HttpSessionState phien, List<DongGioCommission> gio)
    {
        if (gio.Count == 0)
            phien.Remove(Khoa);
        else
            phien[Khoa] = gio;
    }

    public static bool ThuDocTuyChon(NameValueCollection form, IEnumerable<TuyChonTrongGio> tuyChon,
        out Dictionary<int, int> soLuong)
    {
        soLuong = new Dictionary<int, int>();
        var hopLe = tuyChon.ToDictionary(tc => MaTruong(tc.Id), StringComparer.Ordinal);

        foreach (string ten in form.AllKeys)
        {
            if (ten == null || !ten.StartsWith("tc_", StringComparison.OrdinalIgnoreCase))
                continue;

            TuyChonTrongGio tc;
            string[] giaTri = form.GetValues(ten);
            int sl;
            if (!hopLe.TryGetValue(ten, out tc) || giaTri.Length != 1 || giaTri[0] == null
                || !giaTri[0].All(chuSo => chuSo >= '0' && chuSo <= '9')
                || !int.TryParse(giaTri[0], NumberStyles.None, CultureInfo.InvariantCulture, out sl)
                || sl > tc.SoLuongToiDa)
                return false;

            if (sl > 0)
                soLuong.Add(tc.Id, sl);
        }
        return true;
    }

    public static string MaTruong(int id)
    {
        return "tc_" + id.ToString(CultureInfo.InvariantCulture);
    }
}

[Serializable]
public class DongGioCommission
{
    public Guid Ma { get; set; }
    public int GoiId { get; set; }
    public string TenLuu { get; set; }
    public Dictionary<int, int> TuyChon { get; set; }
}
