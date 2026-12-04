<%@ Control Language="C#" ClassName="DanhGiaCongKhai" %>
<%@ Import Namespace="System.Data" %>

<script runat="server">
    public bool HienGoi { get; set; }

    public void Nap(DataTable danhGia)
    {
        Visible = danhGia.Rows.Count > 0;
        rpt_danh_gia.DataSource = danhGia;
        rpt_danh_gia.DataBind();
    }
</script>

<section class="review-section" aria-label="Đánh giá">
    <h2>Đánh giá</h2>
    <div class="review-grid">
        <asp:Repeater ID="rpt_danh_gia" runat="server" EnableViewState="false">
            <ItemTemplate>
                <figure class="review-card">
                    <span class="review-stars" role="img" aria-label="<%#: Eval("SoSao") %> trên 5 sao"><%#: HienThiDanhGia.Sao(Eval("SoSao")) %></span>
                    <blockquote><%#: Eval("NoiDung") %></blockquote>
                    <figcaption>
                        <strong><%#: Eval("TenHienThi") %></strong>
                        <span><%#: HienThiDanhGia.Nguon(Eval("Nguon")) %></span>
                        <asp:HyperLink runat="server" Visible='<%# HienGoi %>'
                            NavigateUrl='<%# HienThiGoi.ChiTiet(Eval("GoiId")) %>' Text='<%#: Eval("TenGoi") %>' />
                    </figcaption>
                </figure>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</section>
