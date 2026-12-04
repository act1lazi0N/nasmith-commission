<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="DonSua.aspx.cs" Inherits="QuanTriDonSua" Title="Xử lý đơn commission | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <a runat="server" href="~/Admin/Don.aspx" class="admin-back">← Đơn commission</a>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <p class="admin-success" role="status"><asp:Literal ID="lit_thanh_cong" runat="server" Mode="Encode" /></p>

    <asp:PlaceHolder ID="ph_don" runat="server" Visible="false">
        <header class="admin-heading">
            <div><h1><%: Don["Ma"] %></h1><p><%: Don["TieuDe"] %></p></div>
            <div class="admin-actions">
                <span class="<%: HienThiDon.LopTrangThai(Don["TrangThai"]) %>"><%: HienThiDon.TrangThai(Don["TrangThai"]) %></span>
                <asp:PlaceHolder ID="ph_nhan_luu_tru" runat="server" Visible="false"><span class="admin-badge admin-badge-muted">Đã lưu trữ</span></asp:PlaceHolder>
            </div>
        </header>
        <div class="admin-edit">
            <asp:Panel ID="pnl_xac_nhan" runat="server" CssClass="admin-danger-zone" Visible="false">
                <h2>Xóa đơn khỏi danh sách</h2>
                <p>Đơn đã hủy sẽ ẩn khỏi danh sách mặc định và trang của khách. Bạn vẫn xem lại được trong bộ lọc Đã lưu trữ.</p>
                <div class="admin-actions">
                    <asp:Button ID="btn_luu_tru" runat="server" CssClass="button button-danger" Text="Xác nhận lưu trữ" OnClick="LuuTru" />
                    <asp:HyperLink ID="lnk_huy_xoa" runat="server" CssClass="button button-secondary" Text="Hủy" />
                </div>
            </asp:Panel>

            <section class="admin-section" aria-labelledby="don-tom-tat">
                <h2 id="don-tom-tat">Yêu cầu của khách</h2>
                <dl class="admin-order-facts">
                    <div><dt>Khách hàng</dt><dd><%: Don["HoTen"] %></dd></div>
                    <div><dt>Email</dt><dd><%: Don["Email"] %></dd></div>
                    <div><dt>Số điện thoại</dt><dd><%: Don["DienThoai"] %></dd></div>
                    <div><dt>Ngày tạo</dt><dd><%: HienThiDon.NgayGio(Don["NgayTao"]) %></dd></div>
                    <div><dt>Hạn mong muốn</dt><dd><%: Don.IsNull("HanMongMuon") ? "Chưa chọn" : HienThiDon.Ngay(Don["HanMongMuon"]) %></dd></div>
                    <div><dt>Điều khoản</dt><dd><asp:HyperLink ID="lnk_dieu_khoan" runat="server" /></dd></div>
                </dl>
                <% if (!Don.IsNull("LienHeThem")) { %><p>Liên hệ bổ sung · <%: Don["LienHeThem"] %></p><% } %>
                <p class="admin-order-note"><%: Don["Brief"] %></p>
                <asp:PlaceHolder ID="ph_anh" runat="server" Visible="false">
                    <h3>Ảnh tham chiếu</h3>
                    <ul class="admin-order-links">
                        <asp:Repeater ID="rpt_anh" runat="server">
                            <ItemTemplate><li><asp:HyperLink runat="server" NavigateUrl='<%# HienThiDon.Anh(Eval("Id")) %>' Text='<%#: Eval("TenGoc") %>' /></li></ItemTemplate>
                        </asp:Repeater>
                    </ul>
                </asp:PlaceHolder>
                <h3>Tác phẩm và tùy chọn</h3>
                <ul class="admin-order-items">
                    <asp:Repeater ID="rpt_tac_pham" runat="server">
                        <ItemTemplate>
                            <li>
                                <div class="admin-order-row"><div><strong><%#: Eval("TenGoi") %></strong><br /><small><%#: Eval("TenDanhMuc") %></small></div>
                                    <strong><%#: HienThiGoi.Gia(Eval("ThanhTien")) %></strong></div>
                                <asp:Repeater runat="server" DataSource='<%# TuyChon(Eval("Id")) %>'>
                                    <ItemTemplate><small class="admin-order-option"><%#: Eval("TenTuyChon") %> × <%#: Eval("SoLuong") %> · <%#: HienThiGoi.Gia(Eval("GiaThem")) %>/mục</small></ItemTemplate>
                                </asp:Repeater>
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>

            <section class="admin-section" aria-labelledby="don-trang-thai">
                <h2 id="don-trang-thai">Trạng thái đơn</h2>
                <asp:PlaceHolder ID="ph_cho_khach" runat="server" Visible="false"><p>Đang chờ khách duyệt phác thảo hoặc gửi yêu cầu sửa.</p></asp:PlaceHolder>
                <asp:Panel ID="pnl_chuyen" runat="server" CssClass="admin-order-form" DefaultButton="btn_chuyen">
                    <div class="admin-fields">
                        <div><asp:Label runat="server" AssociatedControlID="ddl_trang_thai" Text="Chuyển sang" />
                            <asp:DropDownList ID="ddl_trang_thai" runat="server" CssClass="field-control" /></div>
                        <div><asp:Label runat="server" AssociatedControlID="txt_ghi_chu" Text="Ghi chú (không bắt buộc)" />
                            <asp:TextBox ID="txt_ghi_chu" runat="server" CssClass="field-control" MaxLength="500" /></div>
                    </div>
                    <asp:Button ID="btn_chuyen" runat="server" CssClass="button" Text="Cập nhật trạng thái" OnClick="Chuyen" />
                </asp:Panel>
                <ul class="admin-order-events">
                    <asp:Repeater ID="rpt_lich_su" runat="server">
                        <ItemTemplate>
                            <li><strong><%#: HienThiDon.TrangThai(Eval("TrangThaiMoi")) %></strong>
                                <small><%#: HienThiDon.NgayGio(Eval("ThoiDiem")) %> <%#: NguoiThucHien(Eval("HoTen")) %></small>
                                <p class="admin-order-note"><%#: Eval("GhiChu") %></p></li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>

            <section class="admin-section" aria-labelledby="don-thanh-toan">
                <h2 id="don-thanh-toan">Thanh toán</h2>
                <dl class="admin-order-facts">
                    <div><dt>Tổng tiền</dt><dd><%: HienThiGoi.Gia(Don["TongTien"]) %></dd></div>
                    <div><dt>Tiền cọc</dt><dd><%: HienThiGoi.Gia(Don["TienCoc"]) %></dd></div>
                    <div><dt>Đã thanh toán</dt><dd><%: HienThiGoi.Gia(Don["DaThanhToan"]) %></dd></div>
                    <div><dt>Còn lại</dt><dd><%: HienThiGoi.Gia(ConLai) %></dd></div>
                </dl>
                <asp:Panel ID="pnl_thanh_toan" runat="server" CssClass="admin-order-form" DefaultButton="btn_tien" Visible="false">
                    <h3><asp:Literal ID="lit_loai_thanh_toan" runat="server" Mode="Encode" /></h3>
                    <p>Cần nhận <strong><asp:Literal ID="lit_tien_can_nhan" runat="server" Mode="Encode" /></strong>. Đối chiếu giao dịch ngân hàng trước khi xác nhận.</p>
                    <div class="admin-fields">
                        <div><asp:Label runat="server" AssociatedControlID="txt_tien" Text="Số tiền thực nhận (đồng)" />
                            <asp:TextBox ID="txt_tien" runat="server" CssClass="field-control" inputmode="numeric" MaxLength="18" /></div>
                        <div><asp:Label runat="server" AssociatedControlID="txt_chuyen_khoan" Text="Mã giao dịch chuyển khoản" />
                            <asp:TextBox ID="txt_chuyen_khoan" runat="server" CssClass="field-control" MaxLength="100" /></div>
                    </div>
                    <asp:Button ID="btn_tien" runat="server" CssClass="button" Text="Xác nhận thanh toán" OnClick="ThanhToan" />
                </asp:Panel>
                <asp:PlaceHolder ID="ph_cho_admin" runat="server" Visible="false"><p>Cần quản trị viên xác nhận giao dịch chuyển khoản.</p></asp:PlaceHolder>
                <ul class="admin-order-events">
                    <asp:Repeater ID="rpt_thanh_toan" runat="server">
                        <ItemTemplate>
                            <li><strong><%#: TenKhoan(Eval("Loai")) %> · <%#: HienThiGoi.Gia(Eval("SoTien")) %></strong>
                                <small><%#: HienThiDon.NgayGio(Eval("ThoiDiem")) %> <%#: NguoiThucHien(Eval("HoTen")) %></small>
                                <p class="admin-order-note">Mã giao dịch · <%#: Eval("MaChuyenKhoan") %></p></li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>

            <asp:PlaceHolder ID="ph_ban_giao" runat="server" Visible="false">
                <section class="admin-section" aria-labelledby="don-ban-giao">
                    <h2 id="don-ban-giao">File bàn giao</h2>
                    <asp:HyperLink ID="lnk_ban_giao" runat="server" CssClass="button button-secondary" Text="Quản lý file bàn giao" />
                </section>
            </asp:PlaceHolder>
            <section class="admin-section" aria-labelledby="don-tien-do">
                <div class="admin-order-row">
                    <h2 id="don-tien-do">Cập nhật tiến độ</h2>
                    <asp:HyperLink ID="lnk_tien_do" runat="server" CssClass="button button-secondary" Text="Đăng cập nhật" />
                </div>
                <asp:PlaceHolder ID="ph_chua_cap_nhat" runat="server" Visible="false"><p>Chưa có cập nhật tiến độ.</p></asp:PlaceHolder>
                <ul class="admin-order-events">
                    <asp:Repeater ID="rpt_tien_do" runat="server">
                        <ItemTemplate>
                            <li>
                                <div class="admin-order-row">
                                    <strong><%#: Eval("TieuDe") %></strong>
                                    <span class="admin-badge admin-badge-muted"><%#: (bool)Eval("HienThi") ? "Khách xem được" : "Đã ẩn" %></span>
                                </div>
                                <small><%#: HienThiDon.NgayGio(Eval("ThoiDiem")) %> <%#: NguoiThucHien(Eval("HoTen")) %></small>
                                <p class="admin-order-note"><%#: Eval("GhiChu") %></p>
                                <asp:HyperLink runat="server" CssClass="admin-order-image" Visible='<%# (bool)Eval("CoAnh") %>' NavigateUrl='<%# HienThiDon.Anh(Eval("Id"), true) %>'>
                                    <asp:Image runat="server" ImageUrl='<%# HienThiDon.Anh(Eval("Id"), true) %>' AlternateText="Ảnh minh họa tiến độ" loading="lazy" />
                                </asp:HyperLink>
                                <asp:PlaceHolder runat="server" Visible='<%# Eval("NgaySua") != DBNull.Value %>'>
                                    <small>Đã sửa <%#: NgaySua(Eval("NgaySua")) %> <%#: NguoiThucHien(Eval("NguoiSua")) %></small>
                                </asp:PlaceHolder>
                                <asp:HyperLink runat="server" Visible='<%# !(bool)Don["LuuTru"] %>'
                                    NavigateUrl='<%# UrlTienDo(Ma, Eval("Id")) %>' Text="Sửa cập nhật" />
                            </li>
                        </ItemTemplate>
                    </asp:Repeater>
                </ul>
            </section>
            <asp:PlaceHolder ID="ph_xoa" runat="server" Visible="false">
                <div class="admin-danger-zone">
                    <h2>Lưu trữ đơn đã hủy</h2>
                    <asp:HyperLink ID="lnk_xoa" runat="server" CssClass="admin-danger" Text="Xóa / lưu trữ" />
                </div>
            </asp:PlaceHolder>
            <asp:PlaceHolder ID="ph_thong_tin_luu" runat="server" Visible="false">
                <p>Đã lưu trữ lúc <%: Don.IsNull("LuuTruLuc") ? "" : HienThiDon.NgayGio(Don["LuuTruLuc"]) %> <%: NguoiThucHien(Don["NguoiLuuTru"]) %></p>
            </asp:PlaceHolder>
        </div>
    </asp:PlaceHolder>
</asp:Content>
