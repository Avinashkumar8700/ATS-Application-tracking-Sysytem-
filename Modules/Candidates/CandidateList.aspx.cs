using System;
using ATS.App_Code;
public partial class Modules_Candidates_CandidateList : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e) { SessionHelper.RequireLogin(this); }
}
