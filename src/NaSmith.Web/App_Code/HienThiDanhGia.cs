using System;
using System.Globalization;
using System.Web.UI.WebControls;

public static class HienThiDanhGia
{
    public static string TrangThai(object trangThai, object daXoa)
    {
        if (daXoa is bool && (bool)daXoa) return "Đã xóa";
        switch (Convert.ToString(trangThai))
        {
            case "da_duyet": return "Đã duyệt";
            case "da_an": return "Đã ẩn";
            default: return "Chờ duyệt";
        }
    }

    public static string KieuTrangThai(object trangThai, object daXoa)
    {
        if (daXoa is bool && (bool)daXoa) return "admin-badge-muted";
        switch (Convert.ToString(trangThai))
        {
            case "da_duyet": return "admin-badge-ok";
            case "cho_duyet": return "admin-badge-warn";
            default: return "admin-badge-muted";
        }
    }

    public static string Nguon(object nguon)
    {
        switch (Convert.ToString(nguon))
        {
            case "khach": return "Khách đã đặt commission";
            case "admin": return "Quản trị nhập";
            default: return "Đánh giá mẫu";
        }
    }

    public static string Sao(object sao)
    {
        int diem = Convert.ToInt32(sao);
        return new string('★', diem) + new string('☆', 5 - diem);
    }

    public static void NapSoSao(DropDownList luaChon)
    {
        luaChon.Items.Add(new ListItem("Chọn số sao", ""));
        for (int sao = 5; sao >= 1; sao--)
        {
            string so = sao.ToString(CultureInfo.InvariantCulture);
            luaChon.Items.Add(new ListItem(so + " sao", so));
        }
    }

    public static string LoiNoiDung(string ten, string noiDung, string diem, out byte sao)
    {
        bool soSaoHopLe = byte.TryParse(diem, NumberStyles.None, CultureInfo.InvariantCulture, out sao)
            && sao >= 1 && sao <= 5;
        if (ten.Length == 0 || ten.Length > 80) return "Nhập tên hiển thị từ 1 đến 80 ký tự.";
        if (!soSaoHopLe) return "Chọn từ 1 đến 5 sao.";
        if (noiDung.Length < 10 || noiDung.Length > 1000) return "Nhập nhận xét từ 10 đến 1000 ký tự.";
        return null;
    }

    public static string UrlKhach(string ma)
    {
        return "~/DanhGiaDon.aspx?ma=" + ma;
    }

    public static string UrlQuanTri(object id)
    {
        return "~/Admin/DanhGiaSua.aspx?id=" + Convert.ToString(id, CultureInfo.InvariantCulture);
    }
}
