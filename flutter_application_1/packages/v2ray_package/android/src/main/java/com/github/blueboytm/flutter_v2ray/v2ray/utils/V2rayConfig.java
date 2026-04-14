package com.github.blueboytm.flutter_v2ray.v2ray.utils;

import java.io.Serializable;
import java.util.ArrayList;

public class V2rayConfig implements Serializable {

    // ---------------- CONNECTED SERVER INFO ----------------
    public String CONNECTED_V2RAY_SERVER_ADDRESS = "";
    public String CONNECTED_V2RAY_SERVER_PORT = "";

    // ---------------- LOCAL PROXY PORTS ----------------
    // These MUST match what your V2Ray core listens on
    // tun2socks will forward traffic to LOCAL_SOCKS5_PORT
    public int LOCAL_SOCKS5_PORT = 10808;
    public int LOCAL_HTTP_PORT = 10809;

    // ---------------- ROUTING ----------------
    // Apps that should NOT use VPN
    public ArrayList<String> BLOCKED_APPS = new ArrayList<>();

    // Subnets that should bypass VPN
    public ArrayList<String> BYPASS_SUBNETS = new ArrayList<>();

    // ---------------- CORE CONFIG ----------------
    // Full JSON configuration sent to V2Ray core
    public String V2RAY_FULL_JSON_CONFIG = "";

    // Enable or disable traffic statistics
    public boolean ENABLE_TRAFFIC_STATICS = true;

    // ---------------- UI / SERVICE INFO ----------------
    public String REMARK = "V2Ray VPN";
    public String APPLICATION_NAME = "V2Ray VPN";
    public String NOTIFICATION_DISCONNECT_BUTTON_NAME = "Disconnect";
    public int APPLICATION_ICON = 0;

    // ---------------- SAFETY ----------------
    // Prevent null pointer crashes
    public V2rayConfig() {
        if (BLOCKED_APPS == null) BLOCKED_APPS = new ArrayList<>();
        if (BYPASS_SUBNETS == null) BYPASS_SUBNETS = new ArrayList<>();
        if (V2RAY_FULL_JSON_CONFIG == null) V2RAY_FULL_JSON_CONFIG = "";
    }
}
