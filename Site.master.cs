using System;
using System.Web.UI;
using ATS.App_Code;

public partial class SiteMaster : MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // Require login for all pages using this master
        SessionHelper.RequireLogin(this.Page);

        // Show/hide sidebar panels based on role
        int roleID = SessionHelper.RoleID;

        // Allocation: HR Manager only
        pnlAllocation.Visible = (roleID == 1 || roleID == 2);

        // Candidates & Interviews: Admin, HR Manager, HR Recruiter
        pnlCandidates.Visible = (roleID == 1 || roleID == 2 || roleID == 3);
        pnlInterviews.Visible = (roleID == 1 || roleID == 2 || roleID == 3 || roleID == 4);

        // Offers: Admin, HR Manager, HR Recruiter
        pnlOffers.Visible = (roleID == 1 || roleID == 2 || roleID == 3);

        // Admin panel: Admin only
        pnlAdmin.Visible = (roleID == 1);
    }
}
