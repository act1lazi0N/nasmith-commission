<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="BangGia.aspx.cs" Inherits="BangGia" Title="Bảng giá &amp; portfolio | NaSmith" %>
<%@ Register Src="~/Controls/TheGoiCommission.ascx" TagPrefix="ns" TagName="TheGoi" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="catalog-header">
        <h1>Bảng giá commission</h1>
        <p>Xem ảnh mẫu, giá cơ bản và slot còn lại của từng gói.</p>
    </header>
    <div class="catalog-layout">
        <aside class="card filter-card">
            <details open>
                <summary>Bộ lọc</summary>
                <div class="filter-fields">
                    <div>
                        <asp:Label AssociatedControlID="txt_tu_khoa" runat="server" Text="Tìm gói" />
                        <asp:TextBox ID="txt_tu_khoa" CssClass="field-control" runat="server" MaxLength="100"
                            placeholder="Tên gói hoặc kiểu tranh" />
                    </div>
                    <div>
                        <asp:Label AssociatedControlID="ddl_danh_muc" runat="server" Text="Danh mục" />
                        <asp:DropDownList ID="ddl_danh_muc" CssClass="field-control" runat="server" />
                    </div>
                    <fieldset class="price-fields">
                        <legend>Khoảng giá (VNĐ)</legend>
                        <div>
                            <asp:Label AssociatedControlID="txt_gia_tu" runat="server" Text="Từ" />
                            <asp:TextBox ID="txt_gia_tu" CssClass="field-control" runat="server" inputmode="numeric" MaxLength="13" />
                        </div>
                        <div>
                            <asp:Label AssociatedControlID="txt_gia_den" runat="server" Text="Đến" />
                            <asp:TextBox ID="txt_gia_den" CssClass="field-control" runat="server" inputmode="numeric" MaxLength="13" />
                        </div>
                    </fieldset>
                    <div>
                        <asp:Label AssociatedControlID="ddl_sap_xep" runat="server" Text="Sắp xếp" />
                        <asp:DropDownList ID="ddl_sap_xep" CssClass="field-control" runat="server">
                            <asp:ListItem Value="moi">Mới nhất</asp:ListItem>
                            <asp:ListItem Value="gia_tang">Giá thấp đến cao</asp:ListItem>
                            <asp:ListItem Value="gia_giam">Giá cao đến thấp</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <asp:Panel ID="pnl_loi_loc" runat="server" Visible="false" CssClass="filter-error" role="alert">
                        <asp:Literal ID="lit_loi_loc" runat="server" Mode="Encode" />
                    </asp:Panel>
                    <asp:Button ID="btn_loc" CssClass="button" runat="server" Text="Áp dụng" OnClick="ApDungLoc" />
                    <a runat="server" href="~/BangGia.aspx">Xóa bộ lọc</a>
                </div>
            </details>
        </aside>
        <section aria-labelledby="tieu-de-ket-qua">
            <div class="section-heading results-heading">
                <h2 id="tieu-de-ket-qua">Các gói commission</h2>
                <asp:Literal ID="lit_tong" runat="server" Mode="Encode" />
            </div>
            <asp:Panel ID="pnl_trong" runat="server" CssClass="notice" Visible="false">
                Không tìm thấy gói phù hợp. Bạn có thể thử từ khóa hoặc khoảng giá khác.
            </asp:Panel>
            <div class="package-grid">
                <asp:Repeater ID="rpt_goi" runat="server" EnableViewState="false">
                    <ItemTemplate><ns:TheGoi runat="server" /></ItemTemplate>
                </asp:Repeater>
            </div>
            <asp:Panel ID="pnl_phan_trang" runat="server" Visible="false">
                <nav class="pagination" aria-label="Phân trang gói commission">
                    <asp:HyperLink ID="lnk_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" />
                    <asp:Literal ID="lit_phan_trang" runat="server" Mode="Encode" />
                    <asp:HyperLink ID="lnk_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" />
                </nav>
            </asp:Panel>
        </section>
    </div>
</asp:Content>
