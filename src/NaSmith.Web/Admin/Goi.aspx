<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="Goi.aspx.cs" Inherits="QuanTriGoi" Title="Gói commission | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1>Gói commission</h1><p>Quản lý gói, giá, slot và ảnh trong bảng giá.</p></div>
        <a id="lnk_them" runat="server" href="~/Admin/GoiSua.aspx" class="button">Thêm gói</a>
    </header>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel ID="pnl_xac_nhan" runat="server" CssClass="admin-danger-zone" Visible="false">
        <h2>Xóa gói commission</h2>
        <p><strong><asp:Literal ID="lit_ten_xoa" runat="server" Mode="Encode" /></strong></p>
        <p>Gói sẽ biến mất khỏi bảng giá. Đơn hiện có vẫn giữ tên và mức giá tại thời điểm đặt.</p>
        <p class="admin-note"><asp:Literal ID="lit_don_mo" runat="server" Mode="Encode" /></p>
        <div class="admin-actions">
            <asp:Button ID="btn_xoa" runat="server" CssClass="button button-danger" Text="Xóa gói" OnClick="Xoa" />
            <asp:Button ID="btn_huy" runat="server" CssClass="button button-secondary" Text="Hủy" OnClick="HuyXoa" />
        </div>
    </asp:Panel>
    <asp:Panel runat="server" CssClass="admin-filters admin-filters-four" DefaultButton="btn_loc">
        <div class="admin-search">
            <asp:Label runat="server" AssociatedControlID="txt_tim" Text="Tìm theo tên hoặc mã" />
            <asp:TextBox ID="txt_tim" runat="server" CssClass="field-control" MaxLength="120" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_danh_muc" Text="Danh mục" />
            <asp:DropDownList ID="ddl_danh_muc" runat="server" CssClass="field-control" />
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Trạng thái" />
            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control">
                <asp:ListItem Value="">Tất cả</asp:ListItem>
                <asp:ListItem Value="hien_thi">Hiển thị, còn slot</asp:ListItem>
                <asp:ListItem Value="an">Ẩn</asp:ListItem>
                <asp:ListItem Value="het_slot">Hết slot</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div>
            <asp:Label runat="server" AssociatedControlID="ddl_sap_xep" Text="Sắp xếp" />
            <asp:DropDownList ID="ddl_sap_xep" runat="server" CssClass="field-control">
                <asp:ListItem Value="moi">Mới nhất</asp:ListItem>
                <asp:ListItem Value="ten">Tên A–Z</asp:ListItem>
                <asp:ListItem Value="gia_tang">Giá tăng dần</asp:ListItem>
                <asp:ListItem Value="gia_giam">Giá giảm dần</asp:ListItem>
                <asp:ListItem Value="slot">Nhiều slot còn nhất</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="admin-actions admin-filter-actions">
            <asp:Button ID="btn_loc" runat="server" CssClass="button button-secondary" Text="Lọc" OnClick="Loc" />
            <a runat="server" href="~/Admin/Goi.aspx">Xóa lọc</a>
        </div>
    </asp:Panel>
    <p class="admin-count" role="status"><asp:Literal ID="lit_so_ket_qua" runat="server" Mode="Encode" /></p>
    <div id="khung_bang" runat="server" class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách gói commission" visible="false">
        <asp:GridView ID="gv_goi" runat="server" AutoGenerateColumns="false" DataKeyNames="Id,PhienBan,Ten,SoDonMo"
            CssClass="admin-table admin-package-table" GridLines="None" OnRowCommand="XuLyDong">
            <Columns>
                <asp:TemplateField HeaderText="Ảnh">
                    <ItemTemplate>
                        <asp:Image runat="server" CssClass="admin-thumb" Visible='<%# HienThiGoi.Anh(Eval("TenTep")).Length > 0 %>'
                            ImageUrl='<%# HienThiGoi.Anh(Eval("TenTep")) %>' AlternateText='<%# Convert.ToString(Eval("MoTaAnh")) %>' />
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Gói" ItemStyle-CssClass="admin-name">
                    <ItemTemplate><strong><%#: Eval("Ten") %></strong><small><%#: Eval("Ma") %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="TenDanhMuc" HeaderText="Danh mục" />
                <asp:TemplateField HeaderText="Giá" HeaderStyle-CssClass="admin-number" ItemStyle-CssClass="admin-number">
                    <ItemTemplate><%#: HienThiGoi.Gia(Eval("Gia")) %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Slot dùng / tổng" HeaderStyle-CssClass="admin-number" ItemStyle-CssClass="admin-number">
                    <ItemTemplate><%#: Eval("SoSlotDangDung") %> / <%#: Eval("SoSlot") %></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Nổi bật">
                    <ItemTemplate><span class="admin-badge admin-badge-muted"><%#: (bool)Eval("NoiBat") ? "Có" : "Không" %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate><span class="admin-badge <%#: KieuTrangThai(Eval("TrangThai")) %>"><%#: TenTrangThai(Eval("TrangThai")) %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" HeaderStyle-CssClass="admin-actions-cell">
                    <ItemTemplate>
                        <div class="admin-row-actions">
                            <a href='<%#: ResolveUrl(UrlSua("Goi", Eval("Id"))) %>'>Sửa</a>
                            <asp:HyperLink runat="server" Visible='<%# Convert.ToString(Eval("TrangThai")) != "an" %>'
                                CssClass="button button-secondary admin-row-button" NavigateUrl='<%# HienThiGoi.ChiTiet(Eval("Id")) %>' Text="Xem trang khách" />
                            <asp:Button runat="server" Visible='<%# LaAdmin %>' CssClass="admin-danger" Text="Xóa" CommandName="HoiXoa" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
    <asp:PlaceHolder ID="ph_trong" runat="server" Visible="false">
        <section class="admin-empty">
            <h2>Không tìm thấy gói commission</h2>
            <p>Thử xóa bộ lọc để xem lại danh sách gói.</p>
            <a runat="server" href="~/Admin/Goi.aspx" class="button button-secondary">Xóa lọc</a>
        </section>
    </asp:PlaceHolder>
    <asp:Panel ID="pnl_trang" runat="server" CssClass="admin-actions admin-pager" Visible="false">
        <asp:Button ID="btn_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" OnClick="TrangTruoc" />
        <asp:Literal ID="lit_trang" runat="server" Mode="Encode" />
        <asp:Button ID="btn_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" OnClick="TrangSau" />
    </asp:Panel>
</asp:Content>
