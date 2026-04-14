package com.github.blueboytm.flutter_v2ray.v2ray;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.net.VpnService;
import android.os.Build;

import com.github.blueboytm.flutter_v2ray.v2ray.core.V2rayCoreManager;
import com.github.blueboytm.flutter_v2ray.v2ray.services.V2rayProxyOnlyService;
import com.github.blueboytm.flutter_v2ray.v2ray.services.V2rayVPNService;
import com.github.blueboytm.flutter_v2ray.v2ray.utils.AppConfigs;
import com.github.blueboytm.flutter_v2ray.v2ray.utils.Utilities;

import java.util.ArrayList;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

import libv2ray.Libv2ray;

public class V2rayController {

    // ---------------- INIT ----------------
    public static void init(final Context context, final int app_icon, final String app_name) {
        Utilities.copyAssets(context);
        AppConfigs.APPLICATION_ICON = app_icon;
        AppConfigs.APPLICATION_NAME = app_name;

        BroadcastReceiver receiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context arg0, Intent arg1) {
                AppConfigs.V2RAY_STATE =
                        (AppConfigs.V2RAY_STATES) arg1.getExtras().getSerializable("STATE");
            }
        };

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(receiver,
                    new IntentFilter("V2RAY_CONNECTION_INFO"),
                    Context.RECEIVER_EXPORTED);
        } else {
            context.registerReceiver(receiver,
                    new IntentFilter("V2RAY_CONNECTION_INFO"));
        }
    }

    // ---------------- CONNECTION MODE ----------------
    public static void changeConnectionMode(AppConfigs.V2RAY_CONNECTION_MODES mode) {
        if (getConnectionState() == AppConfigs.V2RAY_STATES.V2RAY_DISCONNECTED) {
            AppConfigs.V2RAY_CONNECTION_MODE = mode;
        }
    }

    // ---------------- START ----------------
    public static void StartV2ray(Context context,
                                 String remark,
                                 String config,
                                 ArrayList<String> blocked_apps,
                                 ArrayList<String> bypass_subnets) {

        // Always force VPN mode for real traffic
        AppConfigs.V2RAY_CONNECTION_MODE = AppConfigs.V2RAY_CONNECTION_MODES.VPN_TUN;

        // Parse config
        AppConfigs.V2RAY_CONFIG =
                Utilities.parseV2rayJsonFile(remark, config, blocked_apps, bypass_subnets);

        if (AppConfigs.V2RAY_CONFIG == null) {
            return;
        }

        // Check VPN permission
        Intent vpnIntent = VpnService.prepare(context);
        if (vpnIntent != null) {
            vpnIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            context.startActivity(vpnIntent);
            return;
        }

        Intent startIntent = new Intent(context, V2rayVPNService.class);
        startIntent.putExtra("COMMAND", AppConfigs.V2RAY_SERVICE_COMMANDS.START_SERVICE);
        startIntent.putExtra("V2RAY_CONFIG", AppConfigs.V2RAY_CONFIG);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(startIntent);
        } else {
            context.startService(startIntent);
        }
    }

    // ---------------- STOP ----------------
    public static void StopV2ray(Context context) {
        Intent stopIntent = new Intent(context, V2rayVPNService.class);
        stopIntent.putExtra("COMMAND", AppConfigs.V2RAY_SERVICE_COMMANDS.STOP_SERVICE);
        context.startService(stopIntent);
        AppConfigs.V2RAY_CONFIG = null;
    }

    // ---------------- DELAY TEST ----------------
    public static long getConnectedV2rayServerDelay(Context context) {
        if (getConnectionState() != AppConfigs.V2RAY_STATES.V2RAY_CONNECTED) return -1;

        Intent intent = new Intent(context, V2rayVPNService.class);
        intent.putExtra("COMMAND", AppConfigs.V2RAY_SERVICE_COMMANDS.MEASURE_DELAY);

        final long[] delay = {-1};
        CountDownLatch latch = new CountDownLatch(1);

        BroadcastReceiver receiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                delay[0] = Long.parseLong(intent.getStringExtra("DELAY"));
                context.unregisterReceiver(this);
                latch.countDown();
            }
        };

        IntentFilter filter = new IntentFilter("CONNECTED_V2RAY_SERVER_DELAY");

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED);
        } else {
            context.registerReceiver(receiver, filter);
        }

        context.startService(intent);

        try {
            latch.await(3, TimeUnit.SECONDS);
        } catch (InterruptedException ignored) {}

        return delay[0];
    }

    // ---------------- UTILS ----------------
    public static long getV2rayServerDelay(String config, String url) {
        return V2rayCoreManager.getInstance().getV2rayServerDelay(config, url);
    }

    public static AppConfigs.V2RAY_CONNECTION_MODES getConnectionMode() {
        return AppConfigs.V2RAY_CONNECTION_MODE;
    }

    public static AppConfigs.V2RAY_STATES getConnectionState() {
        return AppConfigs.V2RAY_STATE;
    }

    public static String getCoreVersion() {
        return Libv2ray.checkVersionX();
    }
}
