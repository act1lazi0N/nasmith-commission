<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="Default.aspx.cs" Inherits="TrangChu" Title="NaSmith | Tranh vẽ theo yêu cầu" %>
<%@ Register Src="~/Controls/TheGoiCommission.ascx" TagPrefix="ns" TagName="TheGoi" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <section class="home-intro home-catalog" aria-labelledby="tieu-de-trang-chu">
        <div class="hero-copy">
            <asp:Label ID="lbl_slot" runat="server" CssClass="slot" />
            <h1 id="tieu-de-trang-chu">Tranh vẽ theo yêu cầu</h1>
            <p>Từ chân dung nhân vật đến một thế giới có bối cảnh riêng. Chọn gói minh họa phù hợp với ý tưởng của bạn.</p>
            <a class="button" runat="server" href="~/BangGia.aspx">Xem bảng giá</a>
        </div>
        <asp:Repeater ID="rpt_banner" runat="server" EnableViewState="false">
            <ItemTemplate>
                <figure class="hero-art">
                    <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>' fetchpriority="high" />
                    <figcaption>Tranh mẫu · <a href='<%#: HienThiGoi.Nguon(Eval("NguonUrl")) %>'><%#: Eval("TacGia") %></a>
                        · <a href='<%#: HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>'>CC BY 4.0</a></figcaption>
                </figure>
            </ItemTemplate>
        </asp:Repeater>
    </section>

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

    <asp:Panel ID="pnl_moi" runat="server" CssClass="catalog-section">
        <h2>Ảnh mẫu mới</h2>
        <div class="package-grid">
            <asp:Repeater ID="rpt_moi" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <a class="portfolio-tile" href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>
                        <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>' loading="lazy" decoding="async" />
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </asp:Panel>
</asp:Content>
