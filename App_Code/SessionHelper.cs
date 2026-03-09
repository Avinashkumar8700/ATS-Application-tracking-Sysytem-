using System;
using System.Web;
using System.Web.UI;

namespace ATS.App_Code
{
    public static class SessionHelper
    {
        public static int UserID
        {
            get { return HttpContext.Current.Session["UserID"] != null ? (int)HttpContext.Current.Session["UserID"] : 0; }
            set { HttpContext.Current.Session["UserID"] = value; }
        }

        public static string FullName
        {
            get { return HttpContext.Current.Session["FullName"] != null ? HttpContext.Current.Session["FullName"].ToString() : ""; }
            set { HttpContext.Current.Session["FullName"] = value; }
        }

        public static string Username
        {
            get { return HttpContext.Current.Session["Username"] != null ? HttpContext.Current.Session["Username"].ToString() : ""; }
            set { HttpContext.Current.Session["Username"] = value; }
        }

        public static string Email
        {
            get { return HttpContext.Current.Session["Email"] != null ? HttpContext.Current.Session["Email"].ToString() : ""; }
            set { HttpContext.Current.Session["Email"] = value; }
        }

        public static int RoleID
        {
            get { return HttpContext.Current.Session["RoleID"] != null ? (int)HttpContext.Current.Session["RoleID"] : 0; }
            set { HttpContext.Current.Session["RoleID"] = value; }
        }

        public static string RoleName
        {
            get { return HttpContext.Current.Session["RoleName"] != null ? HttpContext.Current.Session["RoleName"].ToString() : ""; }
            set { HttpContext.Current.Session["RoleName"] = value; }
        }

        public static int DepartmentID
        {
            get { return HttpContext.Current.Session["DepartmentID"] != null ? (int)HttpContext.Current.Session["DepartmentID"] : 0; }
            set { HttpContext.Current.Session["DepartmentID"] = value; }
        }

        public static string DepartmentName
        {
            get { return HttpContext.Current.Session["DepartmentName"] != null ? HttpContext.Current.Session["DepartmentName"].ToString() : ""; }
            set { HttpContext.Current.Session["DepartmentName"] = value; }
        }

        public static bool IsLoggedIn { get { return UserID > 0; } }

        public static bool IsAdmin { get { return RoleID == 1; } }
        public static bool IsHRManager { get { return RoleID == 2; } }
        public static bool IsRecruiter { get { return RoleID == 3; } }
        public static bool IsInterviewer { get { return RoleID == 4; } }
        public static bool IsDeptHead { get { return RoleID == 5; } }


        public static void Clear()
        {
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }

        public static void RequireLogin(Page page)
        {
            if (!IsLoggedIn)
                HttpContext.Current.Response.Redirect("~/Login.aspx", true);
        }

        public static void RequireRole(Page page, params int[] allowedRoleIDs)
        {
            RequireLogin(page);
            bool allowed = false;
            foreach (int r in allowedRoleIDs)
                if (r == RoleID) { allowed = true; break; }
            if (!allowed)
                HttpContext.Current.Response.Redirect("~/Dashboard.aspx", true);
        }
    }
}

