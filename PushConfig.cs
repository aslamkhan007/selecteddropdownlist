using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;

/// <summary>
/// Settings come from dbo.tbl_InspPush_Config. Connection string comes from web.config (DBConnection).
/// </summary>
public static class PushConfig
{
    public static string BaseUrl { get; private set; }
    public static string ClientId { get; private set; }
    public static string ClientSecret { get; private set; }
    public static bool DryRun { get; private set; }
    public static int BatchSize { get; private set; }
    public static int GapSeconds { get; private set; }
    public static int HttpTimeoutMinutes { get; private set; }

    public static string ConnString
    {
        get { return ConfigurationManager.ConnectionStrings["DBConnection"].ConnectionString; }
    }

    // read directly, so a second request never changes the settings of a running push
    public static string RunKey
    {
        get
        {
            using (var con = new SqlConnection(ConnString))
            {
                con.Open();
                string key;
                Read(con).TryGetValue("RunKey", out key);
                return string.IsNullOrEmpty(key) ? Guid.NewGuid().ToString() : key;   // empty = block all
            }
        }
    }

    // called by the runner after it gets the lock
    public static void Load(SqlConnection con)
    {
        var d = Read(con);
        BaseUrl = Required(d, "BaseUrl").TrimEnd('/');
        ClientId = Required(d, "ClientId");
        ClientSecret = Required(d, "ClientSecret");

        string dry = Required(d, "DryRun").Trim();
        if (dry != "0" && dry != "1") throw new Exception("Config DryRun must be 0 or 1");
        DryRun = dry == "1";

        BatchSize = Number(d, "BatchSize", 500);
        GapSeconds = Number(d, "GapSeconds", 5);
        HttpTimeoutMinutes = Number(d, "HttpTimeoutMinutes", 5);
    }

    private static Dictionary<string, string> Read(SqlConnection con)
    {
        var d = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        using (var cmd = new SqlCommand("SELECT ConfigKey, ConfigValue FROM dbo.tbl_InspPush_Config", con))
        using (var rd = cmd.ExecuteReader())
            while (rd.Read())
                d[rd.GetString(0)] = rd.IsDBNull(1) ? null : rd.GetString(1);
        return d;
    }

    private static string Required(Dictionary<string, string> d, string key)
    {
        string v;
        if (!d.TryGetValue(key, out v) || string.IsNullOrWhiteSpace(v))
            throw new Exception("Missing config: " + key);
        return v;
    }

    private static int Number(Dictionary<string, string> d, string key, int fallback)
    {
        string v;
        int n;
        return d.TryGetValue(key, out v) && int.TryParse(v, out n) && n > 0 ? n : fallback;
    }

    // Services run strictly in this order.
    public static readonly string[] Services =
    {
        "NEW_INSP", "PERIODIC_INSP", "LIFT_NEW", "LIFT_PERIODIC", "SLD_NEW"
    };
}
