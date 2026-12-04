<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DieuKhoanSua.aspx.cs" Inherits="QuanTriDieuKhoanSua" Title="Bản nháp điều khoản | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <a runat="server" href="~/Admin/DieuKhoan.aspx" class="admin-back">← Điều khoản</a>
    <header class="admin-heading"><div><h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" Text="Điều khoản dịch vụ" /></h1></div></header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_sua" runat="server" Visible="false">
        <div class="admin-edit">
            <section class="admin-section">
                <h2>Thông tin phiên bản</h2>
                <div class="admin-fields">
                    <div><asp:Label runat="server" AssociatedControlID="txt_phien_ban" Text="Mã phiên bản" />
                        <asp:TextBox ID="txt_phien_ban" runat="server" MaxLength="20" CssClass="field-control" />
                        <small>Ví dụ 1.1</small></div>
                    <div><asp:Label runat="server" AssociatedControlID="txt_tieu_de" Text="Tiêu đề" />
                        <asp:TextBox ID="txt_tieu_de" runat="server" MaxLength="120" CssClass="field-control" /></div>
                </div>
            </section>
            <section class="admin-section">
                <h2>Các mục điều khoản</h2>
                <div class="admin-order-form">
                    <asp:Label runat="server" AssociatedControlID="txt_noi_dung" Text="Nội dung" />
                    <small id="goi-y-muc">Bắt đầu mỗi mục bằng hai dấu #, một dấu cách và tên mục, ví dụ ## Đặt cọc. Nhập nội dung ở các dòng tiếp theo. Tối đa 12 mục.</small>
                    <asp:TextBox ID="txt_noi_dung" runat="server" TextMode="MultiLine" Rows="14" maxlength="50000" CssClass="field-control" aria-describedby="goi-y-muc" />
                </div>
            </section>
            <div class="admin-actions admin-form-actions">
                <asp:Button ID="btn_luu" runat="server" Text="Lưu bản nháp" CssClass="button" OnClick="Luu" />
                <a runat="server" href="~/Admin/DieuKhoan.aspx" class="button button-secondary">Hủy</a>
            </div>
        </div>
    </asp:PlaceHolder>
    <asp:Panel ID="pnl_xac_nhan" runat="server" CssClass="admin-confirm admin-empty" Visible="false">
        <h2><asp:Literal ID="lit_ban" runat="server" Mode="Encode" /></h2>
        <p><asp:Literal ID="lit_xac_nhan" runat="server" Mode="Encode" /></p>
        <ul class="order-downloads">
            <asp:Repeater ID="rpt_muc" runat="server" EnableViewState="false">
                <ItemTemplate><li><details><summary><%#: Eval("TieuDe") %></summary><p class="admin-order-note"><%#: Eval("NoiDung") %></p></details></li></ItemTemplate>
            </asp:Repeater>
        </ul>
        <div class="admin-actions">
            <asp:Button ID="btn_xac_nhan" runat="server" CssClass="button" Text="Xác nhận" OnClick="XacNhan" />
            <a runat="server" href="~/Admin/DieuKhoan.aspx" class="button button-secondary">Hủy</a>
        </div>
    </asp:Panel>
</asp:Content>
