<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="TaiKhoanXacNhan.aspx.cs" Inherits="QuanTriTaiKhoanXacNhan" Title="Xác nhận thao tác | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div>
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" Text="Xác nhận thao tác" /></h1>
            <p>Kiểm tra tài khoản và hậu quả trước khi tiếp tục.</p>
        </div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_xac_nhan" runat="server" Visible="false">
        <section class="admin-danger-zone admin-confirm">
            <h2><asp:Literal ID="lit_ho_ten" runat="server" Mode="Encode" /></h2>
            <p><asp:Literal ID="lit_hau_qua" runat="server" Mode="Encode" /></p>
            <p class="admin-note"><asp:Literal ID="lit_don_mo" runat="server" Mode="Encode" /></p>
            <div class="admin-actions">
                <asp:Button ID="btn_xac_nhan" runat="server" CssClass="button button-danger" OnClick="XacNhan" Visible="false" />
                <asp:HyperLink ID="lnk_khoa" runat="server" CssClass="button button-secondary" Text="Khóa tài khoản" Visible="false" />
                <a runat="server" href="~/Admin/TaiKhoan.aspx" class="button button-secondary">Hủy</a>
            </div>
        </section>
    </asp:PlaceHolder>
</asp:Content>
