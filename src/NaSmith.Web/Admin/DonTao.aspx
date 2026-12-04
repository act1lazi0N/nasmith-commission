<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DonTao.aspx.cs" Inherits="QuanTriDonTao" Title="Tạo đơn hộ khách | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <a runat="server" href="~/Admin/Don.aspx" class="admin-back">← Đơn commission</a>
    <header class="admin-heading">
        <div><h1>Tạo đơn hộ khách</h1><p>Chọn tài khoản khách hàng và các tác phẩm đã thống nhất.</p></div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>

    <asp:Panel ID="pnl_tao" runat="server" CssClass="admin-edit" Visible="false">
        <section class="admin-section" aria-labelledby="muc-khach">
            <h2 id="muc-khach">Khách hàng</h2>
            <asp:Panel runat="server" CssClass="admin-order-form" DefaultButton="btn_khach">
                <div class="admin-fields admin-order-lookup">
                    <div><asp:Label runat="server" AssociatedControlID="txt_khach" Text="Email hoặc số điện thoại" />
                        <asp:TextBox ID="txt_khach" runat="server" MaxLength="254" CssClass="field-control" /></div>
                    <asp:Button ID="btn_khach" runat="server" CssClass="button button-secondary" Text="Tìm khách" OnClick="TimKhach" />
                </div>
                <p class="admin-success" role="status"><asp:Literal ID="lit_khach" runat="server" Mode="Encode" /></p>
            </asp:Panel>
        </section>

        <section class="admin-section" aria-labelledby="muc-tac-pham">
            <h2 id="muc-tac-pham">Tác phẩm</h2>
            <p>Mỗi lần thêm giữ cấu hình riêng. Tối đa 6 tác phẩm trong một đơn.</p>
            <div class="admin-fields admin-order-lookup">
                <div><asp:Label runat="server" AssociatedControlID="ddl_goi" Text="Gói còn slot" />
                    <asp:DropDownList ID="ddl_goi" runat="server" CssClass="field-control" /></div>
                <asp:Button ID="btn_chon_goi" runat="server" CssClass="button button-secondary" Text="Chọn gói" OnClick="ChonGoi" />
            </div>
            <asp:Panel ID="pnl_tuy_chon" runat="server" CssClass="admin-order-form" Visible="false">
                <h3><asp:Literal ID="lit_goi" runat="server" Mode="Encode" /></h3>
                <div class="admin-fields">
                    <asp:Repeater ID="rpt_tuy_chon" runat="server">
                        <ItemTemplate>
                            <div>
                                <label for="<%#: GioCommission.MaTruong((int)Eval("Id")) %>"><%#: Eval("Ten") %> · <%#: HienThiGoi.Gia(Eval("GiaThem")) %></label>
                                <input id="<%#: GioCommission.MaTruong((int)Eval("Id")) %>" name="<%#: GioCommission.MaTruong((int)Eval("Id")) %>"
                                    class="field-control" type="number" min="0" max="<%#: Eval("SoLuongToiDa") %>"
                                    value="<%#: SoLuongVuaNhap((int)Eval("Id")) %>" />
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
                <asp:Button ID="btn_them" runat="server" CssClass="button button-secondary" Text="Thêm tác phẩm" OnClick="ThemTacPham" />
            </asp:Panel>
            <ul class="admin-order-items">
                <asp:Repeater ID="rpt_tac_pham" runat="server" OnItemCommand="XoaTacPham">
                    <ItemTemplate>
                        <li>
                            <div class="admin-order-row">
                                <div><strong><%#: Eval("Ten") %></strong><small class="admin-order-option"><%#: Eval("TuyChon") %></small></div>
                                <asp:LinkButton runat="server" CommandName="Xoa" CommandArgument='<%# Eval("Ma") %>' CssClass="admin-danger" Text="Bỏ tác phẩm" />
                            </div>
                            <p class='<%# (bool)Eval("HopLe") ? "" : "admin-error" %>'><%#: Eval("Gia") %></p>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ul>
            <asp:PlaceHolder ID="ph_tam_tinh" runat="server" Visible="false">
                <dl class="admin-order-facts">
                    <div><dt>Tạm tính</dt><dd><asp:Literal ID="lit_tong" runat="server" Mode="Encode" /></dd></div>
                    <div><dt>Đặt cọc</dt><dd><asp:Literal ID="lit_coc" runat="server" Mode="Encode" /></dd></div>
                </dl>
            </asp:PlaceHolder>
        </section>

        <section class="admin-section" aria-labelledby="muc-yeu-cau">
            <h2 id="muc-yeu-cau">Yêu cầu của khách</h2>
            <div class="admin-order-form">
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_tieu_de" Text="Tiêu đề" />
                    <asp:TextBox ID="txt_tieu_de" runat="server" CssClass="field-control" MaxLength="120" />
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_brief" Text="Mô tả yêu cầu" />
                    <asp:TextBox ID="txt_brief" runat="server" CssClass="field-control" TextMode="MultiLine" Rows="5" maxlength="4000" />
                    <small>30–4000 ký tự.</small>
                </div>
                <div class="admin-fields">
                    <div><asp:Label runat="server" AssociatedControlID="txt_lien_he" Text="Liên hệ bổ sung (không bắt buộc)" />
                        <asp:TextBox ID="txt_lien_he" runat="server" CssClass="field-control" MaxLength="200" /></div>
                    <div><asp:Label runat="server" AssociatedControlID="txt_han" Text="Hạn mong muốn (không bắt buộc)" />
                        <asp:TextBox ID="txt_han" runat="server" CssClass="field-control" TextMode="Date" />
                        <small>Cách hôm nay ít nhất 7 ngày.</small></div>
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="fu_anh" Text="Ảnh tham chiếu (không bắt buộc)" />
                    <asp:FileUpload ID="fu_anh" runat="server" AllowMultiple="true" accept="image/jpeg,image/png" aria-describedby="gioi-han-anh" />
                    <small id="gioi-han-anh">Chọn ảnh trước khi tạo đơn. Tối đa 5 ảnh JPEG hoặc PNG, mỗi ảnh tối đa 5 MB.</small>
                </div>
                <asp:PlaceHolder ID="ph_dieu_khoan" runat="server" Visible="false">
                    <div>
                        <asp:HyperLink ID="lnk_dieu_khoan" runat="server" Target="_blank" rel="noopener" />
                        <asp:CheckBox ID="chk_dong_y" runat="server" CssClass="order-consent" Text="Khách đã đồng ý phiên bản điều khoản đang áp dụng." />
                    </div>
                </asp:PlaceHolder>
            </div>
        </section>
        <div class="admin-actions admin-form-actions">
            <asp:Button ID="btn_tao" runat="server" CssClass="button" Text="Tạo đơn" OnClick="Tao" />
            <a runat="server" href="~/Admin/Don.aspx" class="button button-secondary">Hủy</a>
        </div>
    </asp:Panel>
</asp:Content>
