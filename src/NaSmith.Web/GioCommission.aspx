<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="GioCommission.aspx.cs" Inherits="TrangGioCommission" Title="Giỏ commission | NaSmith" %>
<%@ Register Src="~/Controls/LuaChonGio.ascx" TagPrefix="ns" TagName="LuaChonGio" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDungNgoaiForm" runat="server">
    <header class="cart-header">
        <h1>Giỏ commission</h1>
        <a runat="server" href="~/BangGia.aspx">Bảng giá &amp; portfolio</a>
    </header>
    <asp:Panel ID="pnl_thong_bao" runat="server" CssClass="flash flash-success" role="status" Visible="false">
        <asp:Literal ID="lit_thong_bao" runat="server" Mode="Encode" />
    </asp:Panel>

    <asp:Panel ID="pnl_gio_trong" runat="server" CssClass="cart-empty" Visible="false">
        <h2>Giỏ chưa có tác phẩm</h2>
        <a class="button" runat="server" href="~/BangGia.aspx">Xem bảng giá</a>
    </asp:Panel>

    <asp:Panel ID="pnl_gio" runat="server" CssClass="cart-layout" Visible="false">
        <div class="cart-lines">
            <asp:Repeater ID="rpt_dong" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <article class='<%# (bool)Eval("TinhTien") ? "cart-line" : "cart-line cart-line-unavailable" %>'>
                        <figure class="cart-line-art">
                            <asp:Image runat="server" Visible='<%# ((string)Eval("Anh")).Length > 0 %>'
                                ImageUrl='<%# Eval("Anh") %>' AlternateText='<%# Eval("MoTaAnh") %>' decoding="async" />
                            <asp:PlaceHolder runat="server" Visible='<%# ((string)Eval("Anh")).Length == 0 %>'>Chưa có ảnh</asp:PlaceHolder>
                        </figure>
                        <div class="cart-line-body">
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CongKhai") %>'>
                                <p class="cart-line-category"><%#: Eval("TenDanhMuc") %></p>
                            </asp:PlaceHolder>
                            <h2><%#: Eval("Ten") %></h2>
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CongKhai") %>'>
                                <p class="cart-line-base"><span>Giá gói</span><strong><%#: HienThiGoi.Gia(Eval("GiaGoi")) %></strong></p>
                            </asp:PlaceHolder>
                            <asp:Label runat="server" CssClass="cart-line-warning" Visible='<%# ((string)Eval("CanhBao")).Length > 0 %>'
                                Text='<%# Eval("CanhBao") %>' role="status" />
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CoLuaChon") %>'>
                                <form method="post" class="option-form cart-options" id='luu-<%#: Eval("Ma") %>'>
                                    <input type="hidden" name="<%# TruongCsrf %>" value="<%#: Session[KhoaCsrf] %>" />
                                    <asp:Repeater runat="server" EnableViewState="false" DataSource='<%# Eval("LuaChon") %>'>
                                        <ItemTemplate>
                                            <ns:LuaChonGio runat="server" TuyChon='<%# (TuyChonTrongGio)Eval("TuyChon") %>'
                                                SoLuong='<%# (int)Eval("SoLuong") %>' TienTo='<%# (string)Eval("TienTo") %>' />
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </form>
                            </asp:PlaceHolder>
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CongKhai") %>'>
                                <p class="cart-line-total"><span>Thành tiền</span><strong><%#: HienThiGoi.Gia(Eval("ThanhTien")) %></strong></p>
                            </asp:PlaceHolder>
                            <div class="cart-line-actions">
                                <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CoLuaChon") %>'>
                                    <button type="submit" class="button button-secondary" form='luu-<%#: Eval("Ma") %>'
                                        name="btn_luu" value='<%#: Eval("Ma") %>'>Lưu tùy chọn</button>
                                </asp:PlaceHolder>
                                <button type="submit" class="button button-danger" form="xoa-gio" name="btn_xoa"
                                    value='<%#: Eval("Ma") %>' aria-label='Xóa <%#: Eval("Ten") %> khỏi giỏ'>Xóa</button>
                            </div>
                        </div>
                    </article>
                </ItemTemplate>
            </asp:Repeater>
        </div>
        <aside class="cart-summary" aria-labelledby="tieu-de-tom-tat">
            <h2 id="tieu-de-tom-tat">Tóm tắt giỏ</h2>
            <dl class="cart-summary-list">
                <div><dt>Số tác phẩm</dt><dd><asp:Literal ID="lit_so_dong" runat="server" Mode="Encode" /></dd></div>
                <div><dt>Tổng giá gói</dt><dd><asp:Literal ID="lit_tong_gia_goi" runat="server" Mode="Encode" /></dd></div>
                <div><dt>Tổng tùy chọn</dt><dd><asp:Literal ID="lit_tong_tuy_chon" runat="server" Mode="Encode" /></dd></div>
                <div class="cart-summary-total"><dt>Tạm tính</dt><dd><asp:Literal ID="lit_tam_tinh" runat="server" Mode="Encode" /></dd></div>
            </dl>
            <asp:PlaceHolder ID="pnl_chua_tinh" runat="server" Visible="false">
                <p class="cart-summary-note">Chưa tính: <asp:Literal ID="lit_chua_tinh" runat="server" Mode="Encode" /> tác phẩm</p>
            </asp:PlaceHolder>
            <p class="cart-summary-note">Tạm tính theo giá hiện hành của các tác phẩm còn slot.</p>
            <a id="lnk_gui_yeu_cau" runat="server" class="button" href="~/DatCommission.aspx" visible="false">Gửi yêu cầu</a>
            <form method="post" id="xoa-gio">
                <input type="hidden" name="<%= TruongCsrf %>" value="<%: Session[KhoaCsrf] %>" />
                <button type="submit" class="button button-danger" name="btn_xoa_het" value="1">Xóa toàn bộ giỏ</button>
            </form>
        </aside>
    </asp:Panel>
</asp:Content>
