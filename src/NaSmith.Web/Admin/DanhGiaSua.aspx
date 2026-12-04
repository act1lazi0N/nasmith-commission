<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DanhGiaSua.aspx.cs" Inherits="QuanTriDanhGiaSua" Title="Xử lý đánh giá | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <a runat="server" href="~/Admin/DanhGia.aspx" class="admin-back">← Đánh giá</a>
    <header class="admin-heading">
        <div>
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" Text="Đánh giá" /></h1>
            <p><asp:Literal ID="lit_goi" runat="server" Mode="Encode" /></p>
        </div>
        <asp:Label ID="lbl_trang_thai" runat="server" Visible="false" />
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_thong_bao" runat="server" Mode="Encode" /></p>

    <asp:PlaceHolder ID="ph_noi_dung" runat="server" Visible="false">
        <div class="admin-edit">
            <asp:Panel ID="pnl_xac_nhan" runat="server" CssClass="admin-danger-zone" Visible="false">
                <h2>Xác nhận xóa đánh giá</h2>
                <p>Bài sẽ được gỡ khỏi website và chuyển sang bộ lọc Đã xóa.</p>
                <div class="admin-actions">
                    <asp:Button ID="btn_xoa" runat="server" CssClass="button button-danger" Text="Xóa đánh giá" OnClick="Xoa" />
                    <asp:HyperLink ID="lnk_huy_xoa" runat="server" CssClass="button button-secondary" Text="Hủy" />
                </div>
            </asp:Panel>

            <section class="admin-section" aria-labelledby="noi-dung-danh-gia">
                <h2 id="noi-dung-danh-gia">Nội dung đánh giá</h2>
                <asp:PlaceHolder ID="ph_nguon" runat="server" Visible="false">
                    <div class="admin-order-row">
                        <p><asp:Literal ID="lit_nguon" runat="server" Mode="Encode" /></p>
                        <asp:HyperLink ID="lnk_don" runat="server" Visible="false" />
                    </div>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="ph_doc" runat="server" Visible="false">
                    <dl class="admin-order-facts">
                        <div><dt>Tên hiển thị</dt><dd><asp:Literal ID="lit_ten" runat="server" Mode="Encode" /></dd></div>
                        <div><dt>Điểm đánh giá</dt><dd><asp:Literal ID="lit_diem" runat="server" Mode="Encode" /></dd></div>
                    </dl>
                    <p class="admin-order-note"><asp:Literal ID="lit_noi_dung" runat="server" Mode="Encode" /></p>
                </asp:PlaceHolder>

                <asp:Panel ID="pnl_sua" runat="server" CssClass="admin-order-form" DefaultButton="btn_luu" Visible="false">
                    <asp:PlaceHolder ID="ph_chon_goi" runat="server" Visible="false">
                        <div>
                            <asp:Label runat="server" AssociatedControlID="ddl_goi" Text="Gói commission" />
                            <asp:DropDownList ID="ddl_goi" runat="server" CssClass="field-control" />
                        </div>
                    </asp:PlaceHolder>
                    <div class="admin-fields">
                        <div>
                            <asp:Label runat="server" AssociatedControlID="txt_ten" Text="Tên hiển thị" />
                            <asp:TextBox ID="txt_ten" runat="server" CssClass="field-control" MaxLength="80" />
                        </div>
                        <div>
                            <asp:Label runat="server" AssociatedControlID="ddl_sao" Text="Điểm đánh giá" />
                            <asp:DropDownList ID="ddl_sao" runat="server" CssClass="field-control" />
                        </div>
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txt_noi_dung" Text="Nhận xét" />
                        <asp:TextBox ID="txt_noi_dung" runat="server" CssClass="field-control" TextMode="MultiLine" Rows="5" maxlength="1000" />
                        <small>10–1000 ký tự.</small>
                    </div>
                    <div class="admin-actions">
                        <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu đánh giá" OnClick="Luu" />
                        <a runat="server" href="~/Admin/DanhGia.aspx" class="button button-secondary">Quay lại</a>
                    </div>
                </asp:Panel>
            </section>

            <asp:PlaceHolder ID="ph_duyet" runat="server" Visible="false">
                <section class="admin-section" aria-labelledby="kiem-duyet">
                    <h2 id="kiem-duyet">Kiểm duyệt</h2>
                    <div class="admin-actions">
                        <asp:Button ID="btn_duyet" runat="server" CssClass="button" Text="Duyệt công khai"
                            OnClick="KiemDuyet" CommandArgument="duyet" Visible="false" />
                        <asp:Button ID="btn_an" runat="server" CssClass="button button-secondary" Text="Ẩn đánh giá"
                            OnClick="KiemDuyet" CommandArgument="an" Visible="false" />
                    </div>
                </section>
            </asp:PlaceHolder>
            <asp:PlaceHolder ID="ph_xoa" runat="server" Visible="false">
                <div class="admin-danger-zone">
                    <h2>Gỡ đánh giá</h2>
                    <asp:HyperLink ID="lnk_xoa" runat="server" CssClass="admin-danger" Text="Xóa đánh giá" />
                </div>
            </asp:PlaceHolder>
            <p class="order-hint"><asp:Literal ID="lit_cap_nhat" runat="server" Mode="Encode" /></p>
        </div>
    </asp:PlaceHolder>
</asp:Content>
