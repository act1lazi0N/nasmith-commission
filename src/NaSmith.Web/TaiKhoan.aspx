<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="TaiKhoan.aspx.cs" Inherits="TaiKhoan" Title="Tài khoản | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <section class="card account-card account-card-narrow" aria-labelledby="tieu-de-tai-khoan">
        <div class="account-heading">
            <h1 id="tieu-de-tai-khoan">Hồ sơ của bạn</h1>
            <span class="account-role"><asp:Literal ID="lit_vai_tro" runat="server" Mode="Encode" /></span>
        </div>
        <p class="auth-success" role="status"><asp:Literal ID="lit_trang_thai" runat="server" Mode="Encode" /></p>
        <div class="account-fields">
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_ho_ten" Text="Họ và tên" />
                <asp:TextBox ID="txt_ho_ten" runat="server" CssClass="field-control" MaxLength="100"
                    autocomplete="name" required="required" />
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_email" Text="Email" />
                <asp:TextBox ID="txt_email" runat="server" CssClass="field-control" TextMode="Email" MaxLength="254"
                    autocomplete="email" required="required" />
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_dien_thoai" Text="Số điện thoại" />
                <asp:TextBox ID="txt_dien_thoai" runat="server" CssClass="field-control" TextMode="Phone" MaxLength="12"
                    autocomplete="tel" required="required" />
            </div>
            <p class="auth-message" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
            <div class="account-actions">
                <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu hồ sơ" OnClick="LuuHoSo" />
                <a class="button button-secondary" runat="server" href="~/DoiMatKhau.aspx">Đổi mật khẩu</a>
            </div>
        </div>
    </section>
</asp:Content>
