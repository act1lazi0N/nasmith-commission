using System;
using System.Collections.Specialized;
using System.Globalization;
using System.Web;

public sealed class BoLocGoi
{
    public string TuKhoa { get; private set; }
    public int? DanhMucId { get; private set; }
    public decimal? GiaTu { get; private set; }
    public decimal? GiaDen { get; private set; }
    public string SapXep { get; private set; }
    public int Trang { get; private set; }

    public static BoLocGoi Doc(NameValueCollection query)
    {
        var loc = new BoLocGoi
        {
            TuKhoa = (query["q"] ?? "").Trim(),
            DanhMucId = DocSoNguyen(query["danhmuc"], "Danh mục"),
            GiaTu = DocGia(query["min"]),
            GiaDen = DocGia(query["max"]),
            SapXep = string.IsNullOrEmpty(query["sort"]) ? "moi" : query["sort"],
            Trang = DocSoNguyen(query["page"], "Trang") ?? 1
        };

        if (loc.TuKhoa.Length > 100)
            throw new FormatException("Từ khóa tối đa 100 ký tự.");
        if (loc.GiaTu > loc.GiaDen)
            throw new FormatException("Giá tối thiểu phải nhỏ hơn hoặc bằng giá tối đa.");
        if (loc.SapXep != "moi" && loc.SapXep != "gia_tang" && loc.SapXep != "gia_giam")
            throw new FormatException("Kiểu sắp xếp không hợp lệ.");

        return loc;
    }

    public string DiaChi(int trang)
    {
        NameValueCollection query = HttpUtility.ParseQueryString("");
        if (TuKhoa.Length > 0) query["q"] = TuKhoa;
        if (DanhMucId.HasValue) query["danhmuc"] = DanhMucId.Value.ToString(CultureInfo.InvariantCulture);
        if (GiaTu.HasValue) query["min"] = GiaTu.Value.ToString(CultureInfo.InvariantCulture);
        if (GiaDen.HasValue) query["max"] = GiaDen.Value.ToString(CultureInfo.InvariantCulture);
        if (SapXep != "moi") query["sort"] = SapXep;
        if (trang > 1) query["page"] = trang.ToString(CultureInfo.InvariantCulture);
        return "~/BangGia.aspx" + (query.Count == 0 ? "" : "?" + query.ToString());
    }

    private static int? DocSoNguyen(string giaTri, string ten)
    {
        if (string.IsNullOrEmpty(giaTri)) return null;
        int so;
        if (!int.TryParse(giaTri, NumberStyles.None, CultureInfo.InvariantCulture, out so) || so < 1)
            throw new FormatException(ten + " phải là số nguyên dương.");
        return so;
    }

    private static decimal? DocGia(string giaTri)
    {
        if (string.IsNullOrWhiteSpace(giaTri)) return null;
        decimal gia;
        if (!decimal.TryParse(giaTri.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out gia) || gia > 1000000000000m)
            throw new FormatException("Giá phải là số nguyên từ 0 đến 1.000.000.000.000 đồng.");
        return gia;
    }
}
