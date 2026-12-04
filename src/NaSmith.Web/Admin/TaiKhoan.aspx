<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="TaiKhoan.aspx.cs" Inherits="QuanTriTaiKhoan" Title="Quản trị tài khoản | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Tài khoản</h1><p>Quản lý hồ sơ, vai trò và quyền đăng nhập.</p></div>
        <a runat="server" href="~/Admin/TaiKhoanSua.aspx" class="button">Thêm tài khoản</a>
    </header>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel runat="server" CssClass="admin-filters admin-filters-four" DefaultButton="btn_loc">
        <div class="admin-search">
            <asp:Label runat="server" AssociatedControlID="txt_tim" Text="Tìm tên, email hoặc SĐT" />
            <asp:TextBox ID="txt_tim" runat="server" CssClass="field-control" MaxLength="254" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_vai_tro" Text="Vai trò" />
            <asp:DropDownList ID="ddl_vai_tro" runat="server" CssClass="field-control">
                <asp:ListItem Value="">Tất cả</asp:ListItem>
                <asp:ListItem Value="khach">Khách hàng</asp:ListItem>
                <asp:ListItem Value="staff">Nhân viên</asp:ListItem>
                <asp:ListItem Value="admin">Quản trị viên</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Trạng thái" />
            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control">
                <asp:ListItem Value="">Chưa xóa</asp:ListItem>
                <asp:ListItem Value="hoat_dong">Hoạt động</asp:ListItem>
                <asp:ListItem Value="khoa">Đã khóa</asp:ListItem>
                <asp:ListItem Value="da_xoa">Đã xóa</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_sap_xep" Text="Sắp xếp" />
            <asp:DropDownList ID="ddl_sap_xep" runat="server" CssClass="field-control">
                <asp:ListItem Value="moi">Mới nhất</asp:ListItem>
                <asp:ListItem Value="cu">Cũ nhất</asp:ListItem>
                <asp:ListItem Value="ten">Tên A–Z</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="admin-actions admin-filter-actions">
            <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
            <a runat="server" href="~/Admin/TaiKhoan.aspx">Xóa lọc</a>
        </div>
    </asp:Panel>
    <p class="admin-count" role="status"><asp:Literal ID="lit_so_ket_qua" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_bang" runat="server" Visible="false">
        <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách tài khoản">
            <table class="admin-table admin-account-table">
                <thead><tr>
                    <th scope="col">Họ và tên</th><th scope="col">Email</th><th scope="col">Số điện thoại</th>
                    <th scope="col">Vai trò</th><th scope="col">Trạng thái</th>
                    <th scope="col" class="admin-number">Số đơn</th><th scope="col">Ngày tạo</th>
                    <th scope="col" class="admin-actions-cell">Thao tác</th>
                </tr></thead>
                <tbody>
                    <asp:Repeater ID="rpt_tai_khoan" runat="server">
                        <ItemTemplate>
                            <tr>
                                <th scope="row" class="admin-name">
                                    <%#: Eval("HoTen") %>
                                    <asp:PlaceHolder runat="server" Visible='<%# LaCuaToi(Eval("Id")) %>'><small>Bạn</small></asp:PlaceHolder>
                                </th>
                                <td class="admin-email"><%#: Eval("Email") %></td>
                                <td class="admin-nowrap"><%#: Eval("DienThoai") %></td>
                                <td><span class="admin-badge admin-badge-muted"><%#: XacThucTaiKhoan.TenVaiTro((string)Eval("VaiTro")) %></span></td>
                                <td><span class="admin-badge <%#: KieuTrangThai((bool)Eval("HoatDong"), (bool)Eval("DaXoa")) %>"><%#: TenTrangThai((bool)Eval("HoatDong"), (bool)Eval("DaXoa")) %></span></td>
                                <td class="admin-number"><%#: Eval("SoDon") %></td>
                                <td class="admin-nowrap"><%#: Ngay(Eval("NgayTao")) %></td>
                                <td class="admin-actions-cell">
                                    <div class="admin-row-actions">
                                        <asp:HyperLink runat="server" NavigateUrl='<%# UrlSua("TaiKhoan", Eval("Id")) %>'
                                            Text='<%# (bool)Eval("DaXoa") ? "Xem" : "Sửa" %>' />
                                        <asp:HyperLink runat="server" CssClass="button button-secondary admin-row-button"
                                            Visible='<%# CoTheDoiTrangThai(Eval("Id"), Eval("VaiTro"), Eval("HoatDong"), Eval("DaXoa"), Eval("SoAdminHoatDong")) %>'
                                            NavigateUrl='<%# UrlXacNhan(Eval("Id"), (bool)Eval("HoatDong") ? "khoa" : "mo") %>'
                                            Text='<%# (bool)Eval("HoatDong") ? "Khóa" : "Mở khóa" %>' />
                                        <asp:HyperLink runat="server" CssClass="admin-danger"
                                            Visible='<%# (int)Eval("SoDonMo") == 0 && CoTheDoiTrangThai(Eval("Id"), Eval("VaiTro"), Eval("HoatDong"), Eval("DaXoa"), Eval("SoAdminHoatDong")) %>'
                                            NavigateUrl='<%# UrlXacNhan(Eval("Id"), "xoa") %>' Text="Xóa" />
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
            <h2>Không tìm thấy tài khoản</h2>
            <p>Thử xóa bộ lọc để xem lại các tài khoản chưa xóa.</p>
            <a runat="server" href="~/Admin/TaiKhoan.aspx" class="button button-secondary">Xóa lọc</a>
        </section>
    </asp:PlaceHolder>
    <asp:Panel ID="pnl_trang" runat="server" CssClass="admin-actions admin-pager" Visible="false">
        <asp:Button ID="btn_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" OnClick="TrangTruoc" />
        <asp:Literal ID="lit_trang" runat="server" Mode="Encode" />
        <asp:Button ID="btn_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" OnClick="TrangSau" />
    </asp:Panel>
</asp:Content>
