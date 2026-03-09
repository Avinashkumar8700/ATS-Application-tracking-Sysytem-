using System;
using ATS.App_Code;

public partial class Dashboard : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
        if (!IsPostBack)
        {
            lblWelcome.Text = SessionHelper.FullName;
            lblRole.Text = SessionHelper.RoleName;
        }
    }
}
