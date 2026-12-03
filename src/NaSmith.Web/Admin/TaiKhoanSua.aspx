<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="TaiKhoanSua.aspx.cs" Inherits="QuanTriTaiKhoanSua" Title="Hồ sơ tài khoản | NaSmith" ViewStateEncryptionMode="Always" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div>
            <h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h1>
            <p><asp:Literal ID="lit_mo_ta" runat="server" Mode="Encode" /></p>
        </div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_tom_tat" runat="server" Visible="false">
        <dl class="admin-summary">
            <div><dt>Ngày tạo</dt><dd><asp:Literal ID="lit_ngay_tao" runat="server" Mode="Encode" /></dd></div>
            <div><dt>Tổng số đơn</dt><dd><asp:Literal ID="lit_so_don" runat="server" Mode="Encode" /></dd></div>
            <div><dt>Đơn đang mở</dt><dd><asp:Literal ID="lit_so_don_mo" runat="server" Mode="Encode" /></dd></div>
        </dl>
    </asp:PlaceHolder>
    <asp:Panel ID="pnl_ho_so" runat="server" CssClass="admin-edit" DefaultButton="btn_luu" Visible="false">
        <section class="admin-section" aria-labelledby="thong-tin">
            <h2 id="thong-tin">Thông tin</h2>
            <div class="admin-fields">
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_ho_ten" Text="Họ và tên" />
                    <asp:TextBox ID="txt_ho_ten" runat="server" CssClass="field-control" MaxLength="100" />
                    <span class="admin-error"><asp:Literal ID="loi_ho_ten" runat="server" Mode="Encode" /></span>
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_email" Text="Email" />
                    <asp:TextBox ID="txt_email" runat="server" CssClass="field-control" TextMode="Email" MaxLength="254"
                        autocomplete="off" required="required" />
                    <span class="admin-error" role="alert"><asp:Literal ID="loi_email" runat="server" Mode="Encode" /></span>
                </div>
                <div>
                    <asp:Label runat="server" AssociatedControlID="txt_dien_thoai" Text="Số điện thoại" />
                    <asp:TextBox ID="txt_dien_thoai" runat="server" CssClass="field-control" TextMode="Phone" MaxLength="12" />
                    <small>Nhập 10 chữ số hoặc dùng mã +84.</small>
                    <span class="admin-error" role="alert"><asp:Literal ID="loi_dien_thoai" runat="server" Mode="Encode" /></span>
                </div>
            </div>
        </section>
        <section class="admin-section" aria-labelledby="vai-tro">
            <h2 id="vai-tro">Vai trò và trạng thái</h2>
            <div class="admin-fields">
                <div>
                    <asp:Label runat="server" AssociatedControlID="ddl_vai_tro" Text="Vai trò" />
                    <asp:DropDownList ID="ddl_vai_tro" runat="server" CssClass="field-control">
                        <asp:ListItem Value="khach">Khách hàng</asp:ListItem>
                        <asp:ListItem Value="staff">Nhân viên</asp:ListItem>
                        <asp:ListItem Value="admin">Quản trị viên</asp:ListItem>
                    </asp:DropDownList>
                    <small><asp:Literal ID="lit_goi_y_vai_tro" runat="server" Mode="Encode" /></small>
                </div>
                <div>
                    <asp:PlaceHolder ID="ph_trang_thai" runat="server">
                        <asp:Label runat="server" AssociatedControlID="ddl_hoat_dong" Text="Trạng thái" />
                        <asp:DropDownList ID="ddl_hoat_dong" runat="server" CssClass="field-control">
                            <asp:ListItem Value="1">Hoạt động</asp:ListItem>
                            <asp:ListItem Value="0">Đã khóa</asp:ListItem>
                        </asp:DropDownList>
                    </asp:PlaceHolder>
                    <asp:PlaceHolder ID="ph_trang_thai_moi" runat="server">
                        <strong>Trạng thái</strong>
                        <p><span class="admin-badge admin-badge-ok">Hoạt động</span></p>
                    </asp:PlaceHolder>
                </div>
            </div>
        </section>
        <asp:PlaceHolder ID="ph_mat_khau_moi" runat="server" Visible="false">
            <section class="admin-section" aria-labelledby="mat-khau-dau">
                <h2 id="mat-khau-dau">Mật khẩu ban đầu</h2>
                <div class="admin-fields">
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txt_mat_khau" Text="Mật khẩu ban đầu" />
                        <asp:TextBox ID="txt_mat_khau" runat="server" CssClass="field-control" TextMode="Password" MaxLength="128" autocomplete="new-password" />
                        <small>Từ 12 đến 128 ký tự.</small>
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txt_xac_nhan" Text="Xác nhận mật khẩu" />
                        <asp:TextBox ID="txt_xac_nhan" runat="server" CssClass="field-control" TextMode="Password" MaxLength="128" autocomplete="new-password" />
                        <span class="admin-error"><asp:Literal ID="loi_mat_khau" runat="server" Mode="Encode" /></span>
                    </div>
                </div>
            </section>
        </asp:PlaceHolder>
        <asp:PlaceHolder ID="ph_xac_nhan" runat="server" Visible="false">
            <section class="admin-danger-zone" aria-labelledby="xac-nhan-trang-thai">
                <h2 id="xac-nhan-trang-thai">Xác nhận đổi trạng thái</h2>
                <p><asp:Literal ID="lit_xac_nhan" runat="server" Mode="Encode" /> Thông tin hồ sơ đã nhập sẽ được lưu cùng thay đổi này.</p>
                <div class="admin-actions">
                    <asp:Button ID="btn_xac_nhan" runat="server" CssClass="button button-danger" Text="Xác nhận và lưu" OnClick="XacNhanLuu" />
                    <asp:Button ID="btn_huy" runat="server" CssClass="button button-secondary" Text="Hủy" OnClick="HuyDoiTrangThai" formnovalidate="formnovalidate" />
                </div>
            </section>
        </asp:PlaceHolder>
        <asp:Panel ID="pnl_nut_luu" runat="server" CssClass="admin-actions admin-form-actions">
            <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu tài khoản" OnClick="Luu" />
            <a runat="server" href="~/Admin/TaiKhoan.aspx" class="button button-secondary">Hủy</a>
        </asp:Panel>
    </asp:Panel>
    <asp:Panel ID="pnl_nguy_hiem" runat="server" CssClass="admin-danger-zone" DefaultButton="btn_dat_mat_khau" Visible="false">
        <h2>Thao tác ảnh hưởng quyền truy cập</h2>
        <h3>Đặt lại mật khẩu</h3>
        <p>Mật khẩu cũ hết hiệu lực và tài khoản được đăng xuất khỏi các phiên hiện tại.</p>
        <div class="admin-fields">
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_dat_mat_khau" Text="Mật khẩu mới" />
                <asp:TextBox ID="txt_dat_mat_khau" runat="server" CssClass="field-control" TextMode="Password" MaxLength="128" autocomplete="new-password" />
                <small>Từ 12 đến 128 ký tự.</small>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_dat_xac_nhan" Text="Xác nhận mật khẩu mới" />
                <asp:TextBox ID="txt_dat_xac_nhan" runat="server" CssClass="field-control" TextMode="Password" MaxLength="128" autocomplete="new-password" />
                <span class="admin-error" role="alert"><asp:Literal ID="loi_dat_mat_khau" runat="server" Mode="Encode" /></span>
            </div>
        </div>
        <asp:Button ID="btn_dat_mat_khau" runat="server" CssClass="button button-danger" Text="Đặt lại mật khẩu" OnClick="DatMatKhau" formnovalidate="formnovalidate" />
        <asp:PlaceHolder ID="ph_khoa_xoa" runat="server" Visible="false">
            <div class="admin-danger-actions">
                <p class="admin-note"><asp:Literal ID="lit_chan_xoa" runat="server" Mode="Encode" /></p>
                <div class="admin-actions">
                    <asp:HyperLink ID="lnk_khoa_mo" runat="server" CssClass="button button-secondary" />
                    <asp:HyperLink ID="lnk_xoa" runat="server" CssClass="button button-danger" Text="Xóa tài khoản" />
                </div>
            </div>
        </asp:PlaceHolder>
    </asp:Panel>
    <asp:PlaceHolder ID="ph_da_xoa" runat="server" Visible="false">
        <section class="admin-empty">
            <h2>Tài khoản đã xóa</h2>
            <p>Hồ sơ đơn hàng của tài khoản này vẫn được lưu.</p>
            <a runat="server" href="~/Admin/TaiKhoan.aspx" class="button button-secondary">Về danh sách</a>
        </section>
    </asp:PlaceHolder>
</asp:Content>
