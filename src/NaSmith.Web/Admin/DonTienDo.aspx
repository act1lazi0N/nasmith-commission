<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DonTienDo.aspx.cs" Inherits="QuanTriDonTienDo" Title="Cập nhật tiến độ | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <asp:HyperLink ID="lnk_quay_lai" runat="server" NavigateUrl="~/Admin/Don.aspx" CssClass="admin-back" Text="← Đơn commission" />
    <header class="admin-heading">
        <div>
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Text="Cập nhật tiến độ" Mode="Encode" /></h1>
            <p><asp:Literal ID="lit_don" runat="server" Mode="Encode" /></p>
        </div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:Panel ID="pnl_tien_do" runat="server" CssClass="admin-edit" Visible="false">
        <section class="admin-section" aria-labelledby="muc-noi-dung">
            <h2 id="muc-noi-dung">Nội dung cập nhật</h2>
            <div class="admin-order-form">
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_tieu_de" Text="Tiêu đề" />
                    <asp:TextBox ID="txt_tieu_de" runat="server" MaxLength="120" CssClass="field-control" />
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_ghi_chu" Text="Ghi chú tiến độ" />
                    <asp:TextBox ID="txt_ghi_chu" runat="server" TextMode="MultiLine" Rows="5" maxlength="2000" CssClass="field-control" />
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="fu_anh" Text="Ảnh minh họa (không bắt buộc)" />
                    <asp:FileUpload ID="fu_anh" runat="server" accept="image/jpeg,image/png" aria-describedby="gioi-han-anh" />
                    <small id="gioi-han-anh">Một ảnh JPEG hoặc PNG, tối đa 5 MB. Ảnh hiển thị kèm watermark NaSmith.</small>
                </div>
                <asp:PlaceHolder ID="ph_anh" runat="server" Visible="false">
                    <asp:HyperLink ID="lnk_anh" runat="server" CssClass="admin-order-image">
                        <asp:Image ID="img_anh" runat="server" AlternateText="Ảnh tiến độ hiện tại" />
                    </asp:HyperLink>
                    <asp:CheckBox ID="chk_go_anh" runat="server" CssClass="order-consent" Text="Gỡ ảnh hiện tại" />
                </asp:PlaceHolder>
                <asp:CheckBox ID="chk_hien_thi" runat="server" CssClass="order-consent" Text="Hiển thị cho khách trong dòng thời gian" Checked="true" />
            </div>
        </section>
        <div class="admin-actions admin-form-actions">
            <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu cập nhật" OnClick="Luu" />
            <asp:HyperLink ID="lnk_huy" runat="server" CssClass="button button-secondary" Text="Hủy" />
        </div>
    </asp:Panel>
</asp:Content>
