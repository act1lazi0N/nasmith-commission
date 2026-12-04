<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="GoiSua.aspx.cs" Inherits="QuanTriGoiSua" Title="Chỉnh sửa gói commission | NaSmith" %>
<%@ Register TagPrefix="FTB" Namespace="FreeTextBoxControls" Assembly="FreeTextBox" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <header class="admin-heading">
        <div><h1><asp:Literal ID="lit_tieu_de" runat="server" Mode="Encode" /></h1><p>Cập nhật thông tin đặt commission, tùy chọn và ảnh portfolio.</p></div>
    </header>
    <p class="admin-error" role="alert"><asp:Literal ID="lit_loi" runat="server" Mode="Encode" /></p>
    <asp:PlaceHolder ID="ph_sua" runat="server">
        <div class="admin-edit">
        <section class="admin-section" aria-labelledby="thong-tin">
            <h2 id="thong-tin">Thông tin</h2>
            <div class="admin-fields">
                <div class="admin-field-wide">
                    <asp:Label runat="server" AssociatedControlID="ddl_danh_muc" Text="Danh mục" />
                    <asp:DropDownList ID="ddl_danh_muc" runat="server" CssClass="field-control" />
                    <span class="admin-error"><asp:Literal ID="loi_danh_muc" runat="server" Mode="Encode" /></span>
                </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_ten" Text="Tên gói" />
                <asp:TextBox ID="txt_ten" runat="server" CssClass="field-control" MaxLength="120" />
                <span class="admin-error"><asp:Literal ID="loi_ten" runat="server" Mode="Encode" /></span>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_ma" Text="Mã (để trống để tạo từ tên)" />
                <asp:TextBox ID="txt_ma" runat="server" CssClass="field-control" MaxLength="60" />
                <span class="admin-error"><asp:Literal ID="loi_ma" runat="server" Mode="Encode" /></span>
            </div>
            <div class="admin-field-wide">
                <asp:Label runat="server" AssociatedControlID="txt_tom_tat" Text="Tóm tắt" />
                <asp:TextBox ID="txt_tom_tat" runat="server" CssClass="field-control" TextMode="MultiLine" Rows="3" maxlength="240" />
                <span class="admin-error"><asp:Literal ID="loi_tom_tat" runat="server" Mode="Encode" /></span>
            </div>
                <div class="admin-field-wide admin-editor">
                    <label>Mô tả</label>
                    <FTB:FreeTextBox ID="ftb_mota" runat="server" Width="100%" Height="240px"
                        ToolbarLayout="Bold,Italic,Underline|BulletedList,NumberedList|CreateLink,Unlink|RemoveFormat|Undo,Redo"
                        EnableHtmlMode="false" StripAllScripting="true" RenderMode="Rich" BreakMode="Paragraph"
                        ToolbarStyleConfiguration="OfficeXP" BackColor="#F2F2F0" GutterBackColor="#F2F2F0"
                        ToolbarBackgroundImage="false" UseToolbarBackGroundImage="false"
                        EditorBorderColorLight="#DEDCD8" EditorBorderColorDark="#DEDCD8"
                        ValidateRequestMode="Disabled" />
                    <span class="admin-error"><asp:Literal ID="loi_mo_ta" runat="server" Mode="Encode" /></span>
                </div>
            </div>
        </section>
        <section class="admin-section" aria-labelledby="gia-va-slot">
            <h2 id="gia-va-slot">Giá và slot</h2>
            <% if (!LaAdmin) { %><p class="admin-note">Chỉ quản trị viên được thay đổi giá. Nhân viên có thể thêm tùy chọn miễn phí.</p><% } %>
            <div class="admin-fields">
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_gia" Text="Giá (đồng)" />
                <asp:TextBox ID="txt_gia" runat="server" CssClass="field-control" inputmode="numeric" Text="0" />
                <span class="admin-error"><asp:Literal ID="loi_gia" runat="server" Mode="Encode" /></span>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_slot" Text="Tổng số slot" />
                <asp:TextBox ID="txt_slot" runat="server" CssClass="field-control" inputmode="numeric" Text="0" />
                <span class="admin-error"><asp:Literal ID="loi_slot" runat="server" Mode="Encode" /></span>
            </div>
            <div>
                <asp:Label runat="server" AssociatedControlID="txt_slot_dung" Text="Slot đang dùng" />
                <asp:TextBox ID="txt_slot_dung" runat="server" CssClass="field-control" ReadOnly="true" Text="0" />
            </div>
                <div class="admin-field-wide admin-actions">
                    <asp:CheckBox ID="chk_noi_bat" runat="server" Text="Nổi bật" />
                    <asp:CheckBox ID="chk_hoat_dong" runat="server" Text="Hiển thị" Checked="true" />
                </div>
            </div>
        </section>
        <section class="admin-section" aria-labelledby="tuy-chon">
            <h2 id="tuy-chon">Tùy chọn</h2>
            <div class="admin-table-wrap" tabindex="0" role="region" aria-label="Chỉnh sửa tùy chọn">
                <table class="admin-table admin-option-table">
                    <thead><tr><th scope="col">Tên</th><th scope="col" class="admin-number">Giá thêm (đồng)</th><th scope="col" class="admin-number">SL tối đa (1–5)</th><th scope="col" class="admin-number">Thứ tự</th><th scope="col">Trạng thái</th></tr></thead>
                    <tbody id="dong-tuy-chon">
                    <% foreach (var tuyChon in TuyChon) { %>
                        <tr>
                            <td><input class="field-control" name="tc_ten" aria-label="Tên tùy chọn" maxlength="120" value="<%: tuyChon.Ten %>" /></td>
                            <td><input class="field-control admin-number" name="tc_gia" aria-label="Giá thêm (đồng)" inputmode="numeric" value="<%: tuyChon.Gia %>" <% if (!LaAdmin) { %>readonly<% } %> /></td>
                            <td><input class="field-control admin-number" name="tc_luong" aria-label="Số lượng tối đa" inputmode="numeric" value="<%: tuyChon.SoLuong %>" /></td>
                            <td><input class="field-control admin-number" name="tc_thutu" aria-label="Thứ tự tùy chọn" inputmode="numeric" value="<%: tuyChon.ThuTu %>" /></td>
                            <td><select class="field-control" name="tc_ban" aria-label="Trạng thái tùy chọn">
                                <option value="1" <% if (tuyChon.HoatDong) { %>selected<% } %>>Đang bán</option>
                                <option value="0" <% if (!tuyChon.HoatDong) { %>selected<% } %>>Ngừng bán</option>
                            </select></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
            <p class="admin-error"><asp:Literal ID="loi_tuy_chon" runat="server" Mode="Encode" /></p>
            <button class="button button-secondary" id="them-tuy-chon" type="button">Thêm dòng tùy chọn</button>
            <% var dongMoi = new TuyChonNhap(); %>
            <template id="mau-tuy-chon">
                <tr>
                            <td><input class="field-control" name="tc_ten" aria-label="Tên tùy chọn" maxlength="120" value="<%: dongMoi.Ten %>" /></td>
                            <td><input class="field-control admin-number" name="tc_gia" aria-label="Giá thêm (đồng)" inputmode="numeric" value="<%: dongMoi.Gia %>" <% if (!LaAdmin) { %>readonly<% } %> /></td>
                            <td><input class="field-control admin-number" name="tc_luong" aria-label="Số lượng tối đa" inputmode="numeric" value="<%: dongMoi.SoLuong %>" /></td>
                            <td><input class="field-control admin-number" name="tc_thutu" aria-label="Thứ tự tùy chọn" inputmode="numeric" value="<%: dongMoi.ThuTu %>" /></td>
                            <td><select class="field-control" name="tc_ban" aria-label="Trạng thái tùy chọn">
                                <option value="1" <% if (dongMoi.HoatDong) { %>selected<% } %>>Đang bán</option>
                                <option value="0" <% if (!dongMoi.HoatDong) { %>selected<% } %>>Ngừng bán</option>
                            </select></td>
                </tr>
            </template>
        </section>
        <section class="admin-section" aria-labelledby="anh-portfolio">
            <h2 id="anh-portfolio">Ảnh portfolio</h2>
            <p class="admin-note">Tối đa 6 ảnh mỗi gói. JPEG hoặc PNG, tối đa 5 MB mỗi ảnh và cạnh dài tối đa 6000 px.</p>
            <div class="admin-portfolio">
                <% for (int i = 0; i < AnhHienCo.Count; i++) { var anh = AnhHienCo[i]; %>
                    <div class="admin-photo">
                        <img src="<%: ResolveUrl(HienThiGoi.Anh(anh.TenTep)) %>" alt="<%: anh.MoTa %>" />
                        <label>Mô tả ảnh <input class="field-control" name="anh_mota_<%: i %>" maxlength="240" value="<%: anh.MoTa %>" /></label>
                        <label>Tác giả <input class="field-control" name="anh_tacgia_<%: i %>" maxlength="120" value="<%: anh.TacGia %>" /></label>
                        <label>Thứ tự <input class="field-control" name="anh_thutu_<%: i %>" inputmode="numeric" value="<%: anh.ThuTu %>" /></label>
                        <label><input type="checkbox" name="anh_go_<%: i %>" value="1" <% if (anh.Go) { %>checked<% } %> /> Gỡ ảnh</label>
                    </div>
                <% } %>
            </div>
            <details class="admin-uploads" <% if (MoTaiAnh) { %>open<% } %>>
                <summary>Tải thêm ảnh</summary>
                <div class="admin-portfolio">
                    <% for (int i = 0; i < AnhMoi.Count; i++) { var anh = AnhMoi[i]; %>
                        <div class="admin-photo">
                            <label>Ảnh mới <%: i + 1 %> <input type="file" name="tep_<%: i %>" accept="image/jpeg,image/png" /></label>
                            <label>Mô tả ảnh <input class="field-control" name="moi_mota_<%: i %>" maxlength="240" value="<%: anh.MoTa %>" /></label>
                            <label>Tác giả <input class="field-control" name="moi_tacgia_<%: i %>" maxlength="120" placeholder="NaSmith" value="<%: anh.TacGia %>" /></label>
                            <label>Thứ tự <input class="field-control" name="moi_thutu_<%: i %>" inputmode="numeric" value="<%: anh.ThuTu %>" /></label>
                        </div>
                    <% } %>
                </div>
            </details>
            <p class="admin-error"><asp:Literal ID="loi_anh" runat="server" Mode="Encode" /></p>
        </section>
        <div class="admin-actions admin-form-actions">
            <asp:Button ID="btn_luu" runat="server" CssClass="button" Text="Lưu gói" OnClick="Luu" />
            <a runat="server" href="~/Admin/Goi.aspx" class="button button-secondary">Hủy</a>
        </div>
        </div>
        <script src="<%: ResolveUrl("~/Scripts/ftb-tuong-thich.js") %>"></script>
        <script src="<%: ResolveUrl("~/Scripts/goi-quan-tri.js") %>" defer></script>
    </asp:PlaceHolder>
</asp:Content>
