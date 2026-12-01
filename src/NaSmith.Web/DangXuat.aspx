<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DangXuat.aspx.cs" Inherits="DangXuat" Title="Đăng xuất | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <section class="card account-card account-card-narrow" aria-labelledby="tieu-de-tai-khoan">
        <h1 id="tieu-de-tai-khoan">Đăng xuất</h1>
        <p class="auth-description">Bạn có muốn đăng xuất khỏi phiên này?</p>
        <div class="account-actions">
            <asp:Button ID="btn_dang_xuat" runat="server" CssClass="button" Text="Đăng xuất" OnClick="XacNhanDangXuat" />
            <a class="button button-secondary" runat="server" href="~/TaiKhoan.aspx">Về hồ sơ</a>
        </div>
    </section>
</asp:Content>
