<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DoiMatKhau.aspx.cs" Inherits="DoiMatKhau" Title="Đổi mật khẩu | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <section class="card account-card account-card-narrow" aria-labelledby="tieu-de-tai-khoan">
        <h1 id="tieu-de-tai-khoan">Đổi mật khẩu</h1>
        <p class="auth-description">Bạn sẽ đăng nhập lại sau khi lưu mật khẩu mới.</p>
        <div class="account-fields">
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_mat_khau_cu" Text="Mật khẩu hiện tại" />
                <asp:TextBox ID="txt_mat_khau_cu" runat="server" CssClass="field-control" TextMode="Password"
                    autocomplete="current-password" required="required" />
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_mat_khau_moi" Text="Mật khẩu mới" />
                <asp:TextBox ID="txt_mat_khau_moi" runat="server" CssClass="field-control" TextMode="Password"
                    autocomplete="new-password" required="required" aria-describedby="do-dai-mat-khau" />
                <p id="do-dai-mat-khau" class="field-hint">Dùng từ 12 đến 128 ký tự.</p>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_xac_nhan" Text="Nhập lại mật khẩu mới" />
                <asp:TextBox ID="txt_xac_nhan" runat="server" CssClass="field-control" TextMode="Password"
                    autocomplete="new-password" required="required" />
            </div>
            <p class="auth-message" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
            <div class="account-actions">
                <asp:Button ID="btn_doi_mat_khau" runat="server" CssClass="button" Text="Lưu mật khẩu" OnClick="LuuMatKhau" />
                <a class="button button-secondary" runat="server" href="~/TaiKhoan.aspx">Về hồ sơ</a>
            </div>
        </div>
    </section>
</asp:Content>
