<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="LienHe.aspx.cs" Inherits="QuanTriLienHe" Title="Hộp thư liên hệ | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading"><div><h1>Hộp thư liên hệ</h1><p>Tin nhắn từ biểu mẫu liên hệ trên website.</p></div></header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_ket_qua" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_danh_sach" runat="server" Visible="false">
        <div class="admin-actions">
            <asp:HyperLink ID="lnk_tat_ca" runat="server" NavigateUrl="~/Admin/LienHe.aspx" CssClass="button button-secondary" Text="Tất cả" />
            <asp:HyperLink ID="lnk_chua_doc" runat="server" NavigateUrl="~/Admin/LienHe.aspx?chuaDoc=1" CssClass="button button-secondary" Text="Chưa đọc" />
        </div>
        <asp:PlaceHolder ID="ph_trong" runat="server" Visible="false"><p>Không có tin nhắn phù hợp.</p></asp:PlaceHolder>
        <asp:PlaceHolder ID="ph_bang" runat="server" Visible="false">
            <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Danh sách liên hệ">
                <table class="admin-table admin-category-table">
                    <thead><tr><th scope="col">Tiêu đề</th><th scope="col">Người gửi</th><th scope="col">Nhận lúc</th><th scope="col">Trạng thái</th></tr></thead>
                    <tbody>
                        <asp:Repeater ID="rpt_thu" runat="server" EnableViewState="false">
                            <ItemTemplate><tr>
                                <th scope="row" class="admin-name"><asp:HyperLink runat="server"
                                    NavigateUrl='<%# UrlThu(Eval("Id")) %>' Text='<%#: Eval("TieuDe") %>' /></th>
                                <td><%#: Eval("HoTen") %></td>
                                <td class="admin-nowrap"><%#: HienThiDon.NgayGio(Eval("NgayTao")) %></td>
                                <td class="admin-nowrap"><span class="admin-badge admin-badge-muted"><%#: Eval("DocLuc") == DBNull.Value ? "Chưa đọc" : "Đã đọc" %></span></td>
                            </tr></ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </asp:PlaceHolder>
        <asp:Panel ID="pnl_trang" runat="server" CssClass="admin-actions admin-pager" Visible="false">
            <asp:HyperLink ID="lnk_truoc" runat="server" CssClass="button button-secondary" Text="Trang trước" />
            <asp:Literal ID="lit_trang" runat="server" Mode="Encode" />
            <asp:HyperLink ID="lnk_sau" runat="server" CssClass="button button-secondary" Text="Trang sau" />
        </asp:Panel>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="ph_thu" runat="server" Visible="false">
        <a runat="server" href="~/Admin/LienHe.aspx" class="admin-back">← Hộp thư</a>
        <section class="admin-section">
            <h2><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h2>
            <dl class="admin-order-facts">
                <div><dt>Người gửi</dt><dd><asp:Literal ID="lit_ten" runat="server" Mode="Encode" /></dd></div>
                <div><dt>Email</dt><dd><asp:Literal ID="lit_email" runat="server" Mode="Encode" /></dd></div>
                <div><dt>Nhận lúc</dt><dd><asp:Literal ID="lit_ngay" runat="server" Mode="Encode" /></dd></div>
            </dl>
            <p class="admin-order-note"><asp:Literal ID="lit_noi_dung" runat="server" Mode="Encode" /></p>
            <asp:Button ID="btn_doc" runat="server" CssClass="button" Text="Đánh dấu đã đọc" OnClick="DaDoc" />
        </section>
    </asp:PlaceHolder>
</asp:Content>
