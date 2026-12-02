<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="Default.aspx.cs" Inherits="TrangChu" Title="NaSmith | Tranh vẽ theo yêu cầu" %>
<%@ Register Src="~/Controls/TheGoiCommission.ascx" TagPrefix="ns" TagName="TheGoi" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <section class="home-intro" aria-labelledby="tieu-de-trang-chu">
        <asp:Label ID="lbl_slot" runat="server" CssClass="slot" />
        <h1 id="tieu-de-trang-chu">Tranh vẽ <span>theo yêu cầu</span></h1>
        <p>Từ chân dung, chibi đến minh họa có bối cảnh, chọn gói vẽ phù hợp với nhân vật và ý tưởng của bạn.</p>
        <div class="hero-actions">
            <a class="button" runat="server" href="~/BangGia.aspx">Xem bảng giá</a>
            <asp:HyperLink ID="lnk_anh_mau" runat="server" NavigateUrl="#anh-mau"
                CssClass="button button-secondary" Text="Xem tranh mẫu" />
        </div>
    </section>

    <asp:PlaceHolder ID="pnl_moi" runat="server">
        <section id="anh-mau" class="portfolio-showcase" aria-labelledby="tieu-de-anh-mau">
            <h2 id="tieu-de-anh-mau">Ảnh mẫu mới</h2>
            <div class="showcase-row">
                <asp:Repeater ID="rpt_moi" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <figure class="showcase-card">
                            <a class="portfolio-tile" href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>
                                <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>' decoding="async" />
                            </a>
                            <figcaption runat="server" visible='<%# HienThiGoi.Nguon(Eval("NguonUrl")).Length > 0 %>'>
                                <span class="art-title"><%#: Eval("MoTaAnh") %></span>
                                <a href='<%#: HienThiGoi.Nguon(Eval("NguonUrl")) %>'><%#: Eval("TacGia") %></a>
                                · <a href='<%#: HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>'>CC BY 4.0</a>
                            </figcaption>
                        </figure>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>
    </asp:PlaceHolder>

    <asp:Panel ID="pnl_danh_muc" runat="server" CssClass="catalog-section">
        <h2>Chọn kiểu tranh</h2>
        <div class="category-grid">
            <asp:Repeater ID="rpt_danh_muc" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <a class="category-card" href='<%#: ResolveUrl(HienThiGoi.DanhMuc(Eval("Id"))) %>'>
                        <strong><%#: Eval("Ten") %></strong>
                        <span><%#: Eval("SoGoi") %> gói</span>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </asp:Panel>

    <asp:Panel ID="pnl_noi_bat" runat="server" CssClass="catalog-section">
        <div class="section-heading">
            <h2>Gói nổi bật</h2>
            <a runat="server" href="~/BangGia.aspx">Xem tất cả gói</a>
        </div>
        <div class="package-grid">
            <asp:Repeater ID="rpt_noi_bat" runat="server" EnableViewState="false">
                <ItemTemplate><ns:TheGoi runat="server" /></ItemTemplate>
            </asp:Repeater>
        </div>
    </asp:Panel>
</asp:Content>
