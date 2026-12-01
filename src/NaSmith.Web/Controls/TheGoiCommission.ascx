<%@ Control Language="C#" %>
<article class="package-card">
    <a class="package-link" href='<%#: ResolveUrl(HienThiGoi.ChiTiet(Eval("Id"))) %>'>
        <div class="package-art">
            <asp:Image runat="server" ImageUrl='<%# HienThiGoi.Anh(Eval("TenTep")) %>'
                Visible='<%# HienThiGoi.Anh(Eval("TenTep")).Length > 0 %>'
                AlternateText='<%# Eval("MoTaAnh") %>' loading="lazy" decoding="async" />
        </div>
        <div class="package-copy">
            <p class="package-category"><%#: Eval("TenDanhMuc") %></p>
            <h3><%#: Eval("Ten") %></h3>
            <p class="package-summary"><%#: Eval("TomTat") %></p>
            <div class="package-meta">
                <strong class="package-price"><%#: HienThiGoi.Gia(Eval("Gia")) %></strong>
                <span class='<%# Convert.ToInt32(Eval("SlotCon")) > 0 ? "slot slot-open" : "slot" %>'><%#: HienThiGoi.Slot(Eval("SlotCon")) %></span>
            </div>
        </div>
    </a>
</article>
