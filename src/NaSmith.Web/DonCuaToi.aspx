<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DonCuaToi.aspx.cs" Inherits="TrangDonCuaToi" Title="Đơn của tôi | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="order-header"><h1>Đơn của tôi</h1></header>
    <asp:Panel ID="pnl_trong" runat="server" CssClass="cart-empty" Visible="false">
        <h2>Bạn chưa có đơn commission</h2>
        <a runat="server" href="~/BangGia.aspx" class="button">Xem bảng giá</a>
    </asp:Panel>
    <div class="order-list">
        <asp:Repeater ID="rpt_don" runat="server" EnableViewState="false">
            <ItemTemplate>
                <article class="order-list-row">
                    <h2><a class="order-code-link" href='<%#: ResolveUrl(HienThiDon.ChiTiet(Eval("Ma"))) %>'><%#: Eval("Ma") %></a></h2>
                    <p><%#: HienThiDon.NgayGio(Eval("NgayTao")) %></p>
                    <p><%#: Eval("SoTacPham") %> tác phẩm</p>
                    <div class="order-list-status">
                        <span class='<%#: HienThiDon.LopTrangThai(Eval("TrangThai")) %>'><%#: HienThiDon.TrangThai(Eval("TrangThai")) %></span>
                        <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CoCapNhatMoi") %>'>
                            <span class="order-status order-status-ok">Có cập nhật mới</span>
                        </asp:PlaceHolder>
                    </div>
                    <p class="order-money"><%#: HienThiGoi.Gia(Eval("TongTien")) %></p>
                </article>
            </ItemTemplate>
        </asp:Repeater>
    </div>
    <asp:PlaceHolder ID="pnl_phan_trang" runat="server" Visible="false">
        <nav class="order-pagination" aria-label="Phân trang đơn">
            <a id="lnk_truoc" runat="server" class="button button-secondary" rel="prev">Trang trước</a>
            <p>Trang <asp:Literal ID="lit_trang" runat="server" Mode="Encode" /></p>
            <a id="lnk_sau" runat="server" class="button button-secondary" rel="next">Trang sau</a>
        </nav>
    </asp:PlaceHolder>
</asp:Content>
