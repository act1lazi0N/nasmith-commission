<%@ Page Language="C#" MasterPageFile="~/Site.master" CodeFile="Default.aspx.cs" Inherits="TrangChu" Title="NaSmith | Tranh vẽ theo yêu cầu" %>
<%@ Register Src="~/Controls/TheGoiCommission.ascx" TagPrefix="ns" TagName="TheGoi" %>
<%@ Register Src="~/Controls/DanhGiaCongKhai.ascx" TagPrefix="ns" TagName="DanhGiaCongKhai" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <div class="trien-lam">
        <section class="mo-dau" aria-labelledby="tieu-de-trang-chu">
            <div class="loi-mo-dau">
                <p class='<%= ConSlot ? "nhan-nho trang-thai-nhan-don dang-mo" : "nhan-nho trang-thai-nhan-don" %>'>
                    NaSmith · <%= ConSlot ? "Commission đang mở" : "Tạm đóng nhận commission" %>
                </p>
                <h1 id="tieu-de-trang-chu">Tranh kể<br /> <em>chuyện</em>.</h1>
                <p class="loi-gioi-thieu">NaSmith vẽ theo yêu cầu, từ chân dung đến minh họa có bối cảnh. Gửi ý tưởng để cùng tìm nét riêng cho nhân vật của bạn.</p>
                <div class="nut-mo-dau">
                    <a class="button" runat="server" href="~/BangGia.aspx">Xem bảng giá</a>
                    <asp:HyperLink ID="lnk_anh_mau" runat="server" NavigateUrl="#anh-mau"
                        CssClass="button button-secondary" Text="Xem phòng tranh" />
                </div>
            </div>
            <asp:Repeater ID="rpt_anh_mo_dau" runat="server" EnableViewState="false">
                <ItemTemplate>
                    <figure class="tranh-mo-dau" style='--rong-anh: <%#: Eval("RongAnh") %>; --cao-anh: <%#: Eval("CaoAnh") %>'>
                        <a class="khung-tranh khung-theo-anh" href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>
                            <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>'
                                width='<%#: Eval("RongAnh") %>' height='<%#: Eval("CaoAnh") %>' fetchpriority="high" />
                        </a>
                        <figcaption class="nhan-tranh-mo-dau">
                            <div>
                                <p class="nhan-nho"><%#: Eval("TenDanhMuc") %></p>
                                <p class="ten-tranh"><%#: Eval("Ten") %></p>
                                <small class="ghi-cong">
                                    <asp:PlaceHolder runat="server" Visible='<%# Convert.ToString(Eval("TacGia")).Length > 0 %>'>
                                        <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("NguonUrl")) %>'><asp:Literal runat="server" Mode="Encode" Text='<%# Eval("TacGia") %>' /></asp:HyperLink> ·
                                    </asp:PlaceHolder>
                                    <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>' Text="CC BY 4.0" />
                                </small>
                            </div>
                            <div class="gia-va-lien-ket">
                                <span class="chu-so">từ <%#: HienThiGoi.Gia(Eval("Gia")) %></span>
                                <a href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>Xem gói <span aria-hidden="true">↗</span></a>
                            </div>
                        </figcaption>
                    </figure>
                </ItemTemplate>
            </asp:Repeater>
        </section>

        <section class="dai-so-lieu" aria-label="Số liệu commission" data-hien-dan>
            <dl>
                <div>
                    <dt class="nhan-nho">Gói đang nhận</dt>
                    <dd class="chu-so"><asp:Literal ID="lit_so_goi" runat="server" Mode="Encode" /></dd>
                </div>
                <div>
                    <dt class="nhan-nho">Kiểu tranh</dt>
                    <dd class="chu-so"><asp:Literal ID="lit_so_danh_muc" runat="server" Mode="Encode" /></dd>
                </div>
                <div>
                    <dt class="nhan-nho">Slot còn</dt>
                    <dd class="chu-so"><asp:Literal ID="lit_tong_slot" runat="server" Mode="Encode" /></dd>
                </div>
                <div>
                    <dt class="nhan-nho">Giá từ</dt>
                    <dd class="chu-so gia-khoi-diem"><asp:Literal ID="lit_gia_tu" runat="server" Mode="Encode" /></dd>
                </div>
            </dl>
        </section>

        <asp:PlaceHolder ID="pnl_moi" runat="server">
            <section id="anh-mau" class="muc-trien-lam" aria-labelledby="tieu-de-anh-mau">
                <h2 id="tieu-de-anh-mau" data-hien-dan>Phòng trưng bày</h2>
                <div class="phong-tranh">
                    <asp:Repeater ID="rpt_moi" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <figure data-hien-dan style='--rong-anh: <%#: Eval("RongAnh") %>; --cao-anh: <%#: Eval("CaoAnh") %>'>
                                <a class='<%#: Container.ItemIndex == 0 ? "khung-tranh khung-theo-anh" : "khung-tranh" %>'
                                    href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>
                                    <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>'
                                        width='<%#: Eval("RongAnh") %>' height='<%#: Eval("CaoAnh") %>' loading="lazy" decoding="async" />
                                </a>
                                <figcaption>
                                    <p class="ten-tranh"><%#: Eval("MoTaAnh") %></p>
                                    <small class="ghi-cong">
                                        <asp:PlaceHolder runat="server" Visible='<%# Convert.ToString(Eval("TacGia")).Length > 0 %>'>
                                            <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("NguonUrl")) %>'><asp:Literal runat="server" Mode="Encode" Text='<%# Eval("TacGia") %>' /></asp:HyperLink> ·
                                        </asp:PlaceHolder>
                                        <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>' Text="CC BY 4.0" />
                                    </small>
                                </figcaption>
                            </figure>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </section>
        </asp:PlaceHolder>

        <asp:PlaceHolder ID="pnl_danh_muc" runat="server">
            <section class="muc-trien-lam" aria-labelledby="tieu-de-danh-muc" data-hien-dan>
                <h2 id="tieu-de-danh-muc">Mục lục kiểu tranh</h2>
                <ol class="muc-luc-kieu-tranh" role="list">
                    <asp:Repeater ID="rpt_danh_muc" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <li class="dong-kieu-tranh">
                                <a class="lien-ket-kieu-tranh" href='<%#: ResolveUrl(HienThiGoi.DanhMuc(Eval("Id"))) %>'>
                                    <span class="so-thu-tu chu-so" aria-hidden="true"><%#: (Container.ItemIndex + 1).ToString("00") %></span>
                                    <span>
                                        <span class="ten-kieu-tranh"><%#: Eval("Ten") %></span>
                                        <span class="mo-ta-kieu-tranh"><%#: Eval("MoTa") %></span>
                                    </span>
                                    <span class="chu-so so-goi-theo-kieu"><%#: Eval("SoGoi") %> gói</span>
                                    <span class="mui-ten" aria-hidden="true">↗</span>
                                </a>
                                <asp:PlaceHolder runat="server" Visible='<%# HienThiGoi.Anh(Eval("TenTep")).Length > 0 %>'>
                                    <figure class="tranh-dai-dien">
                                        <a class="khung-tranh" href='<%#: Eval("GoiId") == DBNull.Value ? "" : ResolveUrl(HienThiGoi.ChiTiet(Eval("GoiId"))) %>'>
                                            <img src='<%#: ResolveUrl(HienThiGoi.Anh(Eval("TenTep"))) %>' alt='<%#: Eval("MoTaAnh") %>' loading="lazy" decoding="async" />
                                        </a>
                                        <figcaption>
                                            <small class="ghi-cong">
                                                <asp:PlaceHolder runat="server" Visible='<%# Convert.ToString(Eval("TacGia")).Length > 0 %>'>
                                                    <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("NguonUrl")) %>'><asp:Literal runat="server" Mode="Encode" Text='<%# Eval("TacGia") %>' /></asp:HyperLink> ·
                                                </asp:PlaceHolder>
                                                <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>' Text="CC BY 4.0" />
                                            </small>
                                        </figcaption>
                                    </figure>
                                </asp:PlaceHolder>
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ol>
            </section>
        </asp:PlaceHolder>

        <section class="muc-trien-lam" aria-labelledby="tieu-de-quy-trinh" data-hien-dan>
            <h2 id="tieu-de-quy-trinh">Quy trình đặt tranh</h2>
            <ol class="cac-buoc" role="list">
                <li>
                    <h3>Chọn gói</h3>
                    <p>Chọn kiểu tranh và các tùy chọn phù hợp với ý tưởng của bạn.</p>
                </li>
                <li>
                    <h3>Gửi brief và ảnh tham chiếu</h3>
                    <p>Gửi mô tả nhân vật và ảnh tham chiếu để NaSmith xác nhận yêu cầu trước khi đặt cọc.</p>
                </li>
                <li>
                    <h3>Duyệt phác thảo</h3>
                    <p>Góp ý trên bản phác để chốt bố cục và tạo hình trước khi hoàn thiện.</p>
                </li>
                <li>
                    <h3>Nhận file hoàn thiện</h3>
                    <p>Nhận file tranh sau khi NaSmith hoàn thiện và bạn thanh toán phần còn lại.</p>
                </li>
            </ol>
        </section>

        <asp:PlaceHolder ID="pnl_noi_bat" runat="server">
            <section class="muc-trien-lam" aria-labelledby="tieu-de-goi-noi-bat" data-hien-dan>
                <div class="section-heading">
                    <h2 id="tieu-de-goi-noi-bat">Gói nổi bật</h2>
                    <a runat="server" href="~/BangGia.aspx">Xem tất cả gói <span aria-hidden="true">↗</span></a>
                </div>
                <div class="package-grid goi-noi-bat">
                    <asp:Repeater ID="rpt_noi_bat" runat="server" EnableViewState="false">
                        <ItemTemplate>
                            <div class="muc-goi-noi-bat">
                                <ns:TheGoi runat="server" />
                                <asp:PlaceHolder runat="server" Visible='<%# HienThiGoi.Anh(Eval("TenTep")).Length > 0 %>'>
                                    <small class="ghi-cong">
                                        <asp:PlaceHolder runat="server" Visible='<%# Convert.ToString(Eval("TacGia")).Length > 0 %>'>
                                            <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("NguonUrl")) %>'><asp:Literal runat="server" Mode="Encode" Text='<%# Eval("TacGia") %>' /></asp:HyperLink> ·
                                        </asp:PlaceHolder>
                                        <asp:HyperLink runat="server" NavigateUrl='<%# HienThiGoi.Nguon(Eval("GiayPhepUrl")) %>' Text="CC BY 4.0" />
                                    </small>
                                </asp:PlaceHolder>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </section>
        </asp:PlaceHolder>

        <ns:DanhGiaCongKhai ID="danh_gia" runat="server" HienGoi="true" />
        <section class="loi-moi" aria-labelledby="tieu-de-loi-moi" data-hien-dan>
            <div>
                <h2 id="tieu-de-loi-moi">Bạn muốn vẽ nhân vật nào?</h2>
                <p class='<%= ConSlot ? "trang-thai-nhan-don dang-mo" : "trang-thai-nhan-don" %>'>
                    <%= ConSlot ? "Còn slot commission" : "Tạm đóng nhận commission" %>
                </p>
            </div>
            <asp:HyperLink ID="lnk_dat_commission" runat="server" NavigateUrl="~/BangGia.aspx" CssClass="button" />
        </section>
    </div>
    <script src='<%= ResolveUrl("~/Scripts/trien-lam.js") %>' defer></script>
</asp:Content>
