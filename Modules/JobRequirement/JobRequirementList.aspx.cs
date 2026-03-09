using System;
using ATS.App_Code;

public partial class Modules_JobRequirement_JobRequirementList : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.RequireLogin(this);
    }
}
