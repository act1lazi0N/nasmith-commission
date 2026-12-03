<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DanhMuc.aspx.cs" Inherits="QuanTriDanhMuc" Title="Danh mục | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <h1>Danh mục</h1>
        <a runat="server" href="~/Admin/DanhMucSua.aspx" class="button">Thêm danh mục</a>
    </header>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel runat="server" CssClass="admin-filters" DefaultButton="btn_loc">
        <div>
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
        <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
    </asp:Panel>
    <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách danh mục">
        <asp:GridView ID="gv_danh_muc" runat="server" AutoGenerateColumns="false" DataKeyNames="Id,PhienBan"
            CssClass="admin-table" GridLines="None" EmptyDataText="Không tìm thấy danh mục." OnRowCommand="XuLyDong">
            <Columns>
                <asp:BoundField DataField="ThuTu" HeaderText="Thứ tự" />
                <asp:BoundField DataField="Ten" HeaderText="Tên" />
                <asp:BoundField DataField="Ma" HeaderText="Mã" />
                <asp:BoundField DataField="MoTa" HeaderText="Mô tả" />
                <asp:BoundField DataField="SoGoi" HeaderText="Số gói" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><%#: (bool)Eval("HoatDong") ? "Hoạt động" : "Ẩn" %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="admin-row-actions">
                            <a href='<%#: ResolveUrl(UrlSua("DanhMuc", Eval("Id"))) %>'>Sửa</a>
                            <asp:Button runat="server" CssClass="admin-danger" Text="Xóa" CommandName="XoaDanhMuc"
                                OnClientClick="return confirm('Xóa danh mục này?');" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>
