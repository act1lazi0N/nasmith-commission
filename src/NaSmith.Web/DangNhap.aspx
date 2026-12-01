<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DangNhap.aspx.cs" Inherits="DangNhap" Title="Đăng nhập | NaSmith" %>
<%@ Register Src="~/Controls/TranhTaiKhoan.ascx" TagPrefix="ns" TagName="TranhTaiKhoan" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <div class="auth-layout">
        <section class="card account-card" aria-labelledby="tieu-de-tai-khoan">
            <h1 id="tieu-de-tai-khoan">Đăng nhập</h1>
            <p class="auth-description">Dùng email hoặc số điện thoại đã đăng ký.</p>
            <p class="auth-success" role="status"><asp:Literal ID="lit_trang_thai" runat="server" Mode="Encode" /></p>
            <div class="account-fields">
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_dang_nhap" Text="Email hoặc số điện thoại" />
                    <asp:TextBox ID="txt_dang_nhap" runat="server" CssClass="field-control" MaxLength="254"
                        autocomplete="username" required="required" />
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_mat_khau" Text="Mật khẩu" />
                    <asp:TextBox ID="txt_mat_khau" runat="server" CssClass="field-control" TextMode="Password"
                        autocomplete="current-password" required="required" />
                </div>
                <p class="auth-message" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
                <asp:Button ID="btn_dang_nhap" runat="server" CssClass="button" Text="Đăng nhập" OnClick="XuLyDangNhap" />
            </div>
            <p class="account-links">Chưa có tài khoản? <a runat="server" href="~/DangKy.aspx">Đăng ký</a></p>
        </section>
        <ns:TranhTaiKhoan runat="server" />
    </div>
</asp:Content>
