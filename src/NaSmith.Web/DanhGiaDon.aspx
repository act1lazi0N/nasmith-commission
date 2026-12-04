<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DanhGiaDon.aspx.cs" Inherits="TrangDanhGiaDon" Title="Đánh giá commission | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <div class="review-order">
        <header class="order-header">
            <asp:HyperLink ID="lnk_quay_lai" runat="server" NavigateUrl="~/DonCuaToi.aspx" Text="Đơn của tôi" />
            <h1>Đánh giá commission</h1>
            <p><asp:Literal ID="lit_don" runat="server" Mode="Encode" /></p>
        </header>
        <p class="review-feedback" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
        <asp:Panel ID="pnl_thanh_cong" runat="server" CssClass="flash flash-success" role="status" Visible="false">
            Đã gửi đánh giá. Bài sẽ hiển thị sau khi được duyệt.
        </asp:Panel>
        <asp:PlaceHolder ID="ph_don" runat="server" Visible="false">
            <section class="order-section">
                <h2>Gói trong đơn</h2>
                <ul class="review-order-items">
                    <asp:Repeater ID="rpt_goi" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <li>
                                <strong><%#: Eval("TenGoi") %></strong>
                                <span><%#: TrangThai(Eval("DanhGiaId"), Eval("TrangThai"), Eval("DaXoa"), Eval("SoSao")) %></span>
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>
            <asp:Panel ID="pnl_gui" runat="server" CssClass="card review-compose" DefaultButton="btn_gui" Visible="false">
                <h2>Viết đánh giá</h2>
                <div class="order-field">
                    <asp:Label runat="server" AssociatedControlID="ddl_goi" Text="Gói cần đánh giá" />
                    <asp:DropDownList ID="ddl_goi" runat="server" CssClass="field-control" />
                </div>
                <div class="review-compose-fields">
                    <div class="order-field">
                        <asp:Label runat="server" AssociatedControlID="txt_ten" Text="Tên hiển thị" />
                        <asp:TextBox ID="txt_ten" runat="server" MaxLength="80" />
                    </div>
                    <div class="order-field">
                        <asp:Label runat="server" AssociatedControlID="ddl_sao" Text="Điểm đánh giá" />
                        <asp:DropDownList ID="ddl_sao" runat="server" CssClass="field-control" />
                    </div>
                </div>
                <div class="order-field">
                    <asp:Label runat="server" AssociatedControlID="txt_noi_dung" Text="Nhận xét" />
                    <asp:TextBox ID="txt_noi_dung" runat="server" TextMode="MultiLine" Rows="5" maxlength="1000" aria-describedby="goi-y-danh-gia" />
                    <small id="goi-y-danh-gia" class="order-hint">10–1000 ký tự. Tên hiển thị và nhận xét sẽ được công khai nếu bài được duyệt.</small>
                </div>
                <asp:Button ID="btn_gui" runat="server" CssClass="button" Text="Gửi đánh giá" OnClick="Gui" />
            </asp:Panel>
        </asp:PlaceHolder>
    </div>
</asp:Content>
