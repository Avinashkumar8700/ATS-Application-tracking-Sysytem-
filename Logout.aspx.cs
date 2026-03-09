using System;
using ATS.App_Code;

public partial class Logout : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.Clear();
        Response.Redirect("~/Login.aspx", true);
    }
}
