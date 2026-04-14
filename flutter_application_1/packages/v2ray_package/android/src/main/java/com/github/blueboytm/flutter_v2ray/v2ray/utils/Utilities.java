package com.github.blueboytm.flutter_v2ray.v2ray.utils;

import android.content.Context;
import android.util.Log;

import com.github.blueboytm.flutter_v2ray.v2ray.core.V2rayCoreManager;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;

public class Utilities {

    private static final String TAG = "V2RAY_UTILS";

    // ---------------- FILE COPY ----------------
    private static void copyFile(InputStream src, File dst) throws IOException {
        try (OutputStream out = new FileOutputStream(dst)) {
            byte[] buf = new byte[4096];
            int len;
            while ((len = src.read(buf)) > 0) {
                out.write(buf, 0, len);
            }
        }
    }

    // ---------------- ASSET DIRECTORY ----------------
    public static String getUserAssetsPath(Context context) {
        File internal = new File(context.getFilesDir(), "v2ray");
        if (!internal.exists()) internal.mkdirs();
        return internal.getAbsolutePath();
    }

    // ---------------- COPY GEO FILES ----------------
    public static void copyAssets(Context context) {
        String assetPath = getUserAssetsPath(context);
        try {
            String[] assets = context.getAssets().list("");
            if (assets == null) return;

            for (String file : assets) {
                if (file.equals("geoip.dat") || file.equals("geosite.dat")) {
                    File outFile = new File(assetPath, file);
                    if (!outFile.exists()) {
                        copyFile(context.getAssets().open(file), outFile);
                        Log.i(TAG, "Copied asset: " + file);
                    }
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "copyAssets failed", e);
        }
    }

    // ---------------- FORMAT ----------------
    public static String convertIntToTwoDigit(int value) {
        return (value < 10) ? "0" + value : String.valueOf(value);
    }

    // ---------------- MAIN CONFIG PARSER ----------------
    public static V2rayConfig parseV2rayJsonFile(
            String remark,
            String config,
            ArrayList<String> blockedApps,
            ArrayList<String> bypassSubnets) {

        try {
            V2rayConfig v2rayConfig = new V2rayConfig();

            // Basic UI data
            v2rayConfig.REMARK = remark;
            v2rayConfig.APPLICATION_ICON = AppConfigs.APPLICATION_ICON;
            v2rayConfig.APPLICATION_NAME = AppConfigs.APPLICATION_NAME;
            v2rayConfig.NOTIFICATION_DISCONNECT_BUTTON_NAME =
                    AppConfigs.NOTIFICATION_DISCONNECT_BUTTON_NAME;

            // Safe lists
            v2rayConfig.BLOCKED_APPS = (blockedApps == null) ? new ArrayList<>() : blockedApps;
            v2rayConfig.BYPASS_SUBNETS = (bypassSubnets == null) ? new ArrayList<>() : bypassSubnets;

            JSONObject configJson = new JSONObject(config);

            // ---------------- INBOUND PORT DETECTION ----------------
            JSONArray inbounds = configJson.optJSONArray("inbounds");
            if (inbounds == null || inbounds.length() == 0) {
                Log.e(TAG, "No inbounds found in config");
                return null;
            }

            for (int i = 0; i < inbounds.length(); i++) {
                JSONObject inbound = inbounds.getJSONObject(i);
                String protocol = inbound.optString("protocol");

                if ("socks".equalsIgnoreCase(protocol)) {
                    v2rayConfig.LOCAL_SOCKS5_PORT = inbound.getInt("port");
                }
                if ("http".equalsIgnoreCase(protocol)) {
                    v2rayConfig.LOCAL_HTTP_PORT = inbound.getInt("port");
                }
            }

            // ---------------- SERVER INFO ----------------
            try {
                JSONObject vnext = configJson
                        .getJSONArray("outbounds")
                        .getJSONObject(0)
                        .getJSONObject("settings")
                        .getJSONArray("vnext")
                        .getJSONObject(0);

                v2rayConfig.CONNECTED_V2RAY_SERVER_ADDRESS = vnext.getString("address");
                v2rayConfig.CONNECTED_V2RAY_SERVER_PORT = vnext.getString("port");

            } catch (Exception e) {
                JSONObject server = configJson
                        .getJSONArray("outbounds")
                        .getJSONObject(0)
                        .getJSONObject("settings")
                        .getJSONArray("servers")
                        .getJSONObject(0);

                v2rayConfig.CONNECTED_V2RAY_SERVER_ADDRESS = server.getString("address");
                v2rayConfig.CONNECTED_V2RAY_SERVER_PORT = server.getString("port");
            }

            // ---------------- TRAFFIC STATS ----------------
            if (AppConfigs.ENABLE_TRAFFIC_AND_SPEED_STATICS) {

                JSONObject policy = new JSONObject();
                JSONObject levels = new JSONObject();

                JSONObject level8 = new JSONObject();
                level8.put("connIdle", 300);
                level8.put("downlinkOnly", 1);
                level8.put("uplinkOnly", 1);
                level8.put("handshake", 4);

                levels.put("8", level8);

                JSONObject system = new JSONObject();
                system.put("statsOutboundUplink", true);
                system.put("statsOutboundDownlink", true);

                policy.put("levels", levels);
                policy.put("system", system);

                configJson.put("policy", policy);
                configJson.put("stats", new JSONObject());

                v2rayConfig.ENABLE_TRAFFIC_STATICS = true;
            }

            v2rayConfig.V2RAY_FULL_JSON_CONFIG = configJson.toString();
            return v2rayConfig;

        } catch (Exception e) {
            Log.e(TAG, "parseV2rayJsonFile failed", e);
            return null;
        }
    }
}
