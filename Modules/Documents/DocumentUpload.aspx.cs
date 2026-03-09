using System;
using ATS.App_Code;
public partial class Modules_Documents_DocumentUpload : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e) { SessionHelper.RequireLogin(this); }
}
