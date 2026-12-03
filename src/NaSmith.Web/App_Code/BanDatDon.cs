using System;
using System.Collections.Generic;
using System.Linq;

[Serializable]
public sealed class BanDatDon
{
    public const string Khoa = "NaSmith.DatDon";

    public Guid MaYeuCau { get; set; }
    public int TaiKhoanId { get; set; }
    public int DieuKhoanId { get; set; }
    public decimal Tong { get; set; }
    public List<DongGioCommission> Dong { get; set; }
    public string DauGio { get; set; }

    public static string Dau(IEnumerable<DongGioCommission> gio)
    {
        return string.Join("|", gio.Select(dong => dong.Ma.ToString("D") + ":" + dong.GoiId + ":"
            + string.Join(",", dong.TuyChon.OrderBy(tc => tc.Key).Select(tc => tc.Key + "=" + tc.Value))));
    }
}
