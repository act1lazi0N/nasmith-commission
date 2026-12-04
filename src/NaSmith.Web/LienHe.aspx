<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="LienHe.aspx.cs" Inherits="TrangLienHe" Title="Liên hệ | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <div class="review-order">
        <header class="order-header"><h1>Liên hệ NaSmith</h1><p>Gửi câu hỏi về gói commission, lịch nhận đơn hoặc đơn đã đặt.</p></header>
        <p class="review-feedback" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
        <asp:Panel ID="pnl_thanh_cong" runat="server" CssClass="flash flash-success" role="status" Visible="false">
            Đã nhận tin nhắn của bạn.
        </asp:Panel>
        <asp:Panel runat="server" CssClass="card review-compose" DefaultButton="btn_gui">
            <div class="review-compose-fields">
                <div class="order-field"><asp:Label runat="server" AssociatedControlID="txt_ten" Text="Họ tên" />
                    <asp:TextBox ID="txt_ten" runat="server" MaxLength="100" autocomplete="name" /></div>
                <div class="order-field"><asp:Label runat="server" AssociatedControlID="txt_email" Text="Email nhận phản hồi" />
                    <asp:TextBox ID="txt_email" runat="server" MaxLength="254" TextMode="Email" autocomplete="email" /></div>
            </div>
            <div class="order-field"><asp:Label runat="server" AssociatedControlID="txt_tieu_de" Text="Tiêu đề" />
                <asp:TextBox ID="txt_tieu_de" runat="server" MaxLength="120" /></div>
            <div class="order-field"><asp:Label runat="server" AssociatedControlID="txt_noi_dung" Text="Nội dung" />
                <asp:TextBox ID="txt_noi_dung" runat="server" TextMode="MultiLine" Rows="6" maxlength="2000" aria-describedby="goi-y-lien-he" />
                <small id="goi-y-lien-he" class="order-hint">10–2000 ký tự. Thêm mã đơn nếu câu hỏi liên quan đến đơn của bạn.</small></div>
            <asp:Button ID="btn_gui" runat="server" Text="Gửi liên hệ" CssClass="button" OnClick="Gui" />
        </asp:Panel>
    </div>
</asp:Content>
