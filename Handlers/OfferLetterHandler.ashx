<%@ WebHandler Language="C#" Class="OfferLetterHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class OfferLetterHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";
        try
        {
            switch (action)
            {
                case "list":     HandleList(context);     break;
                case "generate": HandleGenerate(context); break;
                case "status":   HandleStatus(context);   break;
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
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            @"SELECT ol.OfferLetterID, ol.OfferLetterNo, c.FullName AS CandidateName, c.Email,
                     ol.JobTitle, d.DepartmentName, ol.FinalSalary, ol.JoiningDate,
                     ol.OfferDate, ol.ExpiryDate, ol.OfferStatus, ol.ReportingMgr, ol.WorkLocation
              FROM OfferLetters ol
              INNER JOIN Candidates c ON ol.CandidateID = c.CandidateID
              LEFT JOIN Departments d ON ol.DepartmentID = d.DepartmentID
              WHERE ol.IsActive = 1 ORDER BY ol.GeneratedDate DESC");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                OfferLetterID  = r["OfferLetterID"],
                OfferLetterNo  = r["OfferLetterNo"],
                CandidateName  = r["CandidateName"],
                Email          = r["Email"],
                JobTitle       = r["JobTitle"],
                DepartmentName = r["DepartmentName"],
                FinalSalary    = r["FinalSalary"],
                JoiningDate    = r["JoiningDate"],
                OfferDate      = r["OfferDate"],
                ExpiryDate     = r["ExpiryDate"],
                OfferStatus    = r["OfferStatus"],
                ReportingMgr   = r["ReportingMgr"],
                WorkLocation   = r["WorkLocation"]
            });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, offers = list }));
    }

    private void HandleGenerate(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);
        int preOfferId = (int)data.PreOfferID;
        string expiryDateStr = (string)(data.ExpiryDate ?? "");

        // Get pre-offer details
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            @"SELECT po.*, c.FullName, c.Email, je.DepartmentID
              FROM PreOffers po
              INNER JOIN Candidates c ON po.CandidateID = c.CandidateID
              INNER JOIN JobRequirements je ON po.JobReqID = je.JobReqID
              WHERE po.PreOfferID = @id", DbHelper.Param("@id", preOfferId));

        if (dt.Rows.Count == 0)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "Pre-offer not found." }));
            return;
        }

        DataRow r = dt.Rows[0];
        string offerNo = Utility.GenerateOfferLetterNo();

        DbHelper.ExecuteQueryScalar(
            @"INSERT INTO OfferLetters (CandidateID, PreOfferID, GeneratedByID, OfferLetterNo, OfferDate,
              ExpiryDate, FinalSalary, JoiningDate, JobTitle, DepartmentID, ReportingMgr, WorkLocation, OfferStatus)
              VALUES (@cid, @pid, @gbid, @no, GETDATE(), @exp, @sal, @jd, @jt, @did, @rm, @wl, 'Draft')",
            DbHelper.Param("@cid",  r["CandidateID"]),
            DbHelper.Param("@pid",  preOfferId),
            DbHelper.Param("@gbid", SessionHelper.UserID),
            DbHelper.Param("@no",   offerNo),
            DbHelper.Param("@exp",  string.IsNullOrEmpty(expiryDateStr) ? (object)DBNull.Value : DateTime.Parse(expiryDateStr)),
            DbHelper.Param("@sal",  r["FinalSalary"]),
            DbHelper.Param("@jd",   r["JoiningDate"]),
            DbHelper.Param("@jt",   r["JobTitle"]),
            DbHelper.Param("@did",  r["DepartmentID"]),
            DbHelper.Param("@rm",   r["ReportingMgr"]),
            DbHelper.Param("@wl",   r["WorkLocation"]));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, offerNo }));
    }

    private void HandleStatus(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        string status = context.Request.QueryString["status"] ?? "";
        DbHelper.ExecuteQueryScalar(
            "UPDATE OfferLetters SET OfferStatus=@s WHERE OfferLetterID=@id",
            DbHelper.Param("@s", status), DbHelper.Param("@id", id));
        if (status == "Accepted")
            DbHelper.ExecuteQueryScalar(
                "UPDATE Candidates SET Status='Hired', Stage='Hired' WHERE CandidateID=(SELECT CandidateID FROM OfferLetters WHERE OfferLetterID=@id)",
                DbHelper.Param("@id", id));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    public bool IsReusable { get { return false; } }
}

