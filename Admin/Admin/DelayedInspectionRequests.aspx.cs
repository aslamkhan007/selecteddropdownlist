using CEI_PRoject;
using CEIHaryana.CommonUtility;
using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CEIHaryana.Admin
{
    public partial class DelayedInspectionRequests : System.Web.UI.Page
    {
        CEI CEI = new CEI();

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    if (!string.IsNullOrEmpty(Convert.ToString(Session["AdminId"])))
                    {
                        BindDropDownForDivision();
                        BindDropDownForOfficer();
                        GridBind();
                    }
                    else
                    {
                        Session["AdminId"] = "";
                        Response.Redirect("/AdminLogout.aspx", false);
                    }
                }
            }
            catch (Exception)
            {
                Response.Redirect("/AdminLogout.aspx");
            }
        }

        #region Dropdowns
        private void BindDropDownForDivision()
        {
            try
            {
                DataSet dsDivision = CEI.DdlForDivision();
                ddldivision.DataSource = dsDivision;
                ddldivision.DataTextField = "HeadOffice";
                ddldivision.DataValueField = "HeadOffice";
                ddldivision.DataBind();
                ddldivision.Items.Insert(0, new ListItem("All", "0"));
                dsDivision.Clear();
            }
            catch (Exception) { }
        }

        private void BindDropDownForOfficer()
        {
            try
            {
                DataSet ds = CEI.GetActiveOfficers();
                ddlOfficer.DataSource = ds;
                ddlOfficer.DataTextField = "StaffUserId";
                ddlOfficer.DataValueField = "StaffUserId";
                ddlOfficer.DataBind();
                ddlOfficer.Items.Insert(0, new ListItem("All", "0"));
                ds.Clear();
            }
            catch (Exception) { }
        }
        #endregion

        #region Grid
        public void GridBind()
        {
            try
            {
                DataSet ds = CEI.DelayedRequestForAdmin(
                    Convert.ToString(Session["AdminId"]),
                    ddldivision.SelectedValue,
                    RadioButtonList1.SelectedValue,
                    txtSearch.Text.Trim(),
                    ddlOfficer.SelectedValue);

                if (ds != null && ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                {
                    GridView1.DataSource = ds.Tables[0];
                    GridView1.DataBind();
                }
                else
                {
                    GridView1.DataSource = null;
                    GridView1.DataBind();
                    ScriptManager.RegisterStartupScript(this, GetType(), "ServerControlScript", "alert(\"No Record Found\");", true);
                }
                ds?.Dispose();
            }
            catch (Exception)
            {
                //throw;
            }
        }

        protected void GridView1_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            try
            {
                GridView1.PageIndex = e.NewPageIndex;
                GridBind();
            }
            catch { }
        }

        protected void ddldivision_SelectedIndexChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0;
            GridBind();
        }

        protected void ddlOfficer_SelectedIndexChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0;
            GridBind();
        }

        protected void RadioButtonList1_SelectedIndexChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0;
            GridBind();
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0;
            GridBind();
        }

        protected void GridView1_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                Label lblApplicantFor = (Label)e.Row.FindControl("lblApplicantFor");
                if (lblApplicantFor != null && lblApplicantFor.Text == "Power Utility")
                {
                    e.Row.CssClass = "PowerUtilityRowColor";
                }
            }
        }

        protected void GridView1_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            Control ctrl = e.CommandSource as Control;
            if (ctrl == null) return;
            GridViewRow row = ctrl.NamingContainer as GridViewRow;
            if (row == null) return;

            if (e.CommandName == "Select")
            {
                Label lblID = (Label)row.FindControl("lblID");
                Label lblApproval = (Label)row.FindControl("lblApproval");
                Label lblInstallationFor = (Label)row.FindControl("lblInstallationFor");

                Session["Approval"] = lblApproval.Text.Trim();   // New  /  InProcess
                Session["InspectionId"] = lblID.Text;

                string installationFor = lblInstallationFor.Text;
                if (installationFor == "Cinema_Videos Talkies")
                {
                    Response.Redirect("/Admin/CinemaInspectionDetails.aspx", false);
                }
                else if (installationFor == "Lift" || installationFor == "Escalator" || installationFor == "Lift/Escalator"
                      || installationFor == "MultiLift" || installationFor == "MultiEscalator")
                {
                    Response.Redirect("/Admin/LiftInspectionDetails.aspx", false);
                }
                else
                {
                    Response.Redirect("/Admin/InspectionDetails.aspx", false);
                }
            }
            else if (e.CommandName == "ShowDetails")
            {
                Label lblApplicantFor = (Label)row.FindControl("lblApplicantFor");
                string createdBy = e.CommandArgument.ToString();

                ScriptManager.RegisterStartupScript(this, GetType(), "ModalScript", "openModal();", true);

                if (lblApplicantFor.Text == "Power Utility")
                    binddataforPowerUtility(createdBy);
                else
                    binddata(createdBy);
            }
        }
        #endregion

        #region Site owner popup
        protected void binddata(string CreatedBy)
        {
            DataTable dt = CEI.DetailsofSiteOwner(CreatedBy);
            if (dt != null && dt.Rows.Count > 0)
            {
                txttypeofapplicant.Text = dt.Rows[0]["ApplicantType"].ToString();
                txtPANTan.Text = dt.Rows[0]["UserID"].ToString();
                txtElectricalInstallation.Text = dt.Rows[0]["ContractorType"].ToString();
                txtName.Text = dt.Rows[0]["OwnerName"].ToString();
                txtAddress.Text = dt.Rows[0]["Address"].ToString();
                txtDistrict.Text = dt.Rows[0]["District"].ToString();
                txtPin.Text = dt.Rows[0]["Pincode"].ToString();
                txtPhone.Text = dt.Rows[0]["ContactNo"].ToString();
                txtEmail.Text = dt.Rows[0]["Email"].ToString();
                HdnPanFilePath.Value = dt.Rows[0]["CopyofPanNumber"].ToString();
            }
        }

        protected void binddataforPowerUtility(string CreatedBy)
        {
            DataTable dt = CEI.DetailsforPowerUtility(CreatedBy);
            if (dt != null && dt.Rows.Count > 0)
            {
                txttypeofapplicant.Text = dt.Rows[0]["ApplicantType"].ToString();
                txtPANTan.Text = dt.Rows[0]["PANNumber"].ToString();
                txtElectricalInstallation.Text = dt.Rows[0]["ContractorType"].ToString();
                txtName.Text = dt.Rows[0]["OwnerName"].ToString();
                txtAddress.Text = dt.Rows[0]["Address"].ToString();
                txtDistrict.Text = dt.Rows[0]["District"].ToString();
                txtPin.Text = dt.Rows[0]["Pincode"].ToString();
                txtPhone.Text = dt.Rows[0]["ContactNo"].ToString();
                txtEmail.Text = dt.Rows[0]["Email"].ToString();
                HdnPanFilePath.Value = dt.Rows[0]["CopyofPanNumber"].ToString();
            }
        }

        protected void LnkDocumemtPath_Click(object sender, EventArgs e)
        {
            string filePath = HdnPanFilePath.Value;
            if (!string.IsNullOrEmpty(filePath))
            {
                string fileUrl = "https://uat.ceiharyana.com" + filePath;
                string script = $@"<script>window.open('{fileUrl}', '_blank');</script>";
                ClientScript.RegisterStartupScript(this.GetType(), "OpenFileInNewTab", script);
            }
            else
            {
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alert", "alert('Siteowner has not uploaded the PAN card yet!');", true);
            }
        }
        #endregion

        #region Export
        private bool CheckAdminSession()
        {
            if (string.IsNullOrWhiteSpace(Convert.ToString(Session["AdminId"])))
            {
                Session["AdminId"] = "";
                Response.Redirect("/AdminLogout.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return false;
            }
            return true;
        }

        // Grid jaisa hi data (same SP + same filters + officer) export hoga
        private DataTable GetExportData()
        {
            DataSet ds = CEI.DelayedRequestForAdmin(
                Convert.ToString(Session["AdminId"]),
                ddldivision.SelectedValue,
                RadioButtonList1.SelectedValue,
                txtSearch.Text.Trim(),
                ddlOfficer.SelectedValue);

            if (ds == null || ds.Tables.Count == 0) return null;

            DataTable src = ds.Tables[0];
            DataTable dt = new DataTable();
            dt.Columns.Add("S.No", typeof(int));
            dt.Columns.Add("Inspection Id", typeof(string));
            dt.Columns.Add("Owner Name", typeof(string));
            dt.Columns.Add("Contractor Name", typeof(string));
            dt.Columns.Add("Inspection Type", typeof(string));
            dt.Columns.Add("Status", typeof(string));
            dt.Columns.Add("Request Date", typeof(string));
            dt.Columns.Add("Assigned To", typeof(string));
            dt.Columns.Add("Pending Days", typeof(int));

            int i = 1;
            foreach (DataRow r in src.Rows)
            {
                dt.Rows.Add(i++,
                    Convert.ToString(r["InspectionId"]),
                    Convert.ToString(r["OwnerName"]),
                    Convert.ToString(r["ContractorName"]),
                    Convert.ToString(r["TypeOfInspection"]),
                    Convert.ToString(r["Stage"]),
                    Convert.ToString(r["RequestDate"]),
                    Convert.ToString(r["AssignTo"]),
                    r["PendingDays"] == DBNull.Value ? 0 : Convert.ToInt32(r["PendingDays"]));
            }
            return dt;
        }

        protected void ExportButtons1_ExcelClick(object sender, EventArgs e)
        {
            if (!CheckAdminSession()) return;
            ExportHelper.Run(this, ExportType.Excel, GetExportData,
                "DelayedInspectionRequests", "Delayed Inspection Requests");
        }

        protected void ExportButtons1_PdfClick(object sender, EventArgs e)
        {
            if (!CheckAdminSession()) return;
            ExportHelper.Run(this, ExportType.Pdf, GetExportData,
                "DelayedInspectionRequests", "Delayed Inspection Requests");
        }
        #endregion
        protected void rblReport_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (rblReport.SelectedValue == "LIC")
                Response.Redirect("/Admin/Licence_Upgrade_OfficerPendency.aspx", false);
        }

    }
}
