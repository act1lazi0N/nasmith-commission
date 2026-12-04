<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="DatCommission.aspx.cs" Inherits="TrangDatCommission" Title="Gửi yêu cầu | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDungNgoaiForm" runat="server">
    <asp:PlaceHolder ID="pnl_dat" runat="server" Visible="false">
        <header class="order-header">
            <h1>Gửi yêu cầu commission</h1>
            <a runat="server" href="~/GioCommission.aspx">Về giỏ commission</a>
        </header>
        <div class="order-layout">
            <form method="post" enctype="multipart/form-data" class="order-form" id="dat-commission">
                <input type="hidden" name="<%= TruongCsrf %>" value="<%: Session[KhoaCsrf] %>" />
                <input type="hidden" name="ma_yeu_cau" value="<%: Ban.MaYeuCau.ToString("D") %>" />
                <input type="hidden" name="tong_da_xem" value="<%: Ban.Tong.ToString(System.Globalization.CultureInfo.InvariantCulture) %>" />
                <input type="hidden" name="dieu_khoan_id" value="<%: Ban.DieuKhoanId %>" />
                <h2>Brief tác phẩm</h2>
                <asp:Panel ID="pnl_loi_gui" runat="server" CssClass="flash flash-error" Visible="false" role="alert">
                    Kiểm tra các mục bên dưới. Nếu đã chọn ảnh tham chiếu, hãy chọn lại ảnh trước khi gửi.
                </asp:Panel>
                <div class="order-field">
                    <label for="tieu-de">Tiêu đề yêu cầu</label>
                    <input type="text" id="tieu-de" name="tieu_de" value="<%: TieuDe %>" maxlength="120" required aria-describedby="loi-tieu-de" />
                    <span id="loi-tieu-de" class="order-field-error"><asp:Literal ID="lit_loi_tieu_de" runat="server" Mode="Encode" /></span>
                </div>
                <div class="order-field">
                    <label for="brief">Brief</label>
                    <div id="goi-y-brief" class="order-hint">Mô tả nhân vật, bố cục và mục đích sử dụng. Từ 30 đến 4000 ký tự.</div>
                    <textarea id="brief" name="brief" minlength="30" maxlength="4000" rows="7" required aria-describedby="goi-y-brief loi-brief"><%: Brief %></textarea>
                    <span id="dem-brief" class="order-hint" aria-hidden="true"></span>
                    <span id="loi-brief" class="order-field-error"><asp:Literal ID="lit_loi_brief" runat="server" Mode="Encode" /></span>
                </div>
                <div class="order-field">
                    <label for="han-mong-muon">Hạn mong muốn <span class="order-hint">(tùy chọn)</span></label>
                    <input type="date" id="han-mong-muon" name="han_mong_muon" min="<%: NgayToiThieu %>" value="<%: Han %>" aria-describedby="goi-y-han loi-han" />
                    <span id="goi-y-han" class="order-hint">Cách hôm nay ít nhất 7 ngày.</span>
                    <span id="loi-han" class="order-field-error"><asp:Literal ID="lit_loi_han" runat="server" Mode="Encode" /></span>
                </div>
                <div class="order-field">
                    <label for="lien-he-them">Liên hệ thêm <span class="order-hint">(tùy chọn)</span></label>
                    <input type="text" id="lien-he-them" name="lien_he_them" value="<%: LienHe %>" maxlength="200" aria-describedby="loi-lien-he" />
                    <span id="loi-lien-he" class="order-field-error"><asp:Literal ID="lit_loi_lien_he" runat="server" Mode="Encode" /></span>
                </div>
                <div class="order-field">
                    <label for="anh-tham-chieu">Ảnh tham chiếu <span class="order-hint">(tùy chọn)</span></label>
                    <input id="anh-tham-chieu" name="anh_tham_chieu" type="file" accept="image/jpeg,image/png" multiple aria-describedby="goi-y-anh loi-anh" />
                    <span id="goi-y-anh" class="order-hint">Tối đa 5 ảnh JPEG hoặc PNG. Mỗi ảnh tối đa 5 MB, cạnh dài tối đa 6000 px.</span>
                    <div id="xem-truoc-anh" class="order-preview"></div>
                    <span id="loi-anh" class="order-field-error"><asp:Literal ID="lit_loi_anh" runat="server" Mode="Encode" /></span>
                </div>
                <div class="order-field">
                    <label class="order-consent">
                        <input type="checkbox" name="dong_y" value="1" <%= DongY ? "checked" : "" %> required aria-describedby="loi-dong-y" />
                        <span>Tôi đã đọc và đồng ý Điều khoản dịch vụ.</span>
                    </label>
                    <a id="lnk_dieu_khoan" runat="server" target="_blank" rel="noopener">Đọc điều khoản phiên bản <asp:Literal ID="lit_phien_ban" runat="server" Mode="Encode" /> (mở thẻ mới)</a>
                    <span id="loi-dong-y" class="order-field-error"><asp:Literal ID="lit_loi_dong_y" runat="server" Mode="Encode" /></span>
                </div>
                <button type="submit" class="button" id="gui-yeu-cau">Gửi yêu cầu</button>
            </form>
            <aside class="order-summary" aria-labelledby="tom-tat-don">
                <h2 id="tom-tat-don">Tóm tắt yêu cầu</h2>
                <asp:Repeater ID="rpt_tom_tat" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <article class="order-quote-line">
                            <figure class="order-mat">
                                <asp:PlaceHolder runat="server" Visible='<%# ((string)Eval("Anh")).Length > 0 %>'>
                                    <img src='<%#: ResolveUrl((string)Eval("Anh")) %>' alt='<%#: Eval("MoTaAnh") %>' />
                                </asp:PlaceHolder>
                                <asp:PlaceHolder runat="server" Visible='<%# ((string)Eval("Anh")).Length == 0 %>'>Chưa có ảnh</asp:PlaceHolder>
                            </figure>
                            <div>
                                <h3><%#: Eval("Ten") %></h3>
                                <asp:Repeater runat="server" DataSource='<%# Eval("TuyChon") %>' EnableViewState="false">
                                    <ItemTemplate><p class="order-hint"><%#: Eval("Ten") %> × <%#: Eval("SoLuong") %></p></ItemTemplate>
                                </asp:Repeater>
                                <p class="order-field-error"><%#: Eval("CanhBao") %></p>
                                <p class="order-money"><%#: HienThiGoi.Gia(Eval("ThanhTien")) %></p>
                            </div>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>
                <dl class="order-totals">
                    <div class="order-total"><dt>Tổng</dt><dd><asp:Literal ID="lit_tong" runat="server" Mode="Encode" /></dd></div>
                    <div><dt>Đặt cọc 50%</dt><dd><asp:Literal ID="lit_coc" runat="server" Mode="Encode" /></dd></div>
                </dl>
                <h3>Quy trình đặt tranh</h3>
                <ol class="order-process">
                    <li>Gửi brief và ảnh tham chiếu.</li>
                    <li>Chờ xác nhận rồi chuyển khoản cọc.</li>
                    <li>Duyệt phác thảo và theo dõi bản vẽ.</li>
                    <li>Thanh toán phần còn lại và nhận tranh.</li>
                </ol>
            </aside>
        </div>
        <script src="<%: ResolveUrl("~/Scripts/dat-commission.js") %>" defer></script>
    </asp:PlaceHolder>
</asp:Content>
