package com.github.blueboytm.flutter_v2ray.v2ray.utils;

public class AppConfigs {

    // ---------------- GLOBAL APP INFO ----------------
    public static String APPLICATION_NAME = "V2Ray VPN";
    public static int APPLICATION_ICON = 0;

    // ---------------- CURRENT CONFIG ----------------
    public static V2rayConfig V2RAY_CONFIG = null;

    // ---------------- CONNECTION MODE ----------------
    // Always default to VPN_TUN because this is real VPN mode
    public static V2RAY_CONNECTION_MODES V2RAY_CONNECTION_MODE = V2RAY_CONNECTION_MODES.VPN_TUN;

    // ---------------- STATE ----------------
    public static V2RAY_STATES V2RAY_STATE = V2RAY_STATES.V2RAY_DISCONNECTED;

    // ---------------- STATS ----------------
    public static boolean ENABLE_TRAFFIC_AND_SPEED_STATICS = true;

    // ---------------- DELAY TEST ----------------
    // Default test URL for latency check
    public static String DELAY_URL = "https://www.google.com/generate_204";

    // ---------------- NOTIFICATION ----------------
    public static String NOTIFICATION_DISCONNECT_BUTTON_NAME = "Disconnect";

    // ---------------- SERVICE COMMANDS ----------------
    public enum V2RAY_SERVICE_COMMANDS {
        START_SERVICE,
        STOP_SERVICE,
        MEASURE_DELAY
    }

    // ---------------- CONNECTION STATES ----------------
    public enum V2RAY_STATES {
        V2RAY_CONNECTED,
        V2RAY_DISCONNECTED,
        V2RAY_CONNECTING
    }

    // ---------------- CONNECTION MODES ----------------
    public enum V2RAY_CONNECTION_MODES {
        VPN_TUN,     // Full system VPN (what you want)
        PROXY_ONLY   // Only local proxy (no system traffic)
    }
}
