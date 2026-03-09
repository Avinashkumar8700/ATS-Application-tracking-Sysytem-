<%@ WebHandler Language="C#" Class="DashboardHandler" %>

using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using Newtonsoft.Json;
using ATS.App_Code;

public class DashboardHandler : IHttpHandler, IRequiresSessionState
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "application/json";
        string action = context.Request.QueryString["action"] ?? "";

        try
        {
            if (action == "stats")
            {
                DataTable dt = DbHelper.ExecuteDataTable("sp_GetDashboardStats",
                    DbHelper.Param("@UserID", SessionHelper.UserID),
                    DbHelper.Param("@RoleID", SessionHelper.RoleID));

                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    var stats = new
                    {
                        OpenPositions     = r["OpenPositions"],
                        PendingApprovals  = r["PendingApprovals"],
                        TotalCandidates   = r["TotalCandidates"],
                        ActiveCandidates  = r["ActiveCandidates"],
                        InterviewsToday   = r["InterviewsToday"],
                        ScheduledInterviews = r["ScheduledInterviews"],
                        OffersPending     = r["OffersPending"],
                        OffersAccepted    = r["OffersAccepted"],
                        TotalHired        = r["TotalHired"]
                    };
                    context.Response.Write(JsonConvert.SerializeObject(new { success = true, stats }));
                }
                else
                {
                    context.Response.Write(JsonConvert.SerializeObject(new { success = false }));
                }
            }
        }
        catch (Exception ex)
        {
            context.Response.Write(JsonConvert.SerializeObject(new { success = false, message = ex.Message }));
        }
    }

    public bool IsReusable { get { return false; } }
}

