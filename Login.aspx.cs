using System;
using System.Data;
using System.Web;
using System.Web.Security;
using ATS.App_Code;

public partial class Login : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // If already logged in, redirect to dashboard
        if (SessionHelper.IsLoggedIn)
            Response.Redirect("~/Dashboard.aspx", true);
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        string username = txtUsername.Text.Trim();
        string password = txtPassword.Text.Trim();

        if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
        {
            hfError.Value = "Please enter both username and password.";
            return;
        }

        string passwordHash = Utility.HashPassword(password);

        DataTable dt = DbHelper.ExecuteDataTable("sp_Login",
            DbHelper.Param("@Username", username),
            DbHelper.Param("@PasswordHash", passwordHash));

        if (dt.Rows.Count > 0)
        {
            DataRow row = dt.Rows[0];
            SessionHelper.UserID       = Convert.ToInt32(row["UserID"]);
            SessionHelper.FullName     = row["FullName"].ToString();
            SessionHelper.Username     = row["Username"].ToString();
            SessionHelper.Email        = row["Email"].ToString();
            SessionHelper.RoleID       = Convert.ToInt32(row["RoleID"]);
            SessionHelper.RoleName     = row["RoleName"].ToString();
            SessionHelper.DepartmentID = row["DepartmentID"] == DBNull.Value ? 0 : Convert.ToInt32(row["DepartmentID"]);
            SessionHelper.DepartmentName = row["DepartmentName"] != DBNull.Value ? row["DepartmentName"].ToString() : "";

            Response.Redirect("~/Dashboard.aspx", true);
        }
        else
        {
            hfError.Value = "Invalid username or password. Please try again.";
        }
    }
}
