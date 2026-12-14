using CEI_PRoject;
using CEIHaryana.CommonUtility;
using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CEIHaryana.Admin
{
    public partial class Licence_Upgrade_OfficerPendency : System.Web.UI.Page
    {
        CEI CEI = new CEI();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    if (!string.IsNullOrEmpty(Convert.ToString(Session["AdminId"])))
                    {
                        BindDropDownForOfficer();
                        GridBind();
                    }
                    else
                    {
                        Session["AdminId"] = "";
                        Response.Redirect("/AdminLogout.aspx", false);
                    }
                }
                catch (Exception)
                {
                    Response.Redirect("/AdminLogout.aspx", false);
                }
            }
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

        protected void rblReport_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (rblReport.SelectedValue == "INS")
                Response.Redirect("/Admin/DelayedInspectionRequests.aspx", false);
        }


        #region Grid
        public void GridBind()
        {
            try
            {
                DataSet ds = CEI.LicenceUpgradeDelayedForAdmin(
                    Convert.ToString(Session["AdminId"]),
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
            catch (Exception) { }
        }

        protected void GridView1_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            try { GridView1.PageIndex = e.NewPageIndex; GridBind(); } catch { }
        }

        protected void ddlOfficer_SelectedIndexChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0; GridBind();
        }

        protected void RadioButtonList1_SelectedIndexChanged(object sender, EventArgs e)
        {
            // GridView1.PageIndex = 0; GridBind();
            if (RadioButtonList1.SelectedValue == "0") // Upgradation
            {
                ddlOfficer.Items.Clear();

                ddlOfficer.Items.Add(new ListItem("All", "0"));
                ddlOfficer.Items.Add(new ListItem("CEI", "CEI"));
                ddlOfficer.Items.Add(new ListItem("SUP_CDG", "SUP_CDG"));
                ddlOfficer.Items.Add(new ListItem("USER", "USER"));
            }
            else
            {
                // Licence / All ke liye existing dropdown binding
                BindDropDownForOfficer();
            }

            GridView1.PageIndex = 0;
            GridBind();
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0; GridBind();
        }

        protected void GridView1_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            Control ctrl = e.CommandSource as Control;
            if (ctrl == null) return;
            GridViewRow row = ctrl.NamingContainer as GridViewRow;
            if (row == null) return;

            if (e.CommandName == "Select")
            {
                string applicationId = ((Label)row.FindControl("lblApplicationId")).Text.Trim();
                string id = ((Label)row.FindControl("lblID")).Text.Trim();
                string requestType = ((Label)row.FindControl("lblRequestType")).Text.Trim();
                string category = ((Label)row.FindControl("lblCategory")).Text.Trim();

                if (requestType == "Licence")
                {
                    Session["Application_Id"] = applicationId;
                    Response.Redirect("/Admin/Licence_Approval_DetailsView_Cei.aspx", false);
                }
                else // Upgradation
                {
                    Session["id"] = id;
                    if (category == "Supervisor")
                        Response.Redirect("/Admin/Supervisor_Upgradation_Details_View.aspx", false);
                    else if (category == "Contractor")
                        Response.Redirect("/Admin/Contractor_Upgradation_Details_View.aspx", false);
                }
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

        private DataTable GetExportData()
        {
            DataSet ds = CEI.LicenceUpgradeDelayedForAdmin(
                Convert.ToString(Session["AdminId"]),
                RadioButtonList1.SelectedValue,
                txtSearch.Text.Trim(),
                ddlOfficer.SelectedValue);

            if (ds == null || ds.Tables.Count == 0) return null;

            DataTable src = ds.Tables[0];
            DataTable dt = new DataTable();
            dt.Columns.Add("S.No", typeof(int));
            dt.Columns.Add("Application Id", typeof(string));
            dt.Columns.Add("Type", typeof(string));
            dt.Columns.Add("Category", typeof(string));
            dt.Columns.Add("Name", typeof(string));
            dt.Columns.Add("Licence Type", typeof(string));
            dt.Columns.Add("Status", typeof(string));
            dt.Columns.Add("Request Date", typeof(string));
            dt.Columns.Add("Assigned To", typeof(string));
            dt.Columns.Add("Pending Days", typeof(int));

            int i = 1;
            foreach (DataRow r in src.Rows)
            {
                dt.Rows.Add(i++,
                    Convert.ToString(r["ApplicationId"]),
                    Convert.ToString(r["RequestType"]),
                    Convert.ToString(r["Category"]),
                    Convert.ToString(r["Name"]),
                    Convert.ToString(r["LicenceType"]),
                    Convert.ToString(r["ApplicationStatus"]),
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
                "LicenceUpgradePendency", "Licence & Upgradation Officer Pendency");
        }

        protected void ExportButtons1_PdfClick(object sender, EventArgs e)
        {
            if (!CheckAdminSession()) return;
            ExportHelper.Run(this, ExportType.Pdf, GetExportData,
                "LicenceUpgradePendency", "Licence & Upgradation Officer Pendency");
        }
        #endregion
    }
}
