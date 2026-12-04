<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DanhGia.aspx.cs" Inherits="QuanTriDanhGia" Title="Quản trị đánh giá | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Đánh giá</h1><p>Duyệt và quản lý đánh giá xuất hiện trên website.</p></div>
        <a id="lnk_them" runat="server" href="~/Admin/DanhGiaSua.aspx" class="button" visible="false">Thêm đánh giá</a>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_thong_bao" runat="server" Mode="Encode" /></p>

    <asp:Panel runat="server" CssClass="admin-filters admin-filters-two" DefaultButton="btn_loc">
        <div class="admin-search">
            <asp:Label runat="server" AssociatedControlID="txt_tim" Text="Tên, gói hoặc nội dung" />
            <asp:TextBox ID="txt_tim" runat="server" CssClass="field-control" MaxLength="120" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Trạng thái" />
            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control">
                <asp:ListItem Value="">Đang quản lý</asp:ListItem>
                <asp:ListItem Value="cho_duyet">Chờ duyệt</asp:ListItem>
                <asp:ListItem Value="da_duyet">Đã duyệt</asp:ListItem>
                <asp:ListItem Value="da_an">Đã ẩn</asp:ListItem>
                <asp:ListItem Value="da_xoa">Đã xóa</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="admin-actions admin-filter-actions">
            <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
            <a runat="server" href="~/Admin/DanhGia.aspx">Xóa lọc</a>
        </div>
    </asp:Panel>

    <p class="admin-count"><asp:Literal ID="lit_so_ket_qua" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_bang" runat="server" Visible="false">
        <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách đánh giá">
            <table class="admin-table admin-review-table">
                <thead><tr>
                    <th scope="col">Đánh giá</th><th scope="col">Gói commission</th>
                    <th scope="col" class="admin-number">Điểm</th><th scope="col">Trạng thái</th><th scope="col">Ngày gửi</th>
                    <th scope="col" class="admin-actions-cell">Thao tác</th>
                </tr></thead>
                <tbody>
                    <asp:Repeater ID="rpt_danh_gia" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <tr>
                                <th scope="row" class="admin-name">
                                    <%#: Eval("TenHienThi") %>
                                    <small><%#: HienThiDanhGia.Nguon(Eval("Nguon")) %></small>
                                    <small class="review-excerpt"><%#: Eval("NoiDung") %></small>
                                </th>
                                <td><%#: Eval("TenGoi") %></td>
                                <td class="admin-number"><%#: Eval("SoSao") %>/5</td>
                                <td><span class="admin-badge <%#: HienThiDanhGia.KieuTrangThai(Eval("TrangThai"), Eval("DaXoa")) %>"><%#: HienThiDanhGia.TrangThai(Eval("TrangThai"), Eval("DaXoa")) %></span></td>
                                <td class="admin-nowrap"><%#: HienThiDon.NgayGio(Eval("NgayTao")) %></td>
                                <td class="admin-actions-cell">
                                    <div class="admin-row-actions">
                                        <asp:HyperLink runat="server" NavigateUrl='<%# HienThiDanhGia.UrlQuanTri(Eval("Id")) %>'
                                            Text='<%# (bool)Eval("DaXoa") ? "Xem" : LaAdmin ? "Sửa" : "Xử lý" %>' />
                                        <asp:HyperLink runat="server" CssClass="admin-danger" Text="Xóa"
                                            Visible='<%# LaAdmin && !(bool)Eval("DaXoa") %>'
                                            NavigateUrl='<%# HienThiDanhGia.UrlQuanTri(Eval("Id")) + "&xoa=1" %>' />
                                    </div>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="ph_trong" runat="server" Visible="false">
        <section class="admin-empty">
            <h2>Không có đánh giá phù hợp</h2>
            <a runat="server" href="~/Admin/DanhGia.aspx" class="button button-secondary">Xóa lọc</a>
        </section>
    </asp:PlaceHolder>
    <asp:Panel ID="pnl_trang" runat="server" CssClass="admin-actions admin-pager" Visible="false">
        <asp:HyperLink ID="lnk_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" />
        <asp:Literal ID="lit_trang" runat="server" Mode="Encode" />
        <asp:HyperLink ID="lnk_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" />
    </asp:Panel>
</asp:Content>
