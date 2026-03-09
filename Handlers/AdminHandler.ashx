<%@ WebHandler Language="C#" Class="AdminHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class AdminHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";
        try
        {
            switch (action)
            {
                case "listUsers":    HandleListUsers(context);    break;
                case "saveUser":     HandleSaveUser(context);     break;
                case "toggleUser":   HandleToggleUser(context);   break;
                case "listDepts":    HandleListDepts(context);    break;
                case "saveDept":     HandleSaveDept(context);     break;
                case "deleteDept":   HandleDeleteDept(context);   break;
                default:
                    context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "Unknown action." }));
                    break;
            }
        }
        catch (Exception ex)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = ex.Message }));
        }
    }

    private void HandleListUsers(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            @"SELECT u.UserID, u.FullName, u.Username, u.Email, u.Phone, u.IsActive,
                     r.RoleName, d.DepartmentName, u.LastLogin
              FROM Users u
              INNER JOIN Roles r ON u.RoleID = r.RoleID
              LEFT JOIN Departments d ON u.DepartmentID = d.DepartmentID
              ORDER BY u.FullName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                UserID         = r["UserID"],
                FullName       = r["FullName"],
                Username       = r["Username"],
                Email          = r["Email"],
                Phone          = r["Phone"],
                IsActive       = r["IsActive"],
                RoleName       = r["RoleName"],
                DepartmentName = r["DepartmentName"],
                LastLogin      = r["LastLogin"]
            });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, users = list }));
    }

    private void HandleSaveUser(HttpContext context)
    {
        string body  = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);
        int userId   = (int)data.UserID;

        if (userId == 0)
        {
            string pwdHash = Utility.HashPassword((string)data.Password);
            DbHelper.ExecuteQueryScalar(
                @"INSERT INTO Users (FullName, Email, Username, PasswordHash, RoleID, DepartmentID, Phone)
                  VALUES (@fn, @em, @un, @ph, @rid, @did, @ph2)",
                DbHelper.Param("@fn",  (string)data.FullName),
                DbHelper.Param("@em",  (string)data.Email),
                DbHelper.Param("@un",  (string)data.Username),
                DbHelper.Param("@ph",  pwdHash),
                DbHelper.Param("@rid", (int)data.RoleID),
                DbHelper.Param("@did", data.DepartmentID != null ? (object)(int)data.DepartmentID : DBNull.Value),
                DbHelper.Param("@ph2", (string)(data.Phone ?? "")));
        }
        else
        {
            string pwdClause = "";
            if (!string.IsNullOrEmpty((string)data.Password))
                pwdClause = ", PasswordHash='" + Utility.HashPassword((string)data.Password) + "'";

            DbHelper.ExecuteQueryScalar(
                "UPDATE Users SET FullName=@fn, Email=@em, RoleID=@rid, DepartmentID=@did, Phone=@ph" + pwdClause + " WHERE UserID=@uid",
                DbHelper.Param("@fn",  (string)data.FullName),
                DbHelper.Param("@em",  (string)data.Email),
                DbHelper.Param("@rid", (int)data.RoleID),
                DbHelper.Param("@did", data.DepartmentID != null ? (object)(int)data.DepartmentID : DBNull.Value),
                DbHelper.Param("@ph",  (string)(data.Phone ?? "")),
                DbHelper.Param("@uid", userId));
        }
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleToggleUser(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        DbHelper.ExecuteQueryScalar("UPDATE Users SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE UserID=@id",
            DbHelper.Param("@id", id));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleListDepts(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT * FROM Departments WHERE IsActive=1 ORDER BY DepartmentName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new { DepartmentID = r["DepartmentID"], DepartmentName = r["DepartmentName"], DepartmentCode = r["DepartmentCode"], HeadOfDept = r["HeadOfDept"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, departments = list }));
    }

    private void HandleSaveDept(HttpContext context)
    {
        string body  = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);
        int deptId   = (int)data.DepartmentID;
        if (deptId == 0)
            DbHelper.ExecuteQueryScalar(
                "INSERT INTO Departments (DepartmentName, DepartmentCode, HeadOfDept) VALUES (@n, @c, @h)",
                DbHelper.Param("@n", (string)data.DepartmentName), DbHelper.Param("@c", (string)data.DepartmentCode), DbHelper.Param("@h", (string)(data.HeadOfDept ?? "")));
        else
            DbHelper.ExecuteQueryScalar(
                "UPDATE Departments SET DepartmentName=@n, DepartmentCode=@c, HeadOfDept=@h WHERE DepartmentID=@id",
                DbHelper.Param("@n", (string)data.DepartmentName), DbHelper.Param("@c", (string)data.DepartmentCode), DbHelper.Param("@h", (string)(data.HeadOfDept ?? "")), DbHelper.Param("@id", deptId));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleDeleteDept(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        DbHelper.ExecuteQueryScalar("UPDATE Departments SET IsActive=0 WHERE DepartmentID=@id", DbHelper.Param("@id", id));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    public bool IsReusable { get { return false; } }
}

