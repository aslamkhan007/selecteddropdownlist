using System;
using System.Web.UI;

namespace CEIHaryana.Industry
{
    public partial class InspectionPush : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                Response.ContentType = "text/plain";
                Response.Buffer = false;
                Server.ScriptTimeout = 3600;

                if (Request.QueryString["key"] != PushConfig.RunKey)
                {
                    Response.StatusCode = 403;
                    Response.Write("Forbidden");
                    return;
                }

                var runner = new InspectionPushRunner(Write);
                runner.Run();
                hfTaskCompleted.Value = "true";
            }
        }

        private void Write(string msg)
        {
            try
            {
                Response.Write(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + msg + "\n");
                Response.Flush();
            }
            catch
            {
                // client (scheduler) disconnected: keep running, results are in DB anyway
            }
        }
    }
}