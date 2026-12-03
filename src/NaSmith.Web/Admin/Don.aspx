<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="Don.aspx.cs" Inherits="QuanTriDonDanhSach" Title="Đơn commission | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Đơn commission</h1><p>Xử lý yêu cầu, chuyển khoản và tiến độ tranh.</p></div>
        <a runat="server" href="~/Admin/DonTao.aspx" class="button">Tạo hộ khách</a>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_thanh_cong" runat="server" Mode="Encode" /></p>

    <asp:Panel runat="server" CssClass="admin-filters admin-filters-four admin-order-filters" DefaultButton="btn_loc">
        <div>
            <asp:Label runat="server" AssociatedControlID="txt_tim" Text="Mã đơn, tiêu đề hoặc khách hàng" />
            <asp:TextBox ID="txt_tim" runat="server" MaxLength="120" CssClass="field-control" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Trạng thái" />
            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_luu_tru" Text="Lưu trữ" />
            <asp:DropDownList ID="ddl_luu_tru" runat="server" CssClass="field-control">
                <asp:ListItem Value="0">Chưa lưu trữ</asp:ListItem>
                <asp:ListItem Value="1">Đã lưu trữ</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="admin-actions admin-filter-actions">
            <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
            <a runat="server" href="~/Admin/Don.aspx">Xóa lọc</a>
        </div>
    </asp:Panel>
    <asp:PlaceHolder ID="ph_ket_qua" runat="server" Visible="false">
        <p class="admin-count"><asp:Literal ID="lit_so_ket_qua" runat="server" Mode="Encode" /></p>
        <asp:PlaceHolder ID="ph_bang" runat="server" Visible="false">
            <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách đơn commission">
                <table class="admin-table admin-order-table">
                    <thead><tr>
                        <th scope="col">Mã và tiêu đề</th><th scope="col">Khách hàng</th><th scope="col">Trạng thái</th>
                        <th scope="col" class="admin-number">Tổng tiền</th><th scope="col">Ngày tạo</th>
                        <th scope="col" class="admin-actions-cell">Thao tác</th>
                    </tr></thead>
                    <tbody>
                        <asp:Repeater ID="rpt_don" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <th scope="row" class="admin-name"><%#: Eval("Ma") %><small><%#: Eval("TieuDe") %></small></th>
                                    <td><%#: Eval("HoTen") %><small class="admin-email"><%#: Eval("Email") %></small></td>
                                    <td class="admin-nowrap"><span class="<%#: HienThiDon.LopTrangThai(Eval("TrangThai")) %>"><%#: HienThiDon.TrangThai(Eval("TrangThai")) %></span></td>
                                    <td class="admin-number"><%#: HienThiGoi.Gia(Eval("TongTien")) %></td>
                                    <td class="admin-nowrap"><%#: HienThiDon.NgayGio(Eval("NgayTao")) %></td>
                                    <td class="admin-actions-cell">
                                        <div class="admin-row-actions">
                                            <asp:HyperLink runat="server" NavigateUrl='<%# HienThiDon.ChiTietQuanTri(Eval("Ma")) %>' Text='<%# LuuTru ? "Xem" : "Sửa" %>' />
                                            <asp:HyperLink runat="server" CssClass="admin-danger" Text="Xóa"
                                                NavigateUrl='<%# HienThiDon.ChiTietQuanTri(Eval("Ma")) + "&xoa=1" %>'
                                                Visible='<%# !LuuTru && (string)Eval("TrangThai") == "da_huy" %>' />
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
                <h2>Không có đơn phù hợp</h2>
                <a runat="server" href="~/Admin/Don.aspx" class="button button-secondary">Xóa lọc</a>
            </section>
        </asp:PlaceHolder>
        <asp:Panel ID="pnl_trang" runat="server" CssClass="admin-actions admin-pager" Visible="false">
            <asp:HyperLink ID="lnk_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" />
            <asp:Literal ID="lit_trang" runat="server" Mode="Encode" />
            <asp:HyperLink ID="lnk_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" />
        </asp:Panel>
    </asp:PlaceHolder>
</asp:Content>
