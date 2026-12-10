<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/Admin_Master.Master" AutoEventWireup="true" CodeBehind="UpgradationRequestHistory.aspx.cs" Inherits="CEIHaryana.Admin.UpgradationRequestHistory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="https://kit.fontawesome.com/57676f1d80.js" crossorigin="anonymous"></script>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Remember to include jQuery :) -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.0.0/jquery.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-modal/0.9.2/jquery.modal.min.js"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jquery-modal/0.9.2/jquery.modal.min.css" />
    <!-- Make sure this is in your <head> or Master Page -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" integrity="..." crossorigin="anonymous" />

    <!-- jQuery Modal -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-modal/0.9.1/jquery.modal.min.js"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jquery-modal/0.9.1/jquery.modal.min.css" />
    <style type="text/css">
        input#btnSearch {
            color: #fff;
            background-color: #007bff;
            border-color: #007bff;
            border-radius: 5px;
            padding: 10px !important;
        }

        .btn-primary, .wizard > .actions a {
            color: #fff !important;
            background-color: #4B49AC;
            border-color: #4B49AC;
            padding: 5px !important;
        }

        a.close-modal {
            width: 0px !important;
        }

        .jquery-modal.blocker.current {
            margin-top: 50px;
            height: 95%;
        }

        .modal {
            max-width: 60%; /* Adjust the maximum width as needed */
            margin: -40px; /* Center the modal horizontally */
            background-color: white; /* Background color for the modal */
            padding: 20px; /* Add padding for content */
            border-radius: 10px; /* Rounded corners for the modal */
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.5); /* Optional shadow effect */
            position: fixed; /* Fixed positioning to make it a popup */
            top: 50%; /* Center vertically */
            left: 50%; /* Center horizontally */
            transform: translate(-50%, -40%); /* Center using transform */
            z-index: 9999; /* Ensure it's on top of other content */
        }

        .row-modal {
            margin-top: 15px;
        }



        th.GridViewRowHeader {
            padding: 10px 17px 10px 10px;
            width: 1%;
        }

        th.AlignHeader {
            text-align: left;
        }

        td.NameRow {
            text-align: initial;
            padding: 5px;
            width: 20%;
        }

        th.WorkDetails {
            text-align: initial;
        }

        td.WorkDetailsRow {
            text-align: initial;
            padding: 0px 5px 0px 5px;
        }

        th.WorkDetails {
            padding: 0px 0px 0px 10px;
        }

        td.IntimationIdRow {
            padding: 0px 5px 0px 5px;
        }

        .pagination-ys {
            /*display: inline-block;*/
            padding-left: 0;
            margin: 20px 0;
            border-radius: 4px;
        }

            .pagination-ys table > tbody > tr > td {
                display: contents;
            }

                .pagination-ys table > tbody > tr > td > a,
                .pagination-ys table > tbody > tr > td > span {
                    position: relative;
                    float: left;
                    padding: 8px 12px;
                    line-height: 1.42857143;
                    text-decoration: none;
                    color: #dd4814;
                    background-color: #ffffff;
                    border: 1px solid #dddddd;
                    margin-left: -1px;
                }

                .pagination-ys table > tbody > tr > td > span {
                    position: relative;
                    float: left;
                    padding: 8px 12px;
                    line-height: 1.42857143;
                    text-decoration: none;
                    margin-left: -1px;
                    z-index: 2;
                    color: #aea79f;
                    background-color: #f5f5f5;
                    border-color: #dddddd;
                    cursor: default;
                }

                .pagination-ys table > tbody > tr > td:first-child > a,
                .pagination-ys table > tbody > tr > td:first-child > span {
                    margin-left: 0;
                    border-bottom-left-radius: 4px;
                    border-top-left-radius: 4px;
                }

                .pagination-ys table > tbody > tr > td:last-child > a,
                .pagination-ys table > tbody > tr > td:last-child > span {
                    border-bottom-right-radius: 4px;
                    border-top-right-radius: 4px;
                }

                .pagination-ys table > tbody > tr > td > a:hover,
                .pagination-ys table > tbody > tr > td > span:hover,
                .pagination-ys table > tbody > tr > td > a:focus,
                .pagination-ys table > tbody > tr > td > span:focus {
                    color: #97310e;
                    background-color: #eeeeee;
                    border-color: #dddddd;
                }

        .headercolor {
            background-color: #9292cc;
        }

        th.headercolor {
            text-align: left;
        }

        td.itemstylecss {
            text-align: left;
            padding-left: 12px;
        }

        .ReturnedRowColor {
            background-color: #f9c7c7 !important;
        }

        input#ContentPlaceHolder1_txtsearch {
            height: 30px;
        }

        input#ContentPlaceHolder1_btnSearch {
            height: 30px;
        }

        .lic-dashboard-card {
            border-radius: 10px;
            padding: 20px;
            height: 90px;
            color: #fff;
            box-shadow: rgba(0, 0, 0, 0.24) 0px 3px 8px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-right: 31px;
        }

        .lic-dashboard-text {
            text-align: right;
        }

            .lic-dashboard-text h3 {
                margin: 0;
                font-size: 30px !important;
                font-weight: bold;
                color: white !important;
            }

            .lic-dashboard-text p {
                margin: 0;
                font-weight: 600;
                margin-top: 12px;
                font-size: 13px !important;
                color: white !important;
            }

        .lic-tab-link:hover .lic-dashboard-card {
            box-shadow: rgba(0, 0, 0, 0.35) 0px 5px 15px !important;
            border-radius: 10px !important;
        }

        svg.lic-icon {
            margin-right: 10px;
            color: white !important;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="content-wrapper">

        <div class="card" style="background: #f9f9f9; margin-bottom: 10px;
     box-shadow: rgba(0,0,0,0.24) 0px 3px 8px;
     padding: 10px 24px 10px 25px; border-radius: 10px;">
 <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-5 g-3">

     <%-- ── Card 1 : All ── --%>
     <div class="col">
         <asp:LinkButton runat="server" ID="lnkAll"
             CssClass="lic-tab-link"
             CommandName="FilterLicence" CommandArgument="All"
             OnCommand="TabCard_Command"
             Style="text-decoration: none; display: block;">
             <div class="lic-dashboard-card" style="background-color: #6c4ebf; cursor: pointer;">
                 <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="white"
                     class="lic-icon bi bi-file-earmark-plus" viewBox="0 0 16 16">
                     <path d="M8 6.5a.5.5 0 0 1 .5.5v1.5H10a.5.5 0 0 1 0 1H8.5V11a.5.5 0 0 1-1 0V9.5H6a.5.5 0 0 1 0-1h1.5V7a.5.5 0 0 1 .5-.5" />
                     <path d="M14 4.5V14a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V2a2 2 0 0 1 2-2h5.5zm-3 0A1.5 1.5 0 0 1 9.5 3V1H4a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1V4.5z" />
                 </svg>
                 <div class="lic-dashboard-text">
                     <h3>
                         <asp:Literal ID="litAllCount" runat="server" /></h3>
                     <p>Total Application</p>
                 </div>
             </div>
         </asp:LinkButton></div><%-- ── Card 3 : Approved ── --%><div class="col">
         <asp:LinkButton runat="server" ID="lnkApproved"
             CssClass="lic-tab-link"
             CommandName="FilterLicence" CommandArgument="Approved"
             OnCommand="TabCard_Command"
             Style="text-decoration: none; display: block;">
             <div class="lic-dashboard-card" style="background-color: #64c395; cursor: pointer;">
                 <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor"
                     class="lic-icon bi bi-file-earmark-check" viewBox="0 0 16 16">
                     <path d="M10.854 7.854a.5.5 0 0 0-.708-.708L7.5 9.793 6.354 8.646a.5.5 0 1 0-.708.708l1.5 1.5a.5.5 0 0 0 .708 0z" />
                     <path d="M14 14V4.5L9.5 0H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2M9.5 3A1.5 1.5 0 0 0 11 4.5h2V14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V2a1 1 0 0 1 1-1h5.5z" />
                 </svg>
                 <div class="lic-dashboard-text">
                     <h3>
                         <asp:Literal ID="litApprovedCount" runat="server" /></h3>
                     <p>Total Approved</p>
                 </div>
             </div>
         </asp:LinkButton></div><%-- ── Card 5 : Returned ── --%><div class="col">
         <asp:LinkButton runat="server" ID="lnkReturned"
             CssClass="lic-tab-link"
             CommandName="FilterLicence" CommandArgument="Return"
             OnCommand="TabCard_Command"
             Style="text-decoration: none; display: block;">
             <div class="lic-dashboard-card" style="background-color: #fd8160; cursor: pointer;">
                 <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor"
                     class="lic-icon bi bi-arrow-return-left" viewBox="0 0 16 16">
                     <path fill-rule="evenodd" d="M14.5 1.5a.5.5 0 0 1 .5.5v4.8a2.5 2.5 0 0 1-2.5 2.5H2.707l3.347 3.346a.5.5 0 0 1-.708.708l-4.2-4.2a.5.5 0 0 1 0-.708l4-4a.5.5 0 1 1 .708.708L2.707 8.3H12.5A1.5 1.5 0 0 0 14 6.8V2a.5.5 0 0 1 .5-.5" />
                 </svg>
                 <div class="lic-dashboard-text">
                     <h3>
                         <asp:Literal ID="litReturnedCount" runat="server" /></h3>
                     <p>Total Returned</p>
                 </div>
             </div>
         </asp:LinkButton></div><%-- ── Card 4 : Rejected ── --%><div class="col">
         <asp:LinkButton runat="server" ID="lnkRejected"
             CssClass="lic-tab-link"
             CommandName="FilterLicence" CommandArgument="Rejected"
             OnCommand="TabCard_Command"
             Style="text-decoration: none; display: block;">
             <div class="lic-dashboard-card" style="background-color: #e05c5c; cursor: pointer;">
                 <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor"
                     class="lic-icon bi bi-file-earmark-x" viewBox="0 0 16 16">
                     <path d="M6.854 7.146a.5.5 0 1 0-.708.708L7.293 9l-1.147 1.146a.5.5 0 0 0 .708.708L8 9.707l1.146 1.147a.5.5 0 0 0 .708-.708L8.707 9l1.147-1.146a.5.5 0 0 0-.708-.708L8 8.293z" />
                     <path d="M14 14V4.5L9.5 0H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2M9.5 3A1.5 1.5 0 0 0 11 4.5h2V14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V2a1 1 0 0 1 1-1h5.5z" />
                 </svg>
                 <div class="lic-dashboard-text">
                     <h3>
                         <asp:Literal ID="litRejectedCount" runat="server" /></h3>
                     <p>Total Rejected</p>
                 </div>
             </div>
         </asp:LinkButton></div><%-- ── Card 2 : InProcess ── --%><div class="col">
         <asp:LinkButton runat="server" ID="lnkInProcess"
             CssClass="lic-tab-link"
             CommandName="FilterLicence" CommandArgument="Submit,Scrutiny,Scrutinized"
             OnCommand="TabCard_Command"
             Style="text-decoration: none; display: block;">
             <div class="lic-dashboard-card" style="background-color: #f3399e; cursor: pointer;">
                 <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor"
                     class="lic-icon bi bi-journal-medical" viewBox="0 0 16 16">
                     <path fill-rule="evenodd" d="M8 4a.5.5 0 0 1 .5.5v.634l.549-.317a.5.5 0 1 1 .5.866L9 6l.549.317a.5.5 0 1 1-.5.866L8.5 6.866V7.5a.5.5 0 0 1-1 0v-.634l-.549.317a.5.5 0 1 1-.5-.866L7 6l-.549-.317a.5.5 0 0 1 .5-.866l.549.317V4.5A.5.5 0 0 1 8 4M5 9.5a.5.5 0 0 1 .5-.5h5a.5.5 0 0 1 0 1h-5a.5.5 0 0 1-.5-.5m0 2a.5.5 0 0 1 .5-.5h5a.5.5 0 0 1 0 1h-5a.5.5 0 0 1-.5-.5" />
                     <path d="M3 0h10a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2v-1h1v1a1 1 0 0 0 1 1h10a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1H3a1 1 0 0 0-1 1v1H1V2a2 2 0 0 1 2-2" />
                     <path d="M1 5v-.5a.5.5 0 0 1 1 0V5h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1zm0 3v-.5a.5.5 0 0 1 1 0V8h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1zm0 3v-.5a.5.5 0 0 1 1 0v.5h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1z" />
                 </svg>
                 <div class="lic-dashboard-text">
                     <h3>
                         <asp:Literal ID="litInProcessCount" runat="server" /></h3>
                     <p>In Process</p>
                 </div>
             </div>
         </asp:LinkButton></div></div></div><div class="card" style="box-shadow: rgba(149, 157, 165, 0.2) 0px 8px 24px; border-radius: 5px !important">
           <div class="card-body">
                <div class="row ">
                    <div class="col-sm-4 col-md-4">
                        <h6 class="card-title fw-semibold mb-4">
                            <asp:Label ID="lblData" runat="server"></asp:Label></h6></div></div><div class="card-body" style="box-shadow: rgba(0, 0, 0, 0.35) 0px 5px 15px; padding: 25px; margin-bottom: 25px; border-radius: 10px; margin-top: 10px;">

                    <div class="row">
                        <div class="col-md-3"></div>
                        <div class="col-md-6" style="text-align: center; box-shadow: rgba(0, 0, 0, 0.35) 0px 5px 15px; padding-top: 8px; padding-bottom: 8px; border-radius: 10px; top: 0px; left: 0px;">
                            <h6 class="card-title fw-semibold mb-4" style="font-weight: 700; margin-bottom: 0px !important;">LICENCE UPGRADATION HISTORY</h6></div><br />
                        <div class="col-md-3"></div>
                    </div>
                    <div class="row" style="margin-bottom: 15px; margin-top: 2%;">
                        <div class="col-md-3">
                            <asp:Panel ID="Panel3" runat="server">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <asp:Label ID="Label3" runat="server" Text="Search:" Style="margin-bottom: 0px; font-size: 13px;" />
                                    <asp:TextBox CssClass="form-control" ID="txtsearch" runat="server" autocomplete="off" TabIndex="1" Font-Size="15px"></asp:TextBox></div></asp:Panel></div><div class="col-md-3">
                            <asp:Button ID="btnSearch" Text="Search" runat="server" ValidationGroup="Search" class="btn btn-primary mr-2" OnClick="btnSearch_Click" Style="border-radius: 8px !important;" />
                        </div>

                    </div>
                    <div style="margin-top: 1%">
                        <asp:GridView class="table-responsive table table-striped table-hover" ID="GridView1" AutoPostBack="true" runat="server" Width="100%" AutoGenerateColumns="false"
                            AllowPaging="true" PageSize="50" OnPageIndexChanging="GridView1_PageIndexChanging" BorderWidth="1px" BorderColor="#dbddff" OnRowDataBound="GridView1_RowDataBound" OnRowCommand="GridView1_RowCommand">
                            <PagerStyle CssClass="pagination-ys" />
                            <Columns>
                                <asp:TemplateField HeaderText="SNo">
                                    <HeaderStyle Width="5%" CssClass="headercolor" />
                                    <ItemStyle Width="5%" />
                                    <ItemTemplate>
                                        <%#Container.DataItemIndex+1 %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Id" Visible="False">
                                    <ItemTemplate>
                                        <asp:Label ID="lblID" runat="server" Text='<%#Eval("Id") %>'></asp:Label><asp:Label ID="lblType" runat="server" Text='<%#Eval("ApplicationType") %>'></asp:Label><asp:Label ID="lblApplicationID" runat="server" Text='<%#Eval("ApplicationID") %>'></asp:Label></ItemTemplate></asp:TemplateField><%--                                <asp:BoundField DataField="ApplicationID" HeaderText="App. ID">
                                <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems itemstylecss" />
                            </asp:BoundField>--%><asp:TemplateField HeaderText="App. ID">
                                <HeaderStyle HorizontalAlign="Left" CssClass="GridViewRowHeader headercolor" />
                                <ItemStyle HorizontalAlign="Left" />
                                <ItemTemplate>
                                    <asp:LinkButton ID="LinkButton2" runat="server" AutoPostBack="true" CommandArgument=' <%#Eval("ApplicationID") %> ' CommandName="Select"><%#Eval("ApplicationID") %></asp:LinkButton></ItemTemplate></asp:TemplateField><asp:BoundField DataField="ApplicationType" HeaderText="App. Type">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems itemstylecss" />
                                </asp:BoundField>
                                <asp:BoundField DataField="Name" HeaderText="Supervisor Name">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems itemstylecss" />
                                </asp:BoundField>
                                <asp:BoundField DataField="LicenceLevelAppliedFor" HeaderText="Applied Voltage">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems " />
                                </asp:BoundField>
                                <asp:BoundField DataField="CurrentLicenceVoltageLevel" HeaderText="Current Voltage">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems " />
                                </asp:BoundField>
                                <%--<asp:BoundField DataField="OldCertificate" HeaderText="Old certificate">
        <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
        <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems " />
    </asp:BoundField>--%>
                                <asp:BoundField DataField="NewCertificate" HeaderText="Certificate No.">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems " />
                                </asp:BoundField>
                                <asp:BoundField DataField="CreatedDate" HeaderText="Request Date">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems" />
                                </asp:BoundField>
                                <asp:BoundField DataField="ApprovedDate" HeaderText="Approve Date">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems" />
                                </asp:BoundField>
                                <asp:BoundField DataField="ApplicationStatus" HeaderText="Status">
                                    <HeaderStyle HorizontalAlign="center" CssClass="GridViewRowHeader headercolor" />
                                    <ItemStyle HorizontalAlign="center" CssClass="GridViewRowItems itemstylecss" />
                                </asp:BoundField>
                                <asp:TemplateField>
                                    <HeaderStyle Width="10%" CssClass="headercolor" />
                                    <ItemStyle Width="10%" />
                                    <ItemTemplate>
                                        <asp:LinkButton ID="LinkButton1" Style="padding: 0px 5px 0px 5px; font-size: 18px; border-radius: 3px;" runat="server" Visible="false"
                                            Text="<i class='fa fa-print' style='color:white !important;'></i>" CssClass='greenButton btn-primary' CommandName="Print" CommandArgument="<%# Container.DataItemIndex %>">
                                        </asp:LinkButton></ItemTemplate></asp:TemplateField></Columns><FooterStyle BackColor="White" ForeColor="#000066" />
                            <HeaderStyle BackColor="#006699" Font-Bold="True" ForeColor="White" HorizontalAlign="Center" />
                            <PagerStyle BackColor="White" ForeColor="#000066" HorizontalAlign="Center" />
                            <RowStyle ForeColor="#000066" />
                            <SelectedRowStyle BackColor="#669999" Font-Bold="True" ForeColor="White" />
                            <SortedAscendingCellStyle BackColor="#F1F1F1" />
                            <SortedAscendingHeaderStyle BackColor="#007DBB" />
                            <SortedDescendingCellStyle BackColor="#CAC9C9" />
                            <SortedDescendingHeaderStyle BackColor="#00547E" />
                        </asp:GridView>
                    </div>


                </div>
            </div>
        </div>
    </div>
    <script>
        function showModal() {
            $('#ex1').modal('show');
        }
        function CloseModalAndRedirect() {
            $('#ex1').modal('hide');
            window.location.href = "TestReportForm.aspx";
        }

    </script>
    <script type="text/javascript">
        function Search_Gridview(strKey) {
            var strData = strKey.value.toLowerCase().split(" ");
            var tblData = document.getElementById("<%=GridView1.ClientID %>");
            var rowData;
            for (var i = 1; i < tblData.rows.length; i++) {
                rowData = tblData.rows[i].innerHTML;
                var styleDisplay = 'none';
                for (var j = 0; j < strData.length; j++) {
                    if (rowData.toLowerCase().indexOf(strData[j]) >= 0)
                        styleDisplay = '';
                    else {
                        styleDisplay = 'none';
                        break;
                    }
                }
                tblData.rows[i].style.display = styleDisplay;
            }

        }
        function SearchOnEnter(event) {
            if (event.keyCode === 13) {
                event.preventDefault();
                Search_Gridview(document.getElementById('txtSearch'));
            }
        }
    </script>
</asp:Content>

