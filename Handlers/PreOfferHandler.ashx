<%@ WebHandler Language="C#" Class="PreOfferHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.IO;
using Newtonsoft.Json;
using ATS.App_Code;

public class PreOfferHandler : IHttpHandler, IRequiresSessionState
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
                case "save":   HandleSave(context);   break;
                case "status": HandleStatus(context); break;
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
            @"SELECT po.PreOfferID, c.FullName AS CandidateName, c.Email, po.FinalSalary,
                     po.JoiningDate, po.ReportingMgr, po.JobTitle, po.Department,
                     po.WorkLocation, po.AdditionalBenefits, po.CandidateStatus, po.PreparedDate
              FROM PreOffers po
              INNER JOIN Candidates c ON po.CandidateID = c.CandidateID
              WHERE po.IsActive = 1 ORDER BY po.PreparedDate DESC");
        var list = new System.Collections.Generic.List<object>();
        foreach (DataRow r in dt.Rows)
            list.Add(new {
                PreOfferID       = r["PreOfferID"],
                CandidateName    = r["CandidateName"],
                Email            = r["Email"],
                FinalSalary      = r["FinalSalary"],
                JoiningDate      = r["JoiningDate"],
                ReportingMgr     = r["ReportingMgr"],
                JobTitle         = r["JobTitle"],
                Department       = r["Department"],
                WorkLocation     = r["WorkLocation"],
                AdditionalBenefits = r["AdditionalBenefits"],
                CandidateStatus  = r["CandidateStatus"],
                PreparedDate     = r["PreparedDate"]
            });
        context.Response.Write(JsonConvert.SerializeObject(new { success = true, preoffers = list }));
    }

    private void HandleSave(HttpContext context)
    {
        string body = new StreamReader(context.Request.InputStream).ReadToEnd();
        dynamic data = JsonConvert.DeserializeObject(body);

        object newId = DbHelper.ExecuteScalar("sp_SavePreOffer",
            DbHelper.Param("@PreOfferID",        (int)data.PreOfferID),
            DbHelper.Param("@CandidateID",       (int)data.CandidateID),
            DbHelper.Param("@JobReqID",          (int)data.JobReqID),
            DbHelper.Param("@PreparedByID",      SessionHelper.UserID),
            DbHelper.Param("@FinalSalary",       (decimal)data.FinalSalary),
            DbHelper.Param("@JoiningDate",       DateTime.Parse((string)data.JoiningDate)),
            DbHelper.Param("@ReportingMgr",      (string)(data.ReportingMgr ?? "")),
            DbHelper.Param("@JobTitle",          (string)(data.JobTitle ?? "")),
            DbHelper.Param("@Department",        (string)(data.Department ?? "")),
            DbHelper.Param("@WorkLocation",      (string)(data.WorkLocation ?? "")),
            DbHelper.Param("@AdditionalBenefits",(string)(data.AdditionalBenefits ?? "")));

        context.Response.Write(JsonConvert.SerializeObject(new { success = true, newId }));
    }

    private void HandleStatus(HttpContext context)
    {
        int id = Convert.ToInt32(context.Request.QueryString["id"] ?? "0");
        string status = context.Request.QueryString["status"] ?? "";
        DbHelper.ExecuteQueryScalar("UPDATE PreOffers SET CandidateStatus=@s WHERE PreOfferID=@id",
            DbHelper.Param("@s", status), DbHelper.Param("@id", id));
        context.Response.Write(JsonConvert.SerializeObject(new { success = true }));
    }

    public bool IsReusable { get { return false; } }
}

