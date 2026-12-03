<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DanhMucSua.aspx.cs" Inherits="QuanTriDanhMucSua" Title="Chỉnh sửa danh mục | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h1><p>Đặt tên, thứ tự và trạng thái hiển thị của danh mục.</p></div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel ID="pnl_sua" runat="server" CssClass="admin-edit" DefaultButton="btn_luu">
        <section class="admin-section">
        <h2>Thông tin danh mục</h2>
        <div class="admin-fields">
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_ten" Text="Tên danh mục" />
                <asp:TextBox ID="txt_ten" runat="server" CssClass="field-control" MaxLength="100" />
                <span class="admin-error"><asp:Literal ID="loi_ten" runat="server" Mode="Encode" /></span>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_ma" Text="Mã" />
                <asp:TextBox ID="txt_ma" runat="server" CssClass="field-control" MaxLength="40" />
                <small>Để trống để tạo mã từ tên.</small>
                <span class="admin-error"><asp:Literal ID="loi_ma" runat="server" Mode="Encode" /></span>
            </div>
            <div class="admin-field-wide">
                <asp:Label runat="server" AssociatedControlID="txt_mo_ta" Text="Mô tả" />
                <asp:TextBox ID="txt_mo_ta" runat="server" CssClass="field-control" TextMode="MultiLine" Rows="4" maxlength="300" />
                <span class="admin-error"><asp:Literal ID="loi_mo_ta" runat="server" Mode="Encode" /></span>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_thu_tu" Text="Thứ tự" />
                <asp:TextBox ID="txt_thu_tu" runat="server" CssClass="field-control" inputmode="numeric" Text="0" />
                <span class="admin-error"><asp:Literal ID="loi_thu_tu" runat="server" Mode="Encode" /></span>
            </div>
        </div>
        </section>
        <section class="admin-section">
            <h2>Hiển thị trong bảng giá</h2>
            <div><asp:CheckBox ID="chk_hoat_dong" runat="server" Text="Hoạt động" Checked="true" /></div>
        </section>
        <div class="admin-actions admin-form-actions">
            <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu danh mục" OnClick="Luu" />
            <a runat="server" href="~/Admin/DanhMuc.aspx" class="button button-secondary">Hủy</a>
        </div>
    </asp:Panel>
</asp:Content>
