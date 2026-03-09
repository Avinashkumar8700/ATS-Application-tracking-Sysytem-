using System;
using ATS.App_Code;
public partial class Modules_Allocation_AllocationList : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireRole(this, 1, 2); // Admin or HR Manager
    }
}
