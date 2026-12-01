<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DangKy.aspx.cs" Inherits="DangKy" Title="Đăng ký | NaSmith" %>
<%@ Register Src="~/Controls/TranhTaiKhoan.ascx" TagPrefix="ns" TagName="TranhTaiKhoan" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <div class="auth-layout">
        <section class="card account-card" aria-labelledby="tieu-de-tai-khoan">
            <h1 id="tieu-de-tai-khoan">Tạo tài khoản</h1>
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
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_mat_khau" Text="Mật khẩu" />
                    <asp:TextBox ID="txt_mat_khau" runat="server" CssClass="field-control" TextMode="Password"
                        autocomplete="new-password" required="required" aria-describedby="do-dai-mat-khau" />
                    <p id="do-dai-mat-khau" class="field-hint">Dùng từ 12 đến 128 ký tự.</p>
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_xac_nhan" Text="Nhập lại mật khẩu" />
                    <asp:TextBox ID="txt_xac_nhan" runat="server" CssClass="field-control" TextMode="Password"
                        autocomplete="new-password" required="required" />
                </div>
                <p class="auth-message" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
                <asp:Button ID="btn_dang_ky" runat="server" CssClass="button" Text="Đăng ký" OnClick="XuLyDangKy" />
            </div>
            <p class="account-links">Đã có tài khoản? <a runat="server" href="~/DangNhap.aspx">Đăng nhập</a></p>
        </section>
        <ns:TranhTaiKhoan runat="server" />
    </div>
</asp:Content>
