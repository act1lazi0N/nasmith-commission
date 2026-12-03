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

    // Khi có lỗi, số lượng hợp lệ chỉ dùng để điền lại biểu mẫu.
    public static bool ThuDocTuyChon(NameValueCollection form, IEnumerable<TuyChonTrongGio> tuyChon,
        out Dictionary<int, int> soLuong)
    {
        soLuong = new Dictionary<int, int>();
        var hopLe = tuyChon.ToDictionary(tc => MaTruong(tc.Id), StringComparer.Ordinal);
        bool tatCaHopLe = true;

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
            {
                tatCaHopLe = false;
                continue;
            }

            if (sl > 0)
                soLuong.Add(tc.Id, sl);
        }
        return tatCaHopLe;
    }

    public static string MaTruong(int id)
    {
        return "tc_" + id.ToString(CultureInfo.InvariantCulture);
    }

    public static HashSet<Guid> CacDongTinhTien(IEnumerable<DongGioCommission> gio, IDictionary<int, GoiTrongGio> bangGia)
    {
        return new HashSet<Guid>(gio.GroupBy(dong => dong.GoiId)
            .Where(nhom => bangGia.ContainsKey(nhom.Key))
            .SelectMany(nhom => nhom.Take(bangGia[nhom.Key].SlotCon))
            .Select(dong => dong.Ma));
    }

    public static decimal CapNhatTuyChon(DongGioCommission dong, GoiTrongGio goi, List<string> canhBao)
    {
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

        if (canhBao != null)
        {
            if (hienHanh.Count < dong.TuyChon.Count)
                canhBao.Add("Đã bỏ tùy chọn ngừng cung cấp.");
            if (daGiam)
                canhBao.Add("Đã giảm số lượng tùy chọn theo giới hạn hiện hành.");
        }
        dong.TuyChon = hienHanh;
        return phuPhi;
    }

    public static int SoLuongCua(DongGioCommission dong, int tuyChonId)
    {
        int sl;
        return dong.TuyChon.TryGetValue(tuyChonId, out sl) ? sl : 0;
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
