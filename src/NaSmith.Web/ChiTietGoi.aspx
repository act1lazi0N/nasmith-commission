<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="ChiTietGoi.aspx.cs" Inherits="ChiTietGoi" Title="Chi tiết gói | NaSmith" %>
<%@ Register Src="~/Controls/LuaChonGio.ascx" TagPrefix="ns" TagName="LuaChonGio" %>
<%@ Register Src="~/Controls/DanhGiaCongKhai.ascx" TagPrefix="ns" TagName="DanhGiaCongKhai" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <nav class="breadcrumbs" aria-label="Đường dẫn">
        <a runat="server" href="~/BangGia.aspx">Bảng giá</a>
        <span aria-hidden="true">/</span>
        <asp:HyperLink ID="lnk_danh_muc" runat="server" />
    </nav>
    <div class="detail-layout">
        <div class="detail-gallery">
            <asp:Repeater ID="rpt_anh" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <figure class="detail-art">
                        <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>' />
                        <figcaption runat="server" visible='<%# HienThiGoi.Nguon(Eval("NguonUrl")).Length > 0 %>'>
                            <span class="art-title"><%#: Eval("MoTaAnh") %></span>
                            Ảnh mẫu · <a href='<%#: HienThiGoi.Nguon(Eval("NguonUrl")) %>'><%#: Eval("TacGia") %></a>
                            · <a href='<%#: HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>'>CC BY 4.0</a>
                        </figcaption>
                    </figure>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnl_thieu_anh" runat="server" CssClass="notice" Visible="false">
                Gói này đang cập nhật ảnh mẫu.
            </asp:Panel>
        </div>
        <section class="card detail-copy" aria-labelledby="tieu-de-goi">
            <h1 id="tieu-de-goi"><asp:Literal ID="lit_ten" runat="server" Mode="Encode" /></h1>
            <div class="detail-price-row">
                <strong><asp:Literal ID="lit_gia" runat="server" Mode="Encode" /></strong>
                <asp:Label ID="lbl_slot" runat="server" CssClass="slot" />
            </div>
            <p><a runat="server" href="~/DieuKhoan.aspx">Điều khoản dịch vụ</a></p>
            <div class="detail-description"><asp:Literal ID="lit_mo_ta" runat="server" Mode="PassThrough" /></div>

            <div class="option-form">
                <asp:Panel ID="pnl_loi_them" runat="server" CssClass="flash flash-error" role="alert" Visible="false">
                    <asp:Literal ID="lit_loi_them" runat="server" Mode="Encode" />
                </asp:Panel>
                <asp:PlaceHolder ID="pnl_tuy_chon" runat="server">
                    <h2>Tùy chọn thêm</h2>
                    <asp:Repeater ID="rpt_tuy_chon" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <ns:LuaChonGio runat="server" TuyChon='<%# (TuyChonTrongGio)Eval("TuyChon") %>'
                                SoLuong='<%# (int)Eval("SoLuong") %>' />
                        </ItemTemplate>
                    </asp:Repeater>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="pnl_them" runat="server">
                    <button type="submit" name="btn_them" value="1" class="button add-to-cart">Thêm vào giỏ</button>
                </asp:PlaceHolder>
            </div>
        </section>
    </div>
    <ns:DanhGiaCongKhai ID="danh_gia" runat="server" />
</asp:Content>
