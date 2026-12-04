<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DanhMuc.aspx.cs" Inherits="QuanTriDanhMuc" Title="Danh mục | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Danh mục</h1><p>Sắp xếp các nhóm gói xuất hiện trong bảng giá.</p></div>
        <a runat="server" href="~/Admin/DanhMucSua.aspx" class="button">Thêm danh mục</a>
    </header>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel ID="pnl_xac_nhan" runat="server" CssClass="admin-danger-zone" Visible="false">
        <h2>Xóa danh mục</h2>
        <p><strong><asp:Literal ID="lit_ten_xoa" runat="server" Mode="Encode" /></strong></p>
        <p><asp:Literal ID="lit_hau_qua" runat="server" Mode="Encode" /></p>
        <div class="admin-actions">
            <asp:Button ID="btn_xoa" runat="server" CssClass="button button-danger" Text="Xóa danh mục" OnClick="Xoa" />
            <asp:Button ID="btn_huy" runat="server" CssClass="button button-secondary" Text="Hủy" OnClick="HuyXoa" />
        </div>
    </asp:Panel>
    <asp:Panel runat="server" CssClass="admin-filters admin-filters-two" DefaultButton="btn_loc">
        <div class="admin-search">
            <asp:Label runat="server" AssociatedControlID="txt_tim" Text="Tìm theo tên" />
            <asp:TextBox ID="txt_tim" runat="server" CssClass="field-control" MaxLength="100" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Trạng thái" />
            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control">
                <asp:ListItem Value="">Tất cả</asp:ListItem>
                <asp:ListItem Value="1">Hoạt động</asp:ListItem>
                <asp:ListItem Value="0">Ẩn</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="admin-actions admin-filter-actions">
            <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
            <a runat="server" href="~/Admin/DanhMuc.aspx">Xóa lọc</a>
        </div>
    </asp:Panel>
    <p class="admin-count" role="status"><asp:Literal ID="lit_so_ket_qua" runat="server" Mode="Encode" /></p>
    <div id="khung_bang" runat="server" class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách danh mục" visible="false">
        <asp:GridView ID="gv_danh_muc" runat="server" AutoGenerateColumns="false" DataKeyNames="Id,PhienBan,Ten,SoGoi"
            CssClass="admin-table admin-category-table" GridLines="None" OnRowCommand="XuLyDong">
            <Columns>
                <asp:BoundField DataField="ThuTu" HeaderText="Thứ tự" HeaderStyle-CssClass="admin-number" ItemStyle-CssClass="admin-number" />
                <asp:BoundField DataField="Ten" HeaderText="Tên" ItemStyle-CssClass="admin-name" />
                <asp:BoundField DataField="Ma" HeaderText="Mã" />
                <asp:BoundField DataField="MoTa" HeaderText="Mô tả" />
                <asp:BoundField DataField="SoGoi" HeaderText="Số gói" HeaderStyle-CssClass="admin-number" ItemStyle-CssClass="admin-number" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><span class='admin-badge <%#: (bool)Eval("HoatDong") ? "admin-badge-ok" : "admin-badge-muted" %>'><%#: (bool)Eval("HoatDong") ? "Hoạt động" : "Ẩn" %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" HeaderStyle-CssClass="admin-actions-cell">
                    <ItemTemplate>
                        <div class="admin-row-actions">
                            <a href='<%#: ResolveUrl(UrlSua("DanhMuc", Eval("Id"))) %>'>Sửa</a>
                            <asp:Button runat="server" CssClass="admin-danger" Text="Xóa" CommandName="HoiXoa" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
    <asp:PlaceHolder ID="ph_trong" runat="server" Visible="false">
        <section class="admin-empty">
            <h2>Không tìm thấy danh mục</h2>
            <p>Xóa bộ lọc để xem lại danh sách hoặc tạo danh mục mới.</p>
            <a runat="server" href="~/Admin/DanhMuc.aspx" class="button button-secondary">Xóa lọc</a>
        </section>
    </asp:PlaceHolder>
</asp:Content>
