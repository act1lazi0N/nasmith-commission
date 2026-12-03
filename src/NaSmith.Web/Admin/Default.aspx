<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="Default.aspx.cs" Inherits="QuanTriTongQuan" Title="Tổng quan quản trị | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <h1>Tổng quan</h1>
        <div class="admin-actions">
            <a id="lnk_them_goi" runat="server" href="~/Admin/GoiSua.aspx" class="button">Thêm gói</a>
            <a runat="server" href="~/Admin/DanhMucSua.aspx" class="button button-secondary">Thêm danh mục</a>
        </div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_tong_quan" runat="server" Visible="false">
        <dl class="admin-metrics">
            <div><dt>Gói đang nhận</dt><dd><asp:Literal ID="lit_goi" runat="server" Mode="Encode" /></dd></div>
            <div><dt>Tổng slot còn</dt><dd><asp:Literal ID="lit_slot" runat="server" Mode="Encode" /></dd></div>
            <div><dt>Đơn chờ xác nhận</dt><dd><asp:Literal ID="lit_cho" runat="server" Mode="Encode" /></dd></div>
            <div><dt>Đơn đang vẽ</dt><dd><asp:Literal ID="lit_ve" runat="server" Mode="Encode" /></dd></div>
        </dl>
        <section class="admin-section" aria-labelledby="don-gan-day">
            <h2 id="don-gan-day">Đơn mới nhất</h2>
            <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Đơn mới nhất">
                <asp:GridView ID="gv_don" runat="server" AutoGenerateColumns="false" CssClass="admin-table"
                    GridLines="None" EmptyDataText="Chưa có đơn commission." UseAccessibleHeader="true">
                    <Columns>
                        <asp:BoundField DataField="Ma" HeaderText="Mã đơn" />
                        <asp:BoundField DataField="HoTen" HeaderText="Khách" />
                        <asp:TemplateField HeaderText="Trạng thái">
                            <ItemTemplate><%#: HienThiDon.TrangThai(Eval("TrangThai")) %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Tổng tiền" HeaderStyle-CssClass="admin-number" ItemStyle-CssClass="admin-number">
                            <ItemTemplate><%#: HienThiGoi.Gia(Eval("TongTien")) %></ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </section>
    </asp:PlaceHolder>
</asp:Content>
