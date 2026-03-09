using System;
using ATS.App_Code;
public partial class Admin_ManageDepartments : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e) { SessionHelper.RequireRole(this, 1); }
}
