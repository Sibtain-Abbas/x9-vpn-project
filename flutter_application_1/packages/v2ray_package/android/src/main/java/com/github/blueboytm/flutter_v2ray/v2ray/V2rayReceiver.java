package com.github.blueboytm.flutter_v2ray.v2ray;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.util.Log;

import com.github.blueboytm.flutter_v2ray.v2ray.services.V2rayVPNService;

import java.util.ArrayList;

import io.flutter.plugin.common.EventChannel;

public class V2rayReceiver extends BroadcastReceiver {

    public static EventChannel.EventSink vpnStatusSink;

    @Override
    public void onReceive(Context context, Intent intent) {
        try {
            // Forward broadcast to running VPN foreground service
            Intent serviceIntent = new Intent(context, V2rayVPNService.class);
            serviceIntent.putExtra("FROM_RECEIVER", true);

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent);
            } else {
                context.startService(serviceIntent);
            }

            // Send data back to Flutter if UI is active
            if (vpnStatusSink != null && intent.getExtras() != null) {
                ArrayList<String> list = new ArrayList<>();
                list.add(intent.getExtras().getString("DURATION", "0"));
                list.add(String.valueOf(intent.getLongExtra("UPLOAD_SPEED", 0)));
                list.add(String.valueOf(intent.getLongExtra("DOWNLOAD_SPEED", 0)));
                list.add(String.valueOf(intent.getLongExtra("UPLOAD_TRAFFIC", 0)));
                list.add(String.valueOf(intent.getLongExtra("DOWNLOAD_TRAFFIC", 0)));
                list.add(
                        intent.getExtras()
                                .getSerializable("STATE")
                                .toString()
                                .substring(6)
                );

                vpnStatusSink.success(list);
            }

        } catch (Exception e) {
            Log.e("V2rayReceiver", "onReceive failed", e);
        }
    }
}
