<%@ WebHandler Language="C#" Class="CandidateHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class CandidateHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";

        try
        {
            switch (action)
            {
                case "list":          HandleList(context);         break;
                case "get":           HandleGet(context);          break;
                case "save":          HandleSave(context);         break;
                case "delete":        HandleDelete(context);       break;
                case "status":        HandleStatus(context);       break;
                case "sources":       HandleSources(context);      break;
                case "uploadresume":  HandleUploadResume(context); break;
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
        string jobReqId   = context.Request.QueryString["jobReqId"];
        string status     = context.Request.QueryString["status"];
        string recruiterId = context.Request.QueryString["recruiterId"];

        DataTable dt = DbHelper.ExecuteDataTable("sp_GetCandidates",
            DbHelper.Param("@JobReqID",    string.IsNullOrEmpty(jobReqId)    ? (object)DBNull.Value : int.Parse(jobReqId)),
            DbHelper.Param("@Status",      string.IsNullOrEmpty(status)      ? (object)DBNull.Value : status),
            DbHelper.Param("@RecruiterID", string.IsNullOrEmpty(recruiterId) ? (object)DBNull.Value : int.Parse(recruiterId)));

        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                CandidateID     = r["CandidateID"],
                FullName        = r["FullName"],
                Email           = r["Email"],
                Phone           = r["Phone"],
                Skills          = r["Skills"],
                ExperienceYears = r["ExperienceYears"],
                CurrentCompany  = r["CurrentCompany"],
                ExpectedSalary  = r["ExpectedSalary"],
                Status          = r["Status"],
                Stage           = r["Stage"],
                AddedDate       = r["AddedDate"],
                ResumeFileName  = r["ResumeFileName"],
                JobTitle        = r["JobTitle"],
                DepartmentName  = r["DepartmentName"],
                SourceName      = r["SourceName"],
                AddedBy         = r["AddedBy"]
            });

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, candidates = list }));
    }

    private void HandleGet(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT * FROM Candidates WHERE CandidateID = @id", DbHelper.Param("@id", id));
        if (dt.Rows.Count > 0)
        {
            DataRow r = dt.Rows[0];
            context.Response.Write(JsonConvert.SerializeObject(new { success = true, candidate = new {
                CandidateID     = r["CandidateID"],
                JobReqID        = r["JobReqID"],
                FullName        = r["FullName"],
                Email           = r["Email"],
                Phone           = r["Phone"],
                Skills          = r["Skills"],
                ExperienceYears = r["ExperienceYears"],
                CurrentCompany  = r["CurrentCompany"],
                CurrentSalary   = r["CurrentSalary"],
                ExpectedSalary  = r["ExpectedSalary"],
                Education       = r["Education"],
                SourceID        = r["SourceID"],
                Status          = r["Status"],
                Stage           = r["Stage"]
            }}));
        }
        else
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "Not found." }));
        }
    }

    private void HandleSave(HttpContext context)
    {
        // Handle multipart form data for file upload
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        string resumeFileName = data.ResumeFileName != null ? (string)data.ResumeFileName : null;
        string resumeFilePath = resumeFileName != null ? "~/Uploads/Resumes/" + resumeFileName : null;

        object newId = DbHelper.ExecuteScalar("sp_SaveCandidate",
            DbHelper.Param("@CandidateID",    (int)data.CandidateID),
            DbHelper.Param("@JobReqID",       (int)data.JobReqID),
            DbHelper.Param("@AllocationID",   DBNull.Value),
            DbHelper.Param("@AddedByID",      SessionHelper.UserID),
            DbHelper.Param("@SourceID",       data.SourceID != null ? (object)(int)data.SourceID : DBNull.Value),
            DbHelper.Param("@FullName",       (string)data.FullName),
            DbHelper.Param("@Email",          (string)data.Email),
            DbHelper.Param("@Phone",          (string)data.Phone ?? ""),
            DbHelper.Param("@Skills",         (string)data.Skills ?? ""),
            DbHelper.Param("@ExperienceYears",(decimal)data.ExperienceYears),
            DbHelper.Param("@CurrentCompany", (string)data.CurrentCompany ?? ""),
            DbHelper.Param("@CurrentSalary",  data.CurrentSalary != null ? (object)(decimal)data.CurrentSalary : DBNull.Value),
            DbHelper.Param("@ExpectedSalary", data.ExpectedSalary != null ? (object)(decimal)data.ExpectedSalary : DBNull.Value),
            DbHelper.Param("@Education",      (string)data.Education ?? ""),
            DbHelper.Param("@ResumeFileName", (object)resumeFileName ?? DBNull.Value),
            DbHelper.Param("@ResumeFilePath", (object)resumeFilePath ?? DBNull.Value));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, newId }));
    }

    private void HandleDelete(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        DbHelper.ExecuteQueryScalar("UPDATE Candidates SET IsActive=0 WHERE CandidateID=@id", DbHelper.Param("@id", id));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleStatus(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);
        DbHelper.ExecuteQueryScalar(
            "UPDATE Candidates SET Status=@status, Stage=@stage WHERE CandidateID=@id",
            DbHelper.Param("@status", (string)data.Status),
            DbHelper.Param("@stage",  (string)data.Stage),
            DbHelper.Param("@id",     (int)data.CandidateID));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleUploadResume(HttpContext context)
    {
        if (context.Request.Files.Count == 0)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "No file uploaded." }));
            return;
        }
        HttpPostedFile file = context.Request.Files[0];
        if (file.ContentLength == 0)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "File is empty." }));
            return;
        }
        // Validate extension
        string ext = System.IO.Path.GetExtension(file.FileName).ToLower();
        if (ext != ".pdf" && ext != ".doc" && ext != ".docx")
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "Only PDF, DOC, DOCX files are allowed." }));
            return;
        }
        // Validate size (5 MB)
        if (file.ContentLength > 5 * 1024 * 1024)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "File size must be under 5 MB." }));
            return;
        }
        string savedName = Utility.SaveFile(file, "ResumePath");
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, fileName = savedName }));
    }

    private void HandleSources(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT SourceID, SourceName FROM CandidateSources WHERE IsActive=1 ORDER BY SourceName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new { SourceID = r["SourceID"], SourceName = r["SourceName"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, sources = list }));
    }

    public bool IsReusable { get { return false; } }
}

