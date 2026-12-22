using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Net;
public class ApiResult
{
    public int Status;      // HTTP status, 0 if no response
    public string Body;
    public string Error;    // network / timeout / exception text
}

public static class ApiClient
{
    private static readonly HttpClient Http = new HttpClient
    {
        Timeout = TimeSpan.FromMinutes(PushConfig.HttpTimeoutMinutes)
    };

    public static ApiResult Get(string url, string token)
    {
        return Task.Run(() => SendAsync(HttpMethod.Get, url, null, token)).GetAwaiter().GetResult();
    }

    public static ApiResult Post(string url, string json, string token)
    {
        return Task.Run(() => SendAsync(HttpMethod.Post, url, json, token)).GetAwaiter().GetResult();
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
                    error = "Token response has no access_token: " + r.Body;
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
