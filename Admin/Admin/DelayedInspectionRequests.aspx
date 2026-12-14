<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/Admin_Master.Master" AutoEventWireup="true" CodeBehind="DelayedInspectionRequests.aspx.cs" Inherits="CEIHaryana.Admin.DelayedInspectionRequests" %>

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
        .headercolor {
            background-color: #9292cc;
        }

        .col-3, .col-4 {
            margin-bottom: 8px;
        }

        .form-control {
            box-shadow: rgba(0, 0, 0, 0.16) 0px 1px 4px;
            margin-left: 0px !important;
            height: 30px;
            padding-top: 1px;
        }

        select.form-control {
            box-shadow: rgba(0, 0, 0, 0.16) 0px 1px 4px;
            margin-left: 0px !important;
            height: 30px;
        }

        label {
            font-size: 13px;
        }

        .form-control:focus, select.form-control:focus {
            border: 2px solid #80bdff;
        }

        .select2-container .select2-selection--single {
            height: 30px !important;
        }

        .select2-container--default .select2-selection--single {
            border: 1px solid #ccc !important;
            border-radius: 0px !important;
        }

        span.select2-selection.select2-selection--single {
            padding: 0px 0px 0px 5px;
            box-shadow: rgba(0, 0, 0, 0.16) 0px 1px 4px;
            margin-left: 0px !important;
            height: 30px;
            border-radius: 5px !important;
        }

        .card .card-title {
            font-size: 1.4rem !important;
        }

        h6.card-title.fw-semibold.mb-4 {
            margin-bottom: 10px !important;
        }

        td {
            text-align: center;
        }

            th.textjustify, td.textjustify, td.owner-name {
                text-align: justify;
            }

        .form-group label {
            font-size: 16px !important;
        }

        th {
            background: #9292cc;
        }

        input#ContentPlaceHolder1_RadioButtonList1_0 {
            margin-right: 7px;
        }

        input#ContentPlaceHolder1_RadioButtonList1_1 {
            margin-left: 10px;
            margin-right: 7px;
        }

        .PowerUtilityRowColor {
            background-color: rgb(255, 205, 210) !important;
        }

        .fade {
            transition: opacity 0.15s linear;
            height: 100% !important;
            width: 100% !important;
        }

        select#ContentPlaceHolder1_ddldivision {
            padding: 0px 0px 0px 10px !important;
        }

        select#ContentPlaceHolder1_ddlOfficer {
            padding: 0px 0px 0px 10px !important;
        }

        input#ContentPlaceHolder1_RadioButtonList1_0 {
            margin-right: 7px;
        }

        input#ContentPlaceHolder1_RadioButtonList1_1 {
            margin-left: 10px;
            margin-right: 7px;
        }

        .form-group label {
            font-size: 14px !important;
        }

        .report-switch label {
            margin-right: 25px;
            font-size: 15px;
            font-weight: 600;
        }

        .report-switch input[type=radio] {
            margin-right: 7px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="content-wrapper">

        <div class="card" style="box-shadow: rgba(149, 157, 165, 0.2) 0px 8px 24px; border-radius: 5px !important">
            <div class="card-body">

                <div class="row">
                    <div class="col-md-12">
                        <h6 class="card-title fw-semibold mb-4">Officer Pendency Report
                           
                            <small class="text-muted" style="font-size: 13px;">(New &gt; 7 days &nbsp;|&nbsp; In-Process &gt; 30 days)</small>
                            <asp:Label ID="lblData" runat="server"></asp:Label>
                        </h6>
                    </div>
                </div>
            <uc:ExportButtons ID="ExportButtons1" runat="server" OnExcelClick="ExportButtons1_ExcelClick" OnPdfClick="ExportButtons1_PdfClick" />
            <div class="card" style="box-shadow: rgba(149,157,165,0.2) 0px 8px 24px; border-radius: 5px !important; margin-bottom: 10px;">
            <div class="card-body" style="padding: 12px 25px;">
                <asp:RadioButtonList ID="rblReport" runat="server" AutoPostBack="true"
                    RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="report-switch"
                    OnSelectedIndexChanged="rblReport_SelectedIndexChanged">
                    <asp:ListItem Text="Inspection" Value="INS" Selected="True"></asp:ListItem>
                    <asp:ListItem Text="Licence &amp; Upgradation" Value="LIC"></asp:ListItem>
                </asp:RadioButtonList>
            </div>
        </div>


                <div class="card-body" style="box-shadow: rgba(0, 0, 0, 0.35) 0px 5px 15px; padding: 25px; margin-bottom: 25px; border-radius: 10px; margin-top: 10px;">
                    <div class="row">


                        <!-- Officer -->
                        <div class="col-md-6">
                            <div class="form-group row">
                                <label class="col-sm-3 col-form-label">Officer:</label>
                                <div class="col-sm-9">
                                    <asp:DropDownList ID="ddlOfficer" runat="server"
                                        AutoPostBack="true"
                                        OnSelectedIndexChanged="ddlOfficer_SelectedIndexChanged"
                                        CssClass="form-control select-form select2"
                                        Style="width: 100% !important;">
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>

                        <!-- Division -->
                        <div class="col-md-6">
                            <div class="form-group row">
                                <label class="col-sm-3 col-form-label">Division:</label>
                                <div class="col-sm-9">
                                    <asp:DropDownList ID="ddldivision" runat="server"
                                        AutoPostBack="true"
                                        OnSelectedIndexChanged="ddldivision_SelectedIndexChanged"
                                        CssClass="form-control select-form select2"
                                        Style="width: 100% !important;">
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>



                        <!-- Search -->
                        <div class="col-md-6">
                            <div class="form-group row">
                                <label class="col-sm-3 col-form-label">Search:</label>
                                <div class="col-sm-9">
                                    <asp:TextBox ID="txtSearch" runat="server"
                                        CssClass="form-control"
                                        Font-Size="15px"
                                        AutoPostBack="true"
                                        OnTextChanged="txtSearch_TextChanged">
                                    </asp:TextBox>
                                </div>
                            </div>
                        </div>

                        <!-- Type -->
                        <div class="col-md-6">
                            <div class="form-group row">
                                <label class="col-sm-3 col-form-label">Type:</label>
                                <div class="col-sm-9">
                                    <asp:RadioButtonList ID="RadioButtonList1"
                                        AutoPostBack="true"
                                        runat="server"
                                        RepeatDirection="Horizontal"
                                        RepeatLayout="Flow"
                                        OnSelectedIndexChanged="RadioButtonList1_SelectedIndexChanged"
                                        CssClass="radio-type-list">
                                        <asp:ListItem Text="Lift/Escalator" Value="1"></asp:ListItem>
                                        <asp:ListItem Text="Line/Substation/Generating Set" Value="0"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                        </div>

                    </div>

                    <div class="row">
                        <div class="col-md-12">
                            <asp:GridView class="table-responsive table table-striped table-hover" ID="GridView1" runat="server" Width="100%"
                                OnRowDataBound="GridView1_RowDataBound" AutoGenerateColumns="false" OnRowCommand="GridView1_RowCommand"
                                OnPageIndexChanging="GridView1_PageIndexChanging" AllowPaging="true" PageSize="500" BorderWidth="1px" BorderColor="#dbddff">
                                <Columns>
                                    <asp:TemplateField Visible="False">
                                        <ItemTemplate>
                                            <asp:Label ID="lblID" runat="server" Text='<%# Eval("InspectionId") %>'></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField Visible="False">
                                        <ItemTemplate>
                                            <asp:Label ID="lblApplicantFor" runat="server" Text='<%# Eval("ApplicantFor") %>'></asp:Label>
                                            <asp:Label ID="lblApproval" runat="server" Text='<%# Eval("ApplicationStatus") %>'></asp:Label>
                                            <asp:Label ID="lblInstallationFor" runat="server" Text='<%# Eval("Installationfor") %>'></asp:Label>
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
                                        <HeaderTemplate>
                                            Inspection<br />
                                            Id
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <asp:LinkButton ID="LinkButton4" runat="server" CommandArgument='<%# Eval("InspectionId") %>' CommandName="Select">
                                                <%# Eval("InspectionId") %>
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Owner Name">
                                        <HeaderStyle Width="25%" CssClass="headercolor textjustify" />
                                        <ItemStyle Width="25%" CssClass="owner-name" />
                                        <ItemTemplate>
                                            <asp:LinkButton runat="server" ID="lnkOwnerName" Text='<%# Eval("OwnerName") %>' CssClass="break-text"
                                                CommandName="ShowDetails" CommandArgument='<%# Eval("CreatedBy") %>' />
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField HeaderText="Contractor Name">
                                        <HeaderStyle Width="22%" CssClass="headercolor textjustify" />
                                        <ItemStyle Width="22%" CssClass="textjustify" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblContractorName" runat="server" Text='<%# Eval("ContractorName") %>' CssClass="break-text-10"></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            Inspection<br />
                                            Type
                                        </HeaderTemplate>
                                        <HeaderStyle Width="10%" CssClass="headercolor" />
                                        <ItemStyle Width="10%" />
                                        <ItemTemplate>
                                            <asp:Label ID="lblInspectionType" runat="server" Text='<%# Eval("TypeOfInspection") %>' CssClass="break-space"></asp:Label>
                                        </ItemTemplate>
                                    </asp:TemplateField>

                                    <asp:BoundField DataField="ApplicationStatus" HeaderText="Status">
                                        <HeaderStyle Width="8%" CssClass="headercolor" />
                                        <ItemStyle Width="8%" />
                                    </asp:BoundField>

                                    <asp:BoundField DataField="RequestDate" HeaderText="Request Date">
                                        <HeaderStyle Width="10%" CssClass="headercolor" />
                                        <ItemStyle Width="10%" />
                                    </asp:BoundField>

                                    <asp:BoundField DataField="AssignTo" HeaderText="Assigned To">
                                        <HeaderStyle Width="10%" CssClass="headercolor" />
                                        <ItemStyle Width="10%" />
                                    </asp:BoundField>

                                    <asp:TemplateField>
                                        <HeaderTemplate>
                                            Pending<br />
                                            Days
                                        </HeaderTemplate>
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

                            <!-- Owner details modal -->
                            <div class="modal fade" id="ownerModal" tabindex="-1" role="dialog" aria-labelledby="ownerModalLabel" aria-hidden="true">
                                <div class="modal-dialog modal-dialog-centered" role="document">
                                    <div class="modal-content">
                                        <div class="modal-header">
                                            <h5 class="modal-title" id="ownerModalLabel">Owner Details</h5>
                                            <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                                        </div>
                                        <div class="modal-body" id="modalBodyContent">
                                            <div class="row">
                                                <div class="col-md-4">
                                                    <label>
                                                        Applicant Type
                                                        <samp style="color: red">* </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txttypeofapplicant" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4">
                                                    <label>
                                                        PAN/TAN Number
                                                        <samp style="color: red">* </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtPANTan" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4">
                                                    <label>
                                                        Electrical Installation For<samp style="color: red"> * </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtElectricalInstallation" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                            </div>
                                            <div class="row">
                                                <div class="col-md-4">
                                                    <label>
                                                        Name of Owner/ Org.<samp style="color: red"> * </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtName" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-8">
                                                    <label>
                                                        Address of Site (As Per Demand Notice of Utility/Electricity Bill)<samp style="color: red"> * </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtAddress" ReadOnly="true" autocomplete="off" runat="server" Style="width: 100%;"></asp:TextBox>
                                                </div>
                                            </div>
                                            <div class="row">
                                                <div class="col-md-4">
                                                    <label>State</label>
                                                    <asp:TextBox class="form-control" ID="txtState" Text="Haryana" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4">
                                                    <label>
                                                        District
                                                        <samp style="color: red">* </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtDistrict" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4">
                                                    <label>PinCode</label>
                                                    <asp:TextBox class="form-control" ID="txtPin" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                            </div>
                                            <div class="row">
                                                <div class="col-md-4" style="margin-top: 20px;">
                                                    <label>
                                                        Contact Number
                                                        <samp style="color: red">* </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtPhone" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4" style="margin-top: 20px;">
                                                    <label>
                                                        Email
                                                        <samp style="color: red">* </samp>
                                                    </label>
                                                    <asp:TextBox class="form-control" ID="txtEmail" ReadOnly="true" autocomplete="off" runat="server"></asp:TextBox>
                                                </div>
                                                <div class="col-md-4" style="margin-top: 45px;">
                                                    <label>Copy of PanNumber</label>
                                                    <asp:LinkButton ID="LnkDocumemtPath" runat="server" OnClick="LnkDocumemtPath_Click">View document </asp:LinkButton>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="modal-footer">
                                            <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <asp:HiddenField ID="HdnPanFilePath" runat="server" />
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <footer class="footer"></footer>

    <script type="text/javascript">
        function openModal() {
            $('#ownerModal').modal('show');
        }

        $(document).ready(function () {
            $('#<%= ddldivision.ClientID %>').select2();
            $('#<%= ddlOfficer.ClientID %>').select2();
        });

        document.addEventListener("DOMContentLoaded", function () {
            // Contractor name ko ~20 char par wrap karna
            document.querySelectorAll('.break-text-10').forEach(function (element) {
                let text = element.innerText;
                let formattedText = '';
                let currentIndex = 0;
                while (currentIndex < text.length) {
                    let chunk = text.slice(currentIndex, currentIndex + 20);
                    if (chunk.length < 20) { formattedText += chunk; break; }
                    let breakIndex = chunk.lastIndexOf(" ");
                    if (breakIndex !== -1) {
                        formattedText += chunk.slice(0, breakIndex) + '<br>';
                        currentIndex += breakIndex + 1;
                    } else {
                        formattedText += chunk + '<br>';
                        currentIndex += 20;
                    }
                }
                element.innerHTML = formattedText.trim();
            });

            // Inspection type ko line-wise todna
            document.querySelectorAll("#<%= GridView1.ClientID %> .break-space").forEach(function (element) {
                element.innerText = element.innerText.split(' ').join('\n');
            });
        });
    </script>
</asp:Content>
