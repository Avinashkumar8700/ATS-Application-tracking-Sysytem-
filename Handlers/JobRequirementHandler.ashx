<%@ WebHandler Language="C#" Class="JobRequirementHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class JobRequirementHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";

        try
        {
            switch (action)
            {
                case "list":     HandleList(context);       break;
                case "get":      HandleGet(context);        break;
                case "save":     HandleSave(context);       break;
                case "approve":  HandleApprove(context);    break;
                case "departments": HandleDepartments(context); break;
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
        string status = context.Request.QueryString["status"];
        DataTable dt = DbHelper.ExecuteDataTable("sp_GetAllJobRequirements",
            DbHelper.Param("@Status", string.IsNullOrEmpty(status) ? (object)DBNull.Value : status),
            DbHelper.Param("@DepartmentID", DBNull.Value));

        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow row in dt.Rows)
        {
            list.Add(new {
                JobReqID       = row["JobReqID"],
                JobTitle       = row["JobTitle"],
                DepartmentName = row["DepartmentName"],
                DepartmentID   = row["JobReqID"], // placeholder, adjust if needed
                NumPositions   = row["NumPositions"],
                MinExperience  = row["MinExperience"],
                SalaryRangeMin = row["SalaryRangeMin"],
                SalaryRangeMax = row["SalaryRangeMax"],
                JobDescription = row["JobDescription"],
                RequestedBy    = row["RequestedBy"],
                RequestDate    = row["RequestDate"],
                Status         = row["Status"],
                ApprovedBy     = row["ApprovedBy"],
                ApprovalDate   = row["ApprovalDate"],
                ApprovalRemarks = row["ApprovalRemarks"],
                CandidateCount = row["CandidateCount"]
            });
        }
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, requirements = list }));
    }

    private void HandleGet(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            "SELECT * FROM JobRequirements WHERE JobReqID = @id",
            DbHelper.Param("@id", id));

        if (dt.Rows.Count > 0)
        {
            DataRow r = dt.Rows[0];
            context.Response.Write(JsonConvert.SerializeObject(new { success = true, requirement = new {
                JobReqID       = r["JobReqID"],
                JobTitle       = r["JobTitle"],
                DepartmentID   = r["DepartmentID"],
                NumPositions   = r["NumPositions"],
                MinExperience  = r["MinExperience"],
                SalaryRangeMin = r["SalaryRangeMin"],
                SalaryRangeMax = r["SalaryRangeMax"],
                JobDescription = r["JobDescription"],
                Status         = r["Status"]
            }}));
        }
        else
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "Not found." }));
        }
    }

    private void HandleSave(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        object newId = DbHelper.ExecuteScalar("sp_SaveJobRequirement",
            DbHelper.Param("@JobReqID",       (int)data.JobReqID),
            DbHelper.Param("@JobTitle",       (string)data.JobTitle),
            DbHelper.Param("@DepartmentID",   (int)data.DepartmentID),
            DbHelper.Param("@NumPositions",   (int)data.NumPositions),
            DbHelper.Param("@MinExperience",  (int)data.MinExperience),
            DbHelper.Param("@SalaryRangeMin", (decimal)data.SalaryRangeMin),
            DbHelper.Param("@SalaryRangeMax", (decimal)data.SalaryRangeMax),
            DbHelper.Param("@JobDescription", (string)data.JobDescription),
            DbHelper.Param("@RequestedByID",  SessionHelper.UserID));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, newId }));
    }

    private void HandleApprove(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        DbHelper.ExecuteNonQuery("sp_ApproveRejectJobRequirement",
            DbHelper.Param("@JobReqID",      (int)data.JobReqID),
            DbHelper.Param("@Status",        (string)data.Status),
            DbHelper.Param("@ApprovedByID",  SessionHelper.UserID),
            DbHelper.Param("@Remarks",       (string)data.Remarks ?? ""));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleDepartments(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT DepartmentID, DepartmentName FROM Departments WHERE IsActive=1 ORDER BY DepartmentName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow row in dt.Rows)
            list.Add(new { DepartmentID = row["DepartmentID"], DepartmentName = row["DepartmentName"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, departments = list }));
    }

    public bool IsReusable { get { return false; } }
}

