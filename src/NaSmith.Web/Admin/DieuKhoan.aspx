<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DieuKhoan.aspx.cs" Inherits="QuanTriDieuKhoan" Title="Quản trị điều khoản | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Điều khoản dịch vụ</h1><p>Quản lý bản nháp, phiên bản đang áp dụng và các phiên bản đã công bố.</p></div>
        <a runat="server" href="~/Admin/DieuKhoanSua.aspx" class="button">Tạo bản nháp</a>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Phiên bản điều khoản">
        <table class="admin-table admin-category-table">
            <thead><tr><th scope="col">Phiên bản</th><th scope="col">Trạng thái</th><th scope="col">Ngày hiệu lực</th>
                <th scope="col" class="admin-actions-cell">Thao tác</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rpt_ban" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <tr>
                            <th scope="row" class="admin-name"><%#: Eval("PhienBan") %><small><%#: Eval("TieuDe") %></small></th>
                            <td class="admin-nowrap"><span class="admin-badge <%#: (string)Eval("TrangThai") == "ap_dung" ? "admin-badge-ok" : "admin-badge-muted" %>"><%#: TenTrangThai(Eval("TrangThai")) %></span></td>
                            <td class="admin-nowrap"><%#: (string)Eval("TrangThai") == "nhap" ? "—" : HienThiDon.Ngay(Eval("NgayHieuLuc")) %></td>
                            <td class="admin-actions-cell"><div class="admin-row-actions">
                                <asp:HyperLink runat="server" NavigateUrl='<%# UrlSua(Eval("Id")) %>' Text="Sửa" Visible='<%# (string)Eval("TrangThai") == "nhap" %>' />
                                <asp:HyperLink runat="server" NavigateUrl='<%# UrlSua(Eval("Id")) + "&action=ap" %>' Text="Áp dụng" Visible='<%# (string)Eval("TrangThai") == "nhap" %>' />
                                <asp:HyperLink runat="server" NavigateUrl='<%# UrlSua(Eval("Id")) + "&action=xoa" %>' Text="Xóa" CssClass="admin-danger" Visible='<%# (string)Eval("TrangThai") == "nhap" %>' />
                                <asp:HyperLink runat="server" NavigateUrl='<%# HienThiDon.DieuKhoan(Eval("Id")) %>' Text="Xem" Visible='<%# (string)Eval("TrangThai") != "nhap" %>' />
                            </div></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>
</asp:Content>
