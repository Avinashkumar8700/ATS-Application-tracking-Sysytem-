<%@ WebHandler Language="C#" Class="AllocationHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class AllocationHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";
        try
        {
            switch (action)
            {
                case "list":       HandleList(context);        break;
                case "save":       HandleSave(context);        break;
                case "recruiters": HandleRecruiters(context);  break;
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

    private void HandleList(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteDataTable("sp_GetApprovedRequirementsForAllocation");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                JobReqID       = r["JobReqID"],
                JobTitle       = r["JobTitle"],
                DepartmentName = r["DepartmentName"],
                NumPositions   = r["NumPositions"],
                RequestDate    = r["RequestDate"],
                AllocationID   = r["AllocationID"],
                RecruiterID    = r["RecruiterID"],
                RecruiterName  = r["RecruiterName"],
                Priority       = r["Priority"],
                DueDate        = r["DueDate"],
                AllocStatus    = r["AllocStatus"],
                CandidateCount = r["CandidateCount"]
            });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, requirements = list }));
    }

    private void HandleSave(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        object newId = DbHelper.ExecuteScalar("sp_SaveAllocation",
            DbHelper.Param("@AllocationID",  (int)data.AllocationID),
            DbHelper.Param("@JobReqID",      (int)data.JobReqID),
            DbHelper.Param("@RecruiterID",   (int)data.RecruiterID),
            DbHelper.Param("@AllocatedByID", SessionHelper.UserID),
            DbHelper.Param("@NumPositions",  (int)data.NumPositions),
            DbHelper.Param("@Priority",      (string)data.Priority),
            DbHelper.Param("@DueDate",       DateTime.Parse((string)data.DueDate)),
            DbHelper.Param("@Notes",         (string)data.Notes ?? ""));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, newId }));
    }

    private void HandleRecruiters(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            "SELECT UserID, FullName FROM Users WHERE RoleID=3 AND IsActive=1 ORDER BY FullName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new { UserID = r["UserID"], FullName = r["FullName"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, recruiters = list }));
    }

    public bool IsReusable { get { return false; } }
}

