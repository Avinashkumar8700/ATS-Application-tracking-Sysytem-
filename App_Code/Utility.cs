using System;
using System.Security.Cryptography;
using System.Text;
using System.IO;
using System.Configuration;
using System.Web;

namespace ATS.App_Code
{
    public static class Utility
    {
        // SHA-256 hash for passwords
        public static string HashPassword(string password)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder sb = new StringBuilder();
                foreach (byte b in bytes)
                    sb.Append(b.ToString("x2"));
                return sb.ToString();
            }
        }

        // Generate unique offer letter number
        public static string GenerateOfferLetterNo()
        {
            return "OL-" + DateTime.Now.Year + "-" + DateTime.Now.ToString("MMdd") + "-" + new Random().Next(1000, 9999);
        }

        // Get safe filename
        public static string GetSafeFilename(string filename)
        {
            string ext = Path.GetExtension(filename);
            string name = Path.GetFileNameWithoutExtension(filename);
            name = System.Text.RegularExpressions.Regex.Replace(name, @"[^a-zA-Z0-9_\-]", "_");
            return name + "_" + DateTime.Now.Ticks + ext;
        }

        // Save file to server
        public static string SaveFile(HttpPostedFile file, string folderKey)
        {
            string basePath = HttpContext.Current.Server.MapPath(ConfigurationManager.AppSettings[folderKey] ?? "~/Uploads/");
            if (!Directory.Exists(basePath)) Directory.CreateDirectory(basePath);
            string safeFilename = GetSafeFilename(file.FileName);
            string fullPath = Path.Combine(basePath, safeFilename);
            file.SaveAs(fullPath);
            return safeFilename;
        }

        // Format currency in INR
        public static string FormatCurrency(object value)
        {
            if (value == null || value == DBNull.Value) return "N/A";
            decimal d = Convert.ToDecimal(value);
            return "₹" + d.ToString("N0");
        }

        // Format date
        public static string FormatDate(object value)
        {
            if (value == null || value == DBNull.Value) return "-";
            DateTime dt = Convert.ToDateTime(value);
            return dt.ToString("dd MMM yyyy");
        }

        // Format datetime
        public static string FormatDateTime(object value)
        {
            if (value == null || value == DBNull.Value) return "-";
            DateTime dt = Convert.ToDateTime(value);
            return dt.ToString("dd MMM yyyy hh:mm tt");
        }

        // Status badge HTML
        public static string GetStatusBadge(string status)
        {
            string cls = "secondary";
            string statusLower = status != null ? status.ToLower() : "";
            switch (statusLower)
            {
                case "pending":     cls = "warning";  break;
                case "approved":    cls = "success";  break;
                case "active":      cls = "primary";  break;
                case "rejected":    cls = "danger";   break;
                case "completed":   cls = "success";  break;
                case "scheduled":   cls = "info";     break;
                case "pass":        cls = "success";  break;
                case "fail":        cls = "danger";   break;
                case "hold":        cls = "warning";  break;
                case "selected":    cls = "success";  break;
                case "hired":       cls = "success";  break;
                case "sent":        cls = "info";     break;
                case "accepted":    cls = "success";  break;
                case "verified":    cls = "success";  break;
                case "high":        cls = "danger";   break;
                case "critical":    cls = "dark";     break;
                case "medium":      cls = "warning";  break;
                case "low":         cls = "secondary";break;
            }
            return string.Format("<span class='badge bg-{0}'>{1}</span>", cls, status);

        }
    }
}
