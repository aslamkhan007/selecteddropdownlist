using System;
using System.Configuration;

/// <summary>
/// API settings are hardcoded here. Connection string comes from web.config (DBConnection).
/// </summary>
public static class PushConfig
{
    public static readonly string BaseUrl      = "http://34.47.255.168:8008/backend/web/api";
    public static readonly string ClientId     = "SWS_XXXXXXXXXXXX";   // TODO
    public static readonly string ClientSecret = "your-secret";        // TODO
    public static readonly string RunKey       = "change-me-123";      // TODO: scheduler calls InspectionPush.aspx?key=...

    public static string ConnString
    {
        get { return ConfigurationManager.ConnectionStrings["DBConnection"].ConnectionString; }
    }

    // true  => API gets dry_run:true, nothing is saved at their end, our records stay Pending.
    // false => real push.
    public static readonly bool DryRun = true;

    public static readonly int BatchSize   = 500;   // API max per call
    public static readonly int GapSeconds  = 5;     // bulk limit is 12 calls/min
    public static readonly int HttpTimeoutMinutes = 5;

    // Services run strictly in this order. Next service starts only after the previous is finished.
    public static readonly string[] Services =
    {
        "NEW_INSP",
        "PERIODIC_INSP",
        "LIFT_NEW",
        "LIFT_PERIODIC",
        "SLD_NEW"
    };
}
