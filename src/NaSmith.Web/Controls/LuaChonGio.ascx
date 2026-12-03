<%@ Control Language="C#" %>
<script runat="server">
    public TuyChonTrongGio TuyChon { get; set; }
    public int SoLuong { get; set; }
    public string TienTo { get; set; }

    protected string MaTruong { get { return GioCommission.MaTruong(TuyChon.Id); } }
    protected string IdTruong { get { return TienTo + MaTruong; } }
</script>
<div class="option-choice">
    <label for="<%: IdTruong %>"><%: TuyChon.Ten %></label>
    <span id="<%: IdTruong %>-gia" class="option-choice-price">+<%: HienThiGoi.Gia(TuyChon.GiaThem) %></span>
    <% if (TuyChon.SoLuongToiDa == 1) { %>
        <input type="checkbox" id="<%: IdTruong %>" name="<%: MaTruong %>"
            aria-describedby="<%: IdTruong %>-gia" value="1"<%= SoLuong == 1 ? " checked" : "" %> />
    <% } else { %>
        <select id="<%: IdTruong %>" name="<%: MaTruong %>" aria-describedby="<%: IdTruong %>-gia" class="field-control">
            <% for (int sl = 0; sl <= TuyChon.SoLuongToiDa; sl++) { %>
                <option value="<%: sl %>"<%= sl == SoLuong ? " selected" : "" %>><%: sl %></option>
            <% } %>
        </select>
    <% } %>
</div>
