using CEI_PRoject;
using CEIHaryana.CommonUtility;
using CEIHaryana.Print_Forms;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Text;

namespace CEIHaryana.Admin
{
    public partial class Approved_Licence_Approval_Cei_List : System.Web.UI.Page
    {
        //PAGE CREATED BY ASLAM
        CEI CEI = new CEI();
        string LoginID = string.Empty;
        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    if (!string.IsNullOrEmpty(Convert.ToString(Session["AdminId"])))
                    {
                        GridBind();
                    }
                    else
                    {
                        RedirectToLogin();
                    }
                }
            }
            catch (Exception ex)
            {
                RedirectToLogin();
            }
        }
        public void GridBind(string statusFilter = null)
        {
            try
            {
                ViewState["LicenceStatusFilter"] = statusFilter;
                Session["LicenceStatusFilter"] = statusFilter;
                //DataTable dt = CEI.Licence_CEI_Approved_FinalRecommendationList(statusFilter);
                DataTable dt = GetFilteredData();
                if (dt != null && dt.Rows.Count > 0)
                {
                    GridView1.DataSource = dt;
                    GridView1.DataBind();
                }
                else
                {
                    GridView1.DataSource = null;
                    GridView1.DataBind();
                }
                dt?.Dispose();
            }
            catch (Exception ex)
            {
                string errorScript = "alert(\"An error occurred: " +
                                     ex.Message.Replace("'", "\\'") + "\");";
                ScriptManager.RegisterStartupScript(this, GetType(), "errorMessage", errorScript, true);
            }
        }
        protected void GridView1_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Select" || e.CommandName == "Print")
            {
                Control ctrl = e.CommandSource as Control;
                GridViewRow row = ctrl.Parent.NamingContainer as GridViewRow;
                Label lblApplicationId = (Label)row.FindControl("lblApplicationId");
                Label lblgetCategory = (Label)row.FindControl("lblgetCategory");
                Label lblLicenceType = (Label)row.FindControl("lblLicenceType");

                string applicationId = lblApplicationId?.Text;
                string category = lblgetCategory?.Text;

                Session["Application_Id"] = applicationId;

                if (e.CommandName == "Select")
                {
                    Response.Redirect("Licence_Approval_DetailsView_Cei.aspx", false);
                    return;
                }

                if (e.CommandName == "Print")
                {

                    if (!string.IsNullOrEmpty(lblLicenceType.Text) && lblLicenceType.Text == "New")
                    {
                        switch (category)
                        {
                            case "Contractor":
                                Response.Redirect("/Print_Forms/Contractor_Licence_New_Certificate.aspx", false);
                                break;
                            case "Supervisor":
                                Response.Redirect("/Print_Forms/Certificate_of_Competency.aspx", false);
                                break;
                            case "Wireman":
                                Response.Redirect("/Print_Forms/Certificate_of_wireman_Permit.aspx", false);
                                break;
                        }
                    }
                    else if (!string.IsNullOrEmpty(lblLicenceType.Text) && lblLicenceType.Text == "Renewal")
                    {
                        switch (category)
                        {
                            case "Contractor":
                                Response.Redirect("/Print_Forms/ContractorLicenceRenewal.aspx", false);
                                break;
                            case "Supervisor":

                                Response.Redirect("/Print_Forms/CertificateOfCompetencyRenewal.aspx", false);
                                break;
                            case "Wireman":
                                Response.Redirect("/Print_Forms/CertificateOfWiremanPermitRenewal.aspx", false);
                                break;
                        }
                    }

                }
            }
        }

        private void RedirectToLogin()
        {
            Session["AdminId"] = null;
            Response.Redirect("/AdminLogout.aspx", false);
        }


        // Current selected tab ka filter (ViewState, na mile to Session)
        private string CurrentFilter()
        {
            string f = ViewState["LicenceStatusFilter"] as string
                       ?? Session["LicenceStatusFilter"] as string;
            return (f != null && f.Equals("All", StringComparison.OrdinalIgnoreCase)) ? null : f;
        }

        // Tab ka text (cards wala). Export ki heading yahi banegi.
        private string CurrentTabTitle()
        {
            string f = CurrentFilter();
            if (string.IsNullOrEmpty(f)) return "Total Application";
            if (f.Equals("Approved", StringComparison.OrdinalIgnoreCase)) return "Total Approved Licence Applications";
            if (f.Equals("Return", StringComparison.OrdinalIgnoreCase)) return "Total Returned Licence Applications";
            if (f.Equals("Rejected", StringComparison.OrdinalIgnoreCase)) return "Total Rejected Licence Applications";
            return "In Process Licence Applications";
        }

        // Grid aur Export dono isi se data lete hain (tab filter + search)
        private DataTable GetFilteredData()
        {
            DataTable dt = CEI.Licence_CEI_Approved_FinalRecommendationList(CurrentFilter());
            string s = txtSearch.Text.Trim();
            if (dt == null || dt.Rows.Count == 0 || s.Length == 0) return dt;

            string like = EscapeLike(s);
            var parts = dt.Columns.Cast<DataColumn>()
                .Where(c => c.DataType != typeof(byte[]))
                .Select(c => "Convert([" + c.ColumnName + "], 'System.String') LIKE '%" + like + "%'");

            DataView dv = new DataView(dt) { RowFilter = string.Join(" OR ", parts) };
            return dv.ToTable();
        }

        // Export ke liye data - Search filter nahi lagega
        private DataTable GetExportData()
        {
            return CEI.Licence_CEI_Approved_FinalRecommendationList(CurrentFilter());
        }

        private static string EscapeLike(string s)
        {
            var sb = new StringBuilder();
            foreach (char c in s)
            {
                if (c == '\'') sb.Append("''");
                else if (c == '[' || c == ']' || c == '%' || c == '*') sb.Append('[').Append(c).Append(']');
                else sb.Append(c);
            }
            return sb.ToString();
        }

        protected void GridView1_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            GridView1.PageIndex = e.NewPageIndex;
            GridBind(CurrentFilter());
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            GridView1.PageIndex = 0;
            GridBind(CurrentFilter());
        }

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
        protected void ExportButtons1_ExcelClick(object sender, EventArgs e)
        {
            if (!CheckAdminSession())
                return;
            ExportHelper.Run(this, ExportType.Excel, GetFilteredData,
                "LicenceApprovalList", CurrentTabTitle());
        }

        protected void ExportButtons1_PdfClick(object sender, EventArgs e)
        {
            if (!CheckAdminSession())
                return;
            ExportHelper.Run(this, ExportType.Pdf, GetFilteredData,
                "LicenceApprovalList", CurrentTabTitle());
        }
    }
}