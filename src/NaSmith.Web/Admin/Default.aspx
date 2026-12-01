<%@ Page Language="C#" MasterPageFile="~/Admin/Admin.master" CodeFile="Default.aspx.cs" Inherits="QuanTriTongQuan" Title="Tổng quan quản trị | NaSmith" %>

<asp:Content ID="noi_dung" ContentPlaceHolderID="NoiDung" runat="server">
    <h1>Tổng quan</h1>
    <p>Xin chào <asp:Literal ID="lit_ho_ten" runat="server" Mode="Encode" />.</p>
    <p>Vai trò <asp:Literal ID="lit_vai_tro" runat="server" Mode="Encode" />.</p>
</asp:Content>
