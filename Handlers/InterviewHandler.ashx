<%@ WebHandler Language="C#" Class="InterviewHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class InterviewHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";
        try
        {
            switch (action)
            {
                case "list":        HandleList(context);       break;
                case "save":        HandleSave(context);       break;
                case "result":      HandleResult(context);     break;
                case "roundtypes":  HandleRoundTypes(context); break;
                case "interviewers":HandleInterviewers(context); break;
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
        string candidateId = context.Request.QueryString["candidateId"];
        DataTable dt = DbHelper.ExecuteDataTable("sp_GetInterviews",
            DbHelper.Param("@CandidateID",   string.IsNullOrEmpty(candidateId) ? (object)DBNull.Value : int.Parse(candidateId)),
            DbHelper.Param("@InterviewerID", DBNull.Value),
            DbHelper.Param("@Status",        DBNull.Value));

        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                InterviewID    = r["InterviewID"],
                CandidateID    = r["CandidateID"],
                CandidateName  = r["CandidateName"],
                Email          = r["Email"],
                JobTitle       = r["JobTitle"],
                DepartmentName = r["DepartmentName"],
                RoundName      = r["RoundName"],
                RoundOrder     = r["RoundOrder"],
                InterviewerName = r["InterviewerName"],
                InterviewDate  = r["InterviewDate"],
                InterviewMode  = r["InterviewMode"],
                MeetingLink    = r["MeetingLink"],
                Venue          = r["Venue"],
                Status         = r["Status"],
                Result         = r["Result"],
                Feedback       = r["Feedback"],
                Rating         = r["Rating"]
            });

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, interviews = list }));
    }

    private void HandleSave(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        object newId = DbHelper.ExecuteScalar("sp_SaveInterview",
            DbHelper.Param("@InterviewID",   (int)data.InterviewID),
            DbHelper.Param("@CandidateID",   (int)data.CandidateID),
            DbHelper.Param("@RoundTypeID",   (int)data.RoundTypeID),
            DbHelper.Param("@InterviewerID", (int)data.InterviewerID),
            DbHelper.Param("@ScheduledByID", SessionHelper.UserID),
            DbHelper.Param("@InterviewDate", DateTime.Parse((string)data.InterviewDate)),
            DbHelper.Param("@InterviewMode", (string)data.InterviewMode),
            DbHelper.Param("@MeetingLink",   (string)(data.MeetingLink ?? "")),
            DbHelper.Param("@Venue",         (string)(data.Venue ?? "")));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, newId }));
    }

    private void HandleResult(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        DbHelper.ExecuteNonQuery("sp_UpdateInterviewResult",
            DbHelper.Param("@InterviewID", (int)data.InterviewID),
            DbHelper.Param("@Result",      (string)data.Result),
            DbHelper.Param("@Feedback",    (string)(data.Feedback ?? "")),
            DbHelper.Param("@Rating",      (int)data.Rating),
            DbHelper.Param("@UpdatedByID", SessionHelper.UserID));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleRoundTypes(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT RoundTypeID, RoundName, RoundOrder FROM InterviewRoundTypes WHERE IsActive=1 ORDER BY RoundOrder");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new { RoundTypeID = r["RoundTypeID"], RoundName = r["RoundName"], RoundOrder = r["RoundOrder"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, roundTypes = list }));
    }

    private void HandleInterviewers(HttpContext context)
    {
        DataTable dt = DbHelper.ExecuteQueryDataTable("SELECT UserID, FullName FROM Users WHERE RoleID IN (2,3,4) AND IsActive=1 ORDER BY FullName");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new { UserID = r["UserID"], FullName = r["FullName"] });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, interviewers = list }));
    }

    public bool IsReusable { get { return false; } }
}

