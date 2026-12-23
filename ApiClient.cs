using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Tasks;
using System.Web.Script.Serialization;

public class ApiResult
{
    public int Status;      // HTTP status, 0 if no response
    public string Body;
    public string Error;    // network / timeout / exception text
}

/// <summary>Writes one row per API call. A logging failure never stops the push.</summary>
public static class ApiLog
{
    // set by the runner; safe because the app lock allows only one run at a time
    public static Guid RunId;
    public static string ServiceKey;
    public static int? BatchId;

    public static void Write(string method, string url, string request, ApiResult r, long durationMs)
    {
        try
        {
            string response = r.Body;

            // never store client_secret or access token
            if (url.EndsWith("/auth/token"))
            {
                request = "***";
                if (r.Status >= 200 && r.Status <= 299) response = "***";
            }

            using (var con = new SqlConnection(PushConfig.ConnString))
            using (var cmd = new SqlCommand(
                @"INSERT INTO dbo.tbl_InspPush_ApiLog
                    (RunId, ServiceKey, BatchId, Method, Url, DryRun, RequestJson, ResponseJson, HttpStatus, Error, DurationMs)
                  VALUES
                    (@RunId, @ServiceKey, @BatchId, @Method, @Url, @DryRun, @Request, @Response, @Status, @Error, @Duration)", con))
            {
                cmd.Parameters.AddWithValue("@RunId", RunId);
                cmd.Parameters.AddWithValue("@ServiceKey", (object)ServiceKey ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@BatchId", (object)BatchId ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Method", method);
                cmd.Parameters.AddWithValue("@Url", url);
                cmd.Parameters.AddWithValue("@DryRun", PushConfig.DryRun);
                cmd.Parameters.Add("@Request", SqlDbType.NVarChar, -1).Value = (object)request ?? DBNull.Value;
                cmd.Parameters.Add("@Response", SqlDbType.NVarChar, -1).Value = (object)response ?? DBNull.Value;
                cmd.Parameters.AddWithValue("@Status", r.Status == 0 ? (object)DBNull.Value : r.Status);
                cmd.Parameters.Add("@Error", SqlDbType.NVarChar, -1).Value = (object)r.Error ?? DBNull.Value;
                cmd.Parameters.AddWithValue("@Duration", (int)durationMs);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }
        catch (Exception ex)
        {
            Trace.TraceError("ApiLog failed: " + ex.Message);
        }
    }
}

public static class ApiClient
{
    private static readonly HttpClient Http = new HttpClient
    {
        Timeout = TimeSpan.FromMinutes(PushConfig.HttpTimeoutMinutes)
    };

    public static ApiResult Get(string url, string token)
    {
        return Call(HttpMethod.Get, url, null, token);
    }

    public static ApiResult Post(string url, string json, string token)
    {
        return Call(HttpMethod.Post, url, json, token);
    }

    private static ApiResult Call(HttpMethod method, string url, string json, string token)
    {
        var sw = Stopwatch.StartNew();
        ApiResult r = Task.Run(() => SendAsync(method, url, json, token)).GetAwaiter().GetResult();
        ApiLog.Write(method.Method, url, json, r, sw.ElapsedMilliseconds);
        return r;
    }

    // Runs on a thread-pool thread (Task.Run) so it cannot deadlock on the ASP.NET sync context.
    private static async Task<ApiResult> SendAsync(HttpMethod method, string url, string json, string token)
    {
        var res = new ApiResult();
        try
        {
            using (var req = new HttpRequestMessage(method, url))
            {
                if (json != null)
                    req.Content = new StringContent(json, Encoding.UTF8, "application/json");
                if (!string.IsNullOrEmpty(token))
                    req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);

                using (var resp = await Http.SendAsync(req).ConfigureAwait(false))
                {
                    res.Status = (int)resp.StatusCode;
                    res.Body = await resp.Content.ReadAsStringAsync().ConfigureAwait(false);
                }
            }
        }
        catch (TaskCanceledException)
        {
            res.Error = "Timeout: no response within " + PushConfig.HttpTimeoutMinutes + " minutes";
        }
        catch (Exception ex)
        {
            res.Error = ex.GetType().Name + ": " + ex.Message;
            if (ex.InnerException != null) res.Error += " | " + ex.InnerException.Message;
        }
        return res;
    }
}

public static class TokenManager
{
    private static readonly object Sync = new object();
    private static string _token;
    private static DateTime _expiresAt = DateTime.MinValue;

    /// <summary>Returns a valid bearer token. force=true gets a new one (use after a 401).</summary>
    public static string Get(bool force, out string error)
    {
        lock (Sync)
        {
            error = null;
            if (!force && !string.IsNullOrEmpty(_token) && DateTime.UtcNow < _expiresAt)
                return _token;

            string body = "{\"client_id\":\"" + Esc(PushConfig.ClientId) +
                          "\",\"client_secret\":\"" + Esc(PushConfig.ClientSecret) + "\"}";

            ApiResult r = ApiClient.Post(PushConfig.BaseUrl + "/auth/token", body, null);
            if (r.Error != null) { error = "Token request failed: " + r.Error; return null; }
            if (r.Status < 200 || r.Status > 299) { error = "Token request HTTP " + r.Status + ": " + r.Body; return null; }

            try
            {
                var js = new JavaScriptSerializer();
                var d = js.Deserialize<Dictionary<string, object>>(r.Body);
                object tok;
                if (!d.TryGetValue("access_token", out tok) || tok == null)
                {
                    error = "Token response has no access_token";
                    return null;
                }
                int expiresIn = 3600;
                object exp;
                if (d.TryGetValue("expires_in", out exp) && exp != null) int.TryParse(exp.ToString(), out expiresIn);
                if (expiresIn <= 0 || expiresIn > 3600) expiresIn = 3600;

                _token = tok.ToString();
                _expiresAt = DateTime.UtcNow.AddSeconds(expiresIn - 300);   // refresh 5 min early (55 min)
                return _token;
            }
            catch (Exception ex)
            {
                error = "Token parse failed: " + ex.Message;
                return null;
            }
        }
    }

    private static string Esc(string s)
    {
        return (s ?? "").Replace("\\", "\\\\").Replace("\"", "\\\"");
    }
}
