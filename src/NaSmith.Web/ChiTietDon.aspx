<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="ChiTietDon.aspx.cs" Inherits="TrangChiTietDon" Title="Chi tiết đơn | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDungNgoaiForm" runat="server">
    <asp:PlaceHolder ID="pnl_don" runat="server" Visible="false">
        <header class="order-header">
            <a runat="server" href="~/DonCuaToi.aspx">Đơn của tôi</a>
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h1>
            <p class="order-hint"><%: Ma %> · Gửi lúc <asp:Literal ID="lit_ngay_tao" runat="server" Mode="Encode" /></p>
            <asp:HyperLink ID="lnk_danh_gia" runat="server" CssClass="button button-secondary" Text="Đánh giá đơn" Visible="false" />
        </header>
        <asp:Panel ID="pnl_thong_bao" runat="server" CssClass="flash flash-success" role="status" Visible="false">
            <asp:Literal ID="lit_thong_bao" runat="server" Mode="Encode" />
        </asp:Panel>
        <section class="order-section order-tracking" aria-labelledby="theo-doi-don">
            <h2 id="theo-doi-don">Trạng thái đơn</h2>
            <asp:Panel ID="pnl_ket_thuc" runat="server" CssClass="order-ended" Visible="false">
                <strong><asp:Literal ID="lit_ket_thuc" runat="server" Mode="Encode" /></strong>
                <asp:Literal ID="lit_ngay_ket_thuc" runat="server" Mode="Encode" />
            </asp:Panel>
            <ol class="order-stepper">
                <asp:Repeater ID="rpt_buoc" runat="server" EnableViewState="false">
                    <ItemTemplate>
                        <li class='<%# (bool)Eval("DaQua") ? "order-step order-step-reached" : "order-step" %>'
                            aria-current='<%# (bool)Eval("HienTai") ? "step" : "false" %>'>
                            <span><%#: Eval("Ten") %></span>
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("HienTai") %>'><small>Hiện tại</small></asp:PlaceHolder>
                            <small class="order-step-date"><%#: Eval("ThoiDiem") %></small>
                        </li>
                    </ItemTemplate>
                </asp:Repeater>
            </ol>
        </section>
        <div class="order-layout">
            <div class="order-detail-main">
                <section class="order-section" aria-labelledby="tien-do-don">
                    <h2 id="tien-do-don">Dòng thời gian tiến độ</h2>
                    <asp:PlaceHolder ID="pnl_chua_tien_do" runat="server" Visible="false"><p>Chưa có cập nhật tiến độ.</p></asp:PlaceHolder>
                    <asp:Repeater ID="rpt_tien_do" runat="server" EnableViewState="false">
                        <HeaderTemplate><ol class="order-timeline"></HeaderTemplate>
                        <ItemTemplate>
                            <li>
                                <p class="order-hint"><%#: HienThiDon.NgayGio(Eval("ThoiDiem")) %></p>
                                <h3><%#: Eval("TieuDe") %></h3>
                                <p class="order-copy"><%#: Eval("GhiChu") %></p>
                                <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("CoAnh") %>'>
                                    <figure class="order-mat order-progress-art">
                                        <a href='<%#: ResolveUrl(HienThiDon.Anh(Eval("Id"), true)) %>'>
                                            <img loading="lazy" src='<%#: ResolveUrl(HienThiDon.Anh(Eval("Id"), true)) %>' alt='Ảnh tiến độ <%#: Eval("TieuDe") %>' />
                                        </a>
                                    </figure>
                                </asp:PlaceHolder>
                            </li>
                        </ItemTemplate>
                        <FooterTemplate></ol></FooterTemplate>
                    </asp:Repeater>
                </section>
                <asp:PlaceHolder ID="ph_duyet_phac_thao" runat="server" Visible="false">
                    <section class="order-section" aria-labelledby="duyet-phac-thao">
                        <h2 id="duyet-phac-thao">Duyệt phác thảo</h2>
                        <p>Kiểm tra phác thảo trong dòng thời gian trước khi phản hồi.</p>
                        <form method="post" class="order-response">
                            <input type="hidden" name="<%= TruongCsrf %>" value="<%: Session[KhoaCsrf] %>" />
                            <input type="hidden" name="phien_ban" value="<%: PhienBan %>" />
                            <asp:PlaceHolder ID="ph_yeu_cau_sua" runat="server">
                                <div class="order-field">
                                    <label for="ghi-chu-phac-thao">Yêu cầu chỉnh sửa</label>
                                    <textarea id="ghi-chu-phac-thao" name="ghi_chu_phac_thao" rows="3" maxlength="500"><%: Request.Form["ghi_chu_phac_thao"] %></textarea>
                                </div>
                            </asp:PlaceHolder>
                            <div class="admin-actions">
                                <button type="submit" name="phan_hoi" value="duyet" class="button">Duyệt phác thảo</button>
                                <asp:PlaceHolder ID="ph_nut_sua" runat="server">
                                    <button type="submit" name="phan_hoi" value="sua" class="button button-secondary">Yêu cầu sửa</button>
                                </asp:PlaceHolder>
                            </div>
                        </form>
                    </section>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="ph_lich_su_phac_thao" runat="server" Visible="false">
                    <section class="order-section" aria-labelledby="phan-hoi-phac-thao">
                        <h2 id="phan-hoi-phac-thao">Phản hồi phác thảo</h2>
                        <ul class="admin-order-events">
                            <asp:Repeater ID="rpt_phan_hoi" runat="server" EnableViewState="false">
                                <ItemTemplate>
                                    <li><strong><%#: (string)Eval("TrangThaiMoi") == "dang_hoan_thien" ? "Đã duyệt" : "Yêu cầu sửa" %></strong>
                                        <small><%#: HienThiDon.NgayGio(Eval("ThoiDiem")) %></small>
                                        <p class="admin-order-note"><%#: Eval("GhiChu") %></p></li>
                                </ItemTemplate>
                            </asp:Repeater>
                        </ul>
                    </section>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="ph_ban_giao" runat="server" Visible="false">
                    <section class="order-section" aria-labelledby="tep-ban-giao">
                        <h2 id="tep-ban-giao">File bàn giao</h2>
                        <asp:PlaceHolder ID="ph_file_cho" runat="server">
                            <p><asp:Literal ID="lit_file_cho" runat="server" Mode="Encode" /></p>
                        </asp:PlaceHolder>
                        <asp:Repeater ID="rpt_file" runat="server" EnableViewState="false">
                            <HeaderTemplate><ul class="order-downloads"></HeaderTemplate>
                            <ItemTemplate><li><asp:HyperLink runat="server" NavigateUrl='<%# HienThiDon.TepBanGiao(Eval("Id")) %>'
                                Text='<%#: "Tải " + Eval("TenGoc") %>' /></li></ItemTemplate>
                            <FooterTemplate></ul></FooterTemplate>
                        </asp:Repeater>
                    </section>
                </asp:PlaceHolder>
                <section class="order-section" aria-labelledby="tac-pham-don">
                    <h2 id="tac-pham-don">Tác phẩm</h2>
                    <asp:Repeater ID="rpt_tac_pham" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <article class="order-item">
                                <p class="cart-line-category"><%#: Eval("TenDanhMuc") %></p>
                                <h3><%#: Eval("TenGoi") %></h3>
                                <dl class="order-totals">
                                    <div><dt>Giá gói</dt><dd><%#: HienThiGoi.Gia(Eval("GiaGoi")) %></dd></div>
                                    <asp:Repeater runat="server" DataSource='<%# Eval("TuyChon") %>' EnableViewState="false">
                                        <ItemTemplate>
                                            <div><dt><%#: Eval("TenTuyChon") %> × <%#: Eval("SoLuong") %></dt>
                                                <dd><%#: HienThiGoi.Gia((decimal)Eval("GiaThem") * (int)Eval("SoLuong")) %></dd></div>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <div class="order-total"><dt>Thành tiền</dt><dd><%#: HienThiGoi.Gia(Eval("ThanhTien")) %></dd></div>
                                </dl>
                            </article>
                        </ItemTemplate>
                    </asp:Repeater>
                </section>
                <section class="order-section" aria-labelledby="brief-don">
                    <h2 id="brief-don">Brief và ảnh tham chiếu</h2>
                    <p class="order-copy"><asp:Literal ID="lit_brief" runat="server" Mode="Encode" /></p>
                    <asp:PlaceHolder ID="pnl_han" runat="server" Visible="false">
                        <p>Hạn mong muốn · <asp:Literal ID="lit_han" runat="server" Mode="Encode" /></p>
                    </asp:PlaceHolder>
                    <asp:PlaceHolder ID="pnl_lien_he" runat="server" Visible="false">
                        <p>Liên hệ thêm · <asp:Literal ID="lit_lien_he" runat="server" Mode="Encode" /></p>
                    </asp:PlaceHolder>
                    <div class="order-references">
                        <asp:Repeater ID="rpt_anh" runat="server" EnableViewState="false">
                            <ItemTemplate>
                                <figure>
                                    <a class="order-mat" href='<%#: ResolveUrl(HienThiDon.Anh(Eval("Id"))) %>' target="_blank" rel="noopener">
                                        <img loading="lazy" src='<%#: ResolveUrl(HienThiDon.Anh(Eval("Id"))) %>' alt='Mở ảnh <%#: Eval("TenGoc") %> (thẻ mới)' />
                                    </a>
                                    <figcaption><%#: Eval("TenGoc") %></figcaption>
                                </figure>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </section>
            </div>
            <aside class="order-summary" aria-labelledby="thanh-toan-don">
                <h2 id="thanh-toan-don">Thanh toán</h2>
                <dl class="order-totals">
                    <div><dt>Tổng</dt><dd><asp:Literal ID="lit_tong" runat="server" Mode="Encode" /></dd></div>
                    <div><dt>Tiền cọc</dt><dd><asp:Literal ID="lit_coc" runat="server" Mode="Encode" /></dd></div>
                    <div><dt>Đã thanh toán</dt><dd><asp:Literal ID="lit_da_tra" runat="server" Mode="Encode" /></dd></div>
                    <div class="order-total"><dt>Còn lại</dt><dd><asp:Literal ID="lit_con_lai" runat="server" Mode="Encode" /></dd></div>
                </dl>
                <asp:Panel ID="pnl_chuyen_khoan" runat="server" CssClass="order-transfer" Visible="false">
                    <h3>Hướng dẫn chuyển khoản</h3>
                    <dl class="order-totals">
                        <div><dt>Số tiền</dt><dd><asp:Literal ID="lit_tien_chuyen" runat="server" Mode="Encode" /></dd></div>
                        <div><dt>Ngân hàng</dt><dd><asp:Literal ID="lit_ngan_hang" runat="server" Mode="Encode" /></dd></div>
                        <div><dt>Số tài khoản</dt><dd><asp:Literal ID="lit_so_tai_khoan" runat="server" Mode="Encode" /></dd></div>
                        <div><dt>Chủ tài khoản</dt><dd><asp:Literal ID="lit_chu_tai_khoan" runat="server" Mode="Encode" /></dd></div>
                        <div><dt>Nội dung</dt><dd><asp:Literal ID="lit_noi_dung_ck" runat="server" Mode="Encode" /></dd></div>
                    </dl>
                    <asp:PlaceHolder ID="pnl_ngan_hang_demo" runat="server" Visible="false"><p class="order-hint">Thông tin ngân hàng demo dành cho đồ án.</p></asp:PlaceHolder>
                </asp:Panel>
                <p>Số lượt sửa còn lại · <strong><asp:Literal ID="lit_luot_sua" runat="server" Mode="Encode" /></strong></p>
                <p><a id="lnk_dieu_khoan" runat="server">Điều khoản đã đồng ý · bản <asp:Literal ID="lit_phien_ban" runat="server" Mode="Encode" /></a></p>
                <asp:PlaceHolder ID="pnl_huy" runat="server" Visible="false">
                    <details class="order-cancel">
                        <summary class="button button-danger">Hủy đơn</summary>
                        <form method="post">
                            <p>Xác nhận hủy đơn <%: Ma %> và trả lại slot đã giữ.</p>
                            <input type="hidden" name="<%= TruongCsrf %>" value="<%: Session[KhoaCsrf] %>" />
                            <input type="hidden" name="phien_ban" value="<%: PhienBan %>" />
                            <button type="submit" name="btn_huy" value="1" class="button button-danger">Xác nhận hủy đơn</button>
                        </form>
                    </details>
                </asp:PlaceHolder>
            </aside>
        </div>
    </asp:PlaceHolder>
</asp:Content>
