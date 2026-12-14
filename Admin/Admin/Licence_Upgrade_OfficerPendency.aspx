<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/Admin_Master.Master" AutoEventWireup="true" CodeBehind="Licence_Upgrade_OfficerPendency.aspx.cs" Inherits="CEIHaryana.Admin.Licence_Upgrade_OfficerPendency" %>

<%@ Register Src="~/UserCPages/ExportButtons.ascx" TagPrefix="uc" TagName="ExportButtons" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="shortcut icon" type="image/png" href="/css2/style.min.css" />
    <link rel="stylesheet" href="/css2/style.css" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap4.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/select2@4.0.13/dist/css/select2.min.css" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" rel="stylesheet" />

    <script src="https://code.jquery.com/jquery-3.5.1.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap4.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.0.13/dist/js/select2.min.js"></script>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        .headercolor { background-color: #9292cc; }
        .col-3, .col-4 { margin-bottom: 8px; }
        .form-control { box-shadow: rgba(0,0,0,0.16) 0px 1px 4px; margin-left: 0px !important; height: 30px; padding-top: 1px; }
        select.form-control { box-shadow: rgba(0,0,0,0.16) 0px 1px 4px; margin-left: 0px !important; height: 30px; padding: 0px 0px 0px 10px !important; }
        label { font-size: 13px; }
        .form-control:focus, select.form-control:focus { border: 2px solid #80bdff; }
        .select2-container .select2-selection--single { height: 30px !important; }
        .select2-container--default .select2-selection--single { border: 1px solid #ccc !important; border-radius: 0px !important; }
        span.select2-selection.select2-selection--single { padding: 0px 0px 0px 5px; box-shadow: rgba(0,0,0,0.16) 0px 1px 4px; margin-left: 0px !important; height: 30px; border-radius: 5px !important; }
        .card .card-title { font-size: 1.4rem !important; }
        h6.card-title.fw-semibold.mb-4 { margin-bottom: 10px !important; }
        td { text-align: center; }
        th.textjustify, td.textjustify, td.owner-name { text-align: justify; }
        th { background: #9292cc; }
        .form-group label { font-size: 14px !important; }
        .PowerUtilityRowColor { background-color: rgb(255,205,210) !important; }
        .fade { transition: opacity 0.15s linear; height: 100% !important; width: 100% !important; }
        .radio-type-list input[type=radio] { margin-right: 6px; }
        .radio-type-list label { margin-right: 18px; }
        .report-switch label { margin-right: 25px; font-size: 15px; font-weight: 600; }
        .report-switch input[type=radio] { margin-right: 7px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="content-wrapper">
<div class="card" style="box-shadow: rgba(149,157,165,0.2) 0px 8px 24px; border-radius: 5px !important">
    <div class="card-body">
        <div class="row">
            <div class="col-md-12">
                <h6 class="card-title fw-semibold mb-4">Licence &amp; Upgradation Officer Pendency Report
                    <small class="text-muted" style="font-size: 13px;">(New &gt; 7 days &nbsp;|&nbsp; In-Process &gt; 30 days)</small>
                </h6>
            </div>
        </div>
        <uc:ExportButtons ID="ExportButtons1" runat="server" OnExcelClick="ExportButtons1_ExcelClick" OnPdfClick="ExportButtons1_PdfClick" />
                <div class="card" style="box-shadow: rgba(149,157,165,0.2) 0px 8px 24px; border-radius: 5px !important; margin-bottom: 10px;">
            <div class="card-body" style="padding: 12px 25px;">
                <asp:RadioButtonList ID="rblReport" runat="server" AutoPostBack="true"
                    RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="report-switch"
                    OnSelectedIndexChanged="rblReport_SelectedIndexChanged">
                    <asp:ListItem Text="Inspection" Value="INS"></asp:ListItem>
                    <asp:ListItem Text="Licence &amp; Upgradation" Value="LIC" Selected="True"></asp:ListItem>
                </asp:RadioButtonList>
            </div>
        </div>

        <div class="card-body" style="box-shadow: rgba(0,0,0,0.35) 0px 5px 15px; padding: 25px; margin-bottom: 25px; border-radius: 10px; margin-top: 10px;">
            <div class="row">
                <!-- Officer -->
                <div class="col-md-6">
                    <div class="form-group row">
                        <label class="col-sm-3 col-form-label">Officer:</label>
                        <div class="col-sm-9">
                            <asp:DropDownList ID="ddlOfficer" runat="server" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlOfficer_SelectedIndexChanged"
                                CssClass="form-control select-form select2" Style="width: 100% !important;">
                                <asp:ListItem Text="All" Value="0" Selected="True"></asp:ListItem>
<%--                                <asp:ListItem Text="CEI" Value="CEI"></asp:ListItem>
                                <asp:ListItem Text="sup_cdg" Value="sup_cdg"></asp:ListItem>--%>
                            </asp:DropDownList>
                        </div>
                    </div>
                </div>
                <!-- Search -->
                <div class="col-md-6">
                    <div class="form-group row">
                        <label class="col-sm-3 col-form-label">Search:</label>
                        <div class="col-sm-9">
                            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" Font-Size="15px"
                                AutoPostBack="true" OnTextChanged="txtSearch_TextChanged"></asp:TextBox>
                        </div>
                    </div>
                </div>
                <!-- Type -->
                <div class="col-md-6">
                    <div class="form-group row">
                        <label class="col-sm-3 col-form-label">Type:</label>
                        <div class="col-sm-9">
                            <asp:RadioButtonList ID="RadioButtonList1" runat="server" AutoPostBack="true"
                                RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="radio-type-list"
                                OnSelectedIndexChanged="RadioButtonList1_SelectedIndexChanged">
                                <asp:ListItem Text="All" Value="" Selected="True"></asp:ListItem>
                                <asp:ListItem Text="Licence" Value="1"></asp:ListItem>
                                <asp:ListItem Text="Upgradation" Value="0"></asp:ListItem>
                            </asp:RadioButtonList>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12">
                    <asp:GridView class="table-responsive table table-striped table-hover" ID="GridView1" runat="server" Width="100%"
                        AutoGenerateColumns="false" OnRowCommand="GridView1_RowCommand"
                        OnPageIndexChanging="GridView1_PageIndexChanging" AllowPaging="true" PageSize="500"
                        BorderWidth="1px" BorderColor="#dbddff">
                        <Columns>
                            <asp:TemplateField Visible="False">
                                <ItemTemplate>
                                    <asp:Label ID="lblID" runat="server" Text='<%# Eval("Id") %>'></asp:Label>
                                    <asp:Label ID="lblApplicationId" runat="server" Text='<%# Eval("ApplicationId") %>'></asp:Label>
                                    <asp:Label ID="lblRequestType" runat="server" Text='<%# Eval("RequestType") %>'></asp:Label>
                                    <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("Category") %>'></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="SNo">
                                <HeaderStyle Width="5%" CssClass="headercolor" />
                                <ItemStyle Width="5%" />
                                <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField>
                                <HeaderStyle Width="12%" CssClass="headercolor" />
                                <ItemStyle Width="12%" />
                                <HeaderTemplate>Application<br />Id</HeaderTemplate>
                                <ItemTemplate>
                                    <asp:LinkButton ID="lnkAppId" runat="server" CommandArgument='<%# Eval("ApplicationId") %>' CommandName="Select">
                                        <%# Eval("ApplicationId") %>
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="RequestType" HeaderText="Type">
                                <HeaderStyle Width="9%" CssClass="headercolor" />
                                <ItemStyle Width="9%" />
                            </asp:BoundField>
                            <asp:BoundField DataField="Category" HeaderText="Category">
                                <HeaderStyle Width="9%" CssClass="headercolor" />
                                <ItemStyle Width="9%" />
                            </asp:BoundField>
                            <asp:TemplateField HeaderText="Name">
                                <HeaderStyle Width="22%" CssClass="headercolor textjustify" />
                                <ItemStyle Width="22%" CssClass="textjustify" />
                                <ItemTemplate>
                                    <asp:Label ID="lblName" runat="server" Text='<%# Eval("Name") %>' CssClass="break-text-lic"></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="LicenceType" HeaderText="Licence Type">
                                <HeaderStyle Width="9%" CssClass="headercolor" />
                                <ItemStyle Width="9%" />
                            </asp:BoundField>
                            <asp:BoundField DataField="ApplicationStatus" HeaderText="Status">
                                <HeaderStyle Width="8%" CssClass="headercolor" />
                                <ItemStyle Width="8%" />
                            </asp:BoundField>
                            <asp:BoundField DataField="RequestDate" HeaderText="Request Date">
                                <HeaderStyle Width="10%" CssClass="headercolor" />
                                <ItemStyle Width="10%" />
                            </asp:BoundField>
                            <asp:BoundField DataField="AssignTo" HeaderText="Pending With">
                                <HeaderStyle Width="10%" CssClass="headercolor" />
                                <ItemStyle Width="10%" />
                            </asp:BoundField>
                            <asp:TemplateField>
                                <HeaderTemplate>Pending<br />Days</HeaderTemplate>
                                <HeaderStyle Width="8%" CssClass="headercolor" />
                                <ItemStyle Width="8%" />
                                <ItemTemplate><%# Eval("PendingDays") %></ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <FooterStyle BackColor="White" ForeColor="#000066" />
                        <HeaderStyle BackColor="#006699" Font-Bold="True" ForeColor="White" HorizontalAlign="Center" />
                        <PagerStyle BackColor="White" ForeColor="#000066" HorizontalAlign="Center" />
                        <RowStyle ForeColor="#000066" />
                        <SelectedRowStyle BackColor="#669999" Font-Bold="True" ForeColor="White" />
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</div>

<script type="text/javascript">
    $(document).ready(function () {
        $('#<%= ddlOfficer.ClientID %>').select2();
    });
    document.addEventListener("DOMContentLoaded", function () {
        document.querySelectorAll('.break-text-lic').forEach(function (element) {
            let text = element.innerText, formatted = '', i = 0;
            while (i < text.length) {
                let chunk = text.slice(i, i + 25);
                if (chunk.length < 25) { formatted += chunk; break; }
                let b = chunk.lastIndexOf(" ");
                if (b !== -1) { formatted += chunk.slice(0, b) + '<br>'; i += b + 1; }
                else { formatted += chunk + '<br>'; i += 25; }
            }
            element.innerHTML = formatted.trim();
        });
    });
</script>

    </div>
    <footer class="footer"></footer>
</asp:Content>
