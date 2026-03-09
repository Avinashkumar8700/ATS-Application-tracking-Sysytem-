<%@ WebHandler Language="C#" Class="DocumentHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using Newtonsoft.Json;
using ATS.App_Code;

public class DocumentHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";
        try
        {
            switch (action)
            {
                case "list":   HandleList(context);   break;
                case "upload": HandleUpload(context); break;
                case "verify": HandleVerify(context); break;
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
        int candId = Convert.ToInt32(context.Request.QueryString["candidateId"] ?? "0");
        DataTable dt = DbHelper.ExecuteQueryDataTable(
            @"SELECT cd.DocumentID, cd.DocTypeID, dt.DocTypeName, cd.FileName,
                     cd.UploadedDate, cd.VerificationStatus, cd.VerificationRemarks
              FROM CandidateDocuments cd
              INNER JOIN DocumentTypes dt ON cd.DocTypeID = dt.DocTypeID
              WHERE cd.CandidateID=@cid AND cd.IsActive=1",
            DbHelper.Param("@cid", candId));
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                DocumentID         = r["DocumentID"],
                DocTypeID          = r["DocTypeID"],
                DocTypeName        = r["DocTypeName"],
                FileName           = r["FileName"],
                UploadedDate       = r["UploadedDate"],
                VerificationStatus = r["VerificationStatus"],
                VerificationRemarks= r["VerificationRemarks"]
            });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, documents = list }));
    }

    private void HandleUpload(HttpContext context)
    {
        int candId    = Convert.ToInt32(context.Request.Form["CandidateID"] ?? "0");
        int docTypeId = Convert.ToInt32(context.Request.Form["DocTypeID"]   ?? "0");

        if (context.Request.Files.Count == 0)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = "No file uploaded." }));
            return;
        }

        HttpPostedFile file = context.Request.Files[0];
        long fileSize = file.ContentLength;
        string savedName = Utility.SaveFile(file, "DocumentPath");

        string filePath = System.Configuration.ConfigurationManager.AppSettings["DocumentPath"] + savedName;

        DbHelper.ExecuteQueryScalar(
            @"INSERT INTO CandidateDocuments (CandidateID, DocTypeID, FileName, FilePath, FileSize)
              VALUES (@cid, @dtid, @fn, @fp, @fs)",
            DbHelper.Param("@cid",  candId),
            DbHelper.Param("@dtid", docTypeId),
            DbHelper.Param("@fn",   savedName),
            DbHelper.Param("@fp",   filePath),
            DbHelper.Param("@fs",   fileSize));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    private void HandleVerify(HttpContext context)
    {
        int docId  = Convert.ToInt32(context.Request.QueryString["docId"]  ?? "0");
        string status = context.Request.QueryString["status"] ?? "Verified";
        DbHelper.ExecuteQueryScalar(
            "UPDATE CandidateDocuments SET VerificationStatus=@s, VerifiedByID=@uid, VerificationDate=GETDATE() WHERE DocumentID=@id",
            DbHelper.Param("@s",   status),
            DbHelper.Param("@uid", SessionHelper.UserID),
            DbHelper.Param("@id",  docId));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    public bool IsReusable { get { return false; } }
}

