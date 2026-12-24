using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Threading;
using System.Web.Script.Serialization;

/// <summary>
/// One run = lock -> load config -> recover interrupted -> health check -> token ->
/// for each service in order: Load once, then loop GetBatch -> POST -> SaveResponse.
/// </summary>
public class InspectionPushRunner
{
    private readonly Action<string> _log;
    private string _token;

    public InspectionPushRunner(Action<string> log)
    {
        _log = log ?? delegate { };
    }

    public void Run()
    {
        using (var con = new SqlConnection(PushConfig.ConnString))
        {
            con.Open();

            if (!TryGetLock(con))
            {
                _log("Another run is already in progress. Exiting.");
                return;
            }

            try
            {
                RunInner(con);
            }
            catch (Exception ex)
            {
                _log("FATAL: " + ex.Message);
            }
            finally
            {
                ReleaseLock(con);
            }
        }
    }

    private void RunInner(SqlConnection con)
    {
        // settings are read from the DB once per run
        PushConfig.Load(con);

        ApiLog.RunId = Guid.NewGuid();
        ApiLog.ServiceKey = null;
        ApiLog.BatchId = null;

        _log("Run started. DryRun=" + PushConfig.DryRun + " RunId=" + ApiLog.RunId);

        // 1. recover anything a crashed run left behind
        using (var cmd = Cmd(con, "dbo.usp_InspPush_RecoverInterrupted"))
            cmd.ExecuteNonQuery();

        // 2. health check
        ApiResult h = ApiClient.Get(PushConfig.BaseUrl + "/auth/health", null);
        if (h.Error != null || h.Status != 200 || !HealthOk(h.Body))
        {
            _log("Health check failed. Aborting. " + (h.Error ?? ("HTTP " + h.Status + " " + h.Body)));
            return;
        }
        _log("Health OK.");

        // 3. token (always new, so changed credentials apply at once)
        string err;
        _token = TokenManager.Get(true, out err);
        if (_token == null) { _log("Cannot get token. Aborting. " + err); return; }
        _log("Token OK.");

        // 4. services in order
        foreach (string svc in PushConfig.Services)
        {
            try
            {
                ProcessService(con, svc);
            }
            catch (Exception ex)
            {
                _log("[" + svc + "] ERROR: " + ex.Message + " - moving to next service.");
            }
        }

        _log("Run finished.");
    }

    private void ProcessService(SqlConnection con, string svc)
    {
        ApiLog.ServiceKey = svc;
        ApiLog.BatchId = null;

        _log("[" + svc + "] Loading records...");
        using (var cmd = Cmd(con, "dbo.usp_InspPush_Load"))
        {
            cmd.Parameters.AddWithValue("@ServiceKey", svc);
            using (var rd = cmd.ExecuteReader())
            {
                if (rd.Read())
                    _log("[" + svc + "] Newly loaded: " + rd.GetInt32(0) +
                         " | skipped (no caf_id / service code): " + rd.GetInt32(1) +
                         " | failed re-queued for retry: " + rd.GetInt32(2));
            }
        }

        int batches = 0, sent = 0, ok = 0, bad = 0;

        while (true)
        {
            // GetBatch
            int batchId; string json;
            using (var cmd = Cmd(con, "dbo.usp_InspPush_GetBatch"))
            {
                cmd.Parameters.AddWithValue("@ServiceKey", svc);
                cmd.Parameters.AddWithValue("@BatchSize", PushConfig.BatchSize);
                cmd.Parameters.AddWithValue("@DryRun", PushConfig.DryRun);
                using (var rd = cmd.ExecuteReader())
                {
                    rd.Read();
                    batchId = rd.GetInt32(0);
                    json = rd.IsDBNull(1) ? null : rd.GetString(1);
                }
            }
            if (batchId == 0) break;   // nothing pending

            ApiLog.BatchId = batchId;

            // POST (one refresh + retry on 401)
            string url = PushConfig.BaseUrl + "/external-inspection/push";
            ApiResult r = ApiClient.Post(url, json, _token);
            if (r.Error == null && r.Status == 401)
            {
                string terr;
                string t = TokenManager.Get(true, out terr);
                if (t != null) { _token = t; r = ApiClient.Post(url, json, _token); }
                else r.Error = "401 and token refresh failed: " + terr;
            }

            // SaveResponse
            int total, succ, fail; bool callFailed;
            using (var cmd = Cmd(con, "dbo.usp_InspPush_SaveResponse"))
            {
                cmd.Parameters.AddWithValue("@BatchId", batchId);
                cmd.Parameters.AddWithValue("@HttpStatus", r.Status == 0 ? (object)DBNull.Value : r.Status);
                cmd.Parameters.AddWithValue("@ResponseJson", (object)r.Body ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@Error", (object)r.Error ?? DBNull.Value);
                using (var rd = cmd.ExecuteReader())
                {
                    rd.Read();
                    total = rd.GetInt32(0);
                    succ = rd.GetInt32(1);
                    fail = rd.GetInt32(2);
                    callFailed = rd.GetBoolean(3);
                }
            }

            batches++; sent += total; ok += succ; bad += fail;
            _log("[" + svc + "] Batch #" + batchId + ": sent=" + total + " success=" + succ + " failed=" + fail +
                 (callFailed ? " (CALL FAILED: HTTP " + r.Status + " " + r.Error + ")" : ""));

            // stop this service: call failed, or (real push) nothing in the batch succeeded
            if (callFailed || (succ == 0 && !PushConfig.DryRun))
            {
                _log("[" + svc + "] Batch failed. Stopping this service.");
                break;
            }

            Thread.Sleep(PushConfig.GapSeconds * 1000);   // bulk rate limit
        }

        _log("[" + svc + "] DONE. batches=" + batches + " sent=" + sent + " success=" + ok + " failed=" + bad);
    }

    // ---------- helpers ----------

    private static SqlCommand Cmd(SqlConnection con, string sp)
    {
        var cmd = new SqlCommand(sp, con);
        cmd.CommandType = CommandType.StoredProcedure;
        cmd.CommandTimeout = 600;
        return cmd;
    }

    private static bool HealthOk(string body)
    {
        try
        {
            var d = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(body);
            return Str(d, "status") == "ok" && Str(d, "api") == "up" && Str(d, "database") == "up";
        }
        catch { return false; }
    }

    private static string Str(Dictionary<string, object> d, string k)
    {
        object v;
        return d.TryGetValue(k, out v) && v != null ? v.ToString() : null;
    }

    private static bool TryGetLock(SqlConnection con)
    {
        using (var cmd = new SqlCommand("sp_getapplock", con))
        {
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@Resource", "InspectionPushRun");
            cmd.Parameters.AddWithValue("@LockMode", "Exclusive");
            cmd.Parameters.AddWithValue("@LockOwner", "Session");
            cmd.Parameters.AddWithValue("@LockTimeout", 0);
            var ret = new SqlParameter("@ret", SqlDbType.Int) { Direction = ParameterDirection.ReturnValue };
            cmd.Parameters.Add(ret);
            cmd.ExecuteNonQuery();
            return (int)ret.Value >= 0;
        }
    }

    private static void ReleaseLock(SqlConnection con)
    {
        try
        {
            using (var cmd = new SqlCommand("sp_releaseapplock", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@Resource", "InspectionPushRun");
                cmd.Parameters.AddWithValue("@LockOwner", "Session");
                cmd.ExecuteNonQuery();
            }
        }
        catch { }
    }
}
