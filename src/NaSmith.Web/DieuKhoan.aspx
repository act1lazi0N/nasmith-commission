<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DieuKhoan.aspx.cs" Inherits="TrangDieuKhoan" Title="Điều khoản dịch vụ | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <asp:PlaceHolder ID="pnl_ban" runat="server" Visible="false">
        <header class="order-header">
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h1>
            <p class="order-hint">Phiên bản <asp:Literal ID="lit_phien_ban" runat="server" Mode="Encode" />
                · Hiệu lực từ <asp:Literal ID="lit_ngay" runat="server" Mode="Encode" /></p>
        </header>
        <div class="terms-layout">
            <nav class="terms-index" aria-labelledby="dieu-khoan-muc-luc">
                <h2 id="dieu-khoan-muc-luc">Mục lục</h2>
                <ol>
                    <asp:Repeater ID="rpt_muc_luc" runat="server" EnableViewState="false">
                        <ItemTemplate><li><a href='#muc-<%#: Eval("ThuTu") %>'><%#: Eval("TieuDe") %></a></li></ItemTemplate>
                    </asp:Repeater>
                </ol>
            </nav>
            <div class="terms-sections">
                <asp:Repeater ID="rpt_muc" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <section class="order-section" aria-labelledby='muc-<%#: Eval("ThuTu") %>'>
                            <h2 id='muc-<%#: Eval("ThuTu") %>'><%#: Eval("TieuDe") %></h2>
                            <asp:Repeater runat="server" EnableViewState="false" DataSource='<%# CacDoan(Eval("NoiDung")) %>'>
                                <ItemTemplate><p><%#: Container.DataItem %></p></ItemTemplate>
                            </asp:Repeater>
                        </section>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </asp:PlaceHolder>
</asp:Content>
