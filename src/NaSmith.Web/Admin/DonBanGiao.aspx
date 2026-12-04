<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DonBanGiao.aspx.cs" Inherits="QuanTriDonBanGiao" Title="File bàn giao | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <asp:HyperLink ID="lnk_don" runat="server" NavigateUrl="~/Admin/Don.aspx" CssClass="admin-back" Text="← Đơn commission" />
    <header class="admin-heading"><div><h1>File bàn giao</h1><p><asp:Literal ID="lit_don" runat="server" Mode="Encode" /></p></div></header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_ban_giao" runat="server" Visible="false">
        <div class="admin-edit">
            <section class="admin-section">
                <h2>File đã tải lên</h2>
                <p><asp:Literal ID="lit_thanh_toan" runat="server" Mode="Encode" /></p>
                <asp:PlaceHolder ID="ph_trong" runat="server" Visible="false"><p>Chưa có file bàn giao.</p></asp:PlaceHolder>
                <ul class="admin-order-items">
                    <asp:Repeater ID="rpt_file" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <li>
                                <strong><%#: Eval("TenGoc") %></strong><small><%#: HienThiDon.NgayGio(Eval("NgayTao")) %></small>
                                <details><summary class="admin-danger">Gỡ file</summary><p>Khách sẽ không còn tải được file này.</p>
                                    <button type="submit" name="go_file" value="<%#: Eval("Id") %>" class="button button-danger">Xác nhận gỡ</button>
                                </details>
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>
            <section class="admin-section">
                <h2>Thêm file</h2>
                <div class="admin-order-form">
                    <asp:Label runat="server" AssociatedControlID="fu_file" Text="Ảnh hoàn thiện" />
                    <asp:FileUpload ID="fu_file" runat="server" accept="image/png,image/jpeg" aria-describedby="goi-y-tep" />
                    <small id="goi-y-tep">PNG hoặc JPEG, tối đa 5 MB mỗi file và 6 file mỗi đơn.</small>
                </div>
                <asp:Button ID="btn_tai" runat="server" CssClass="button" Text="Tải lên" OnClick="TaiLen" />
            </section>
        </div>
    </asp:PlaceHolder>
</asp:Content>
