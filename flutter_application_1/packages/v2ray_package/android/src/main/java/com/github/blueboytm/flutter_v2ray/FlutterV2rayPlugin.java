package com.github.blueboytm.flutter_v2ray;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.net.VpnService;
import android.os.Build;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.github.blueboytm.flutter_v2ray.v2ray.V2rayController;
import com.github.blueboytm.flutter_v2ray.v2ray.V2rayReceiver;
import com.github.blueboytm.flutter_v2ray.v2ray.utils.AppConfigs;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

public class FlutterV2rayPlugin implements FlutterPlugin,
        ActivityAware,
        PluginRegistry.ActivityResultListener {

    private static final String TAG = "FlutterV2ray";
    private static final int REQUEST_CODE_VPN_PERMISSION = 24;

    private final ExecutorService executor = Executors.newSingleThreadExecutor();

    private MethodChannel vpnControlMethod;
    private EventChannel vpnStatusEvent;
    private EventChannel.EventSink vpnStatusSink;

    private Activity activity;
    private BroadcastReceiver v2rayBroadCastReceiver;

    private MethodChannel.Result pendingResult;
    private boolean permissionRequestInProgress = false;

    // ================= ENGINE =================

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {

        vpnControlMethod = new MethodChannel(binding.getBinaryMessenger(), "flutter_v2ray");
        vpnStatusEvent = new EventChannel(binding.getBinaryMessenger(), "flutter_v2ray/status");

        vpnStatusEvent.setStreamHandler(new EventChannel.StreamHandler() {
            @Override
            public void onListen(Object arguments, EventChannel.EventSink events) {
                vpnStatusSink = events;
                V2rayReceiver.vpnStatusSink = vpnStatusSink;
                if (activity != null) registerReceiver();
            }

            @Override
            public void onCancel(Object arguments) {
                if (vpnStatusSink != null) {
                    vpnStatusSink.endOfStream();
                    vpnStatusSink = null;
                }
                unregisterReceiver();
            }
        });

        vpnControlMethod.setMethodCallHandler((call, result) -> {
            switch (call.method) {

                case "startV2Ray":
                    AppConfigs.NOTIFICATION_DISCONNECT_BUTTON_NAME =
                            call.argument("notificationDisconnectButtonName");

                    Boolean proxyOnly = call.argument("proxy_only");
                    if (Boolean.TRUE.equals(proxyOnly)) {
                        V2rayController.changeConnectionMode(
                                AppConfigs.V2RAY_CONNECTION_MODES.PROXY_ONLY
                        );
                    } else {
                        V2rayController.changeConnectionMode(
                                AppConfigs.V2RAY_CONNECTION_MODES.VPN_TUN
                        );
                    }

                    V2rayController.StartV2ray(
                            binding.getApplicationContext(),
                            call.argument("remark"),
                            call.argument("config"),
                            call.argument("blocked_apps"),
                            call.argument("bypass_subnets")
                    );
                    result.success(null);
                    break;

                case "stopV2Ray":
                    V2rayController.StopV2ray(binding.getApplicationContext());
                    result.success(null);
                    break;

                case "initializeV2Ray":
                    String iconName = call.argument("notificationIconResourceName");
                    String iconType = call.argument("notificationIconResourceType");

                    int iconRes = binding.getApplicationContext()
                            .getResources()
                            .getIdentifier(
                                    iconName,
                                    iconType,
                                    binding.getApplicationContext().getPackageName()
                            );

                    V2rayController.init(
                            binding.getApplicationContext(),
                            iconRes,
                            "Flutter V2Ray"
                    );
                    result.success(null);
                    break;

                case "getServerDelay":
                    executor.submit(() -> {
                        try {
                            result.success(
                                    V2rayController.getV2rayServerDelay(
                                            call.argument("config"),
                                            call.argument("url")
                                    )
                            );
                        } catch (Exception e) {
                            Log.e(TAG, "Delay test failed", e);
                            result.success(-1);
                        }
                    });
                    break;

                case "getConnectedServerDelay":
                    executor.submit(() -> {
                        try {
                            AppConfigs.DELAY_URL = call.argument("url");
                            result.success(
                                    V2rayController.getConnectedV2rayServerDelay(
                                            binding.getApplicationContext()
                                    )
                            );
                        } catch (Exception e) {
                            Log.e(TAG, "Connected delay test failed", e);
                            result.success(-1);
                        }
                    });
                    break;

                case "getCoreVersion":
                    result.success(V2rayController.getCoreVersion());
                    break;

                case "requestPermission":
                    handleVpnPermission(result);
                    break;

                default:
                    result.notImplemented();
            }
        });
    }

    // ================= VPN PERMISSION =================

    private synchronized void handleVpnPermission(MethodChannel.Result result) {
        if (activity == null) {
            result.success(false);
            return;
        }

        if (permissionRequestInProgress) {
            Log.w(TAG, "VPN permission already in progress");
            result.success(false);
            return;
        }

        permissionRequestInProgress = true;

        Intent intent = VpnService.prepare(activity);
        if (intent != null) {
            pendingResult = result;
            activity.startActivityForResult(intent, REQUEST_CODE_VPN_PERMISSION);
        } else {
            // Permission already granted
            permissionRequestInProgress = false;
            pendingResult = null;
            result.success(true);
        }
    }

    @Override
    public synchronized boolean onActivityResult(
            int requestCode,
            int resultCode,
            @Nullable Intent data
    ) {
        if (requestCode != REQUEST_CODE_VPN_PERMISSION) {
            return false;
        }

        permissionRequestInProgress = false;

        // Prevent crash if Android sends duplicate or late result
        if (pendingResult == null) {
            Log.w(TAG, "VPN permission result ignored: pendingResult already null");
            return true;
        }

        try {
            boolean granted = (resultCode == Activity.RESULT_OK);
            pendingResult.success(granted);
        } catch (Exception e) {
            Log.e(TAG, "Failed to deliver VPN permission result", e);
        } finally {
            pendingResult = null;
        }

        return true;
    }

    // ================= RECEIVER =================

    private void registerReceiver() {
        if (activity == null || v2rayBroadCastReceiver != null) return;

        v2rayBroadCastReceiver = new V2rayReceiver();
        IntentFilter filter = new IntentFilter("V2RAY_CONNECTION_INFO");

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(v2rayBroadCastReceiver, filter, Context.RECEIVER_EXPORTED);
        } else {
            activity.registerReceiver(v2rayBroadCastReceiver, filter);
        }
    }

    private void unregisterReceiver() {
        if (activity != null && v2rayBroadCastReceiver != null) {
            try {
                activity.unregisterReceiver(v2rayBroadCastReceiver);
            } catch (Exception ignored) {
            }
            v2rayBroadCastReceiver = null;
        }
    }

    // ================= ACTIVITY LIFECYCLE =================

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        activity = binding.getActivity();
        binding.addActivityResultListener(this);
        if (vpnStatusSink != null) registerReceiver();
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
    }

    @Override
    public void onReattachedToActivityForConfigChanges(
            @NonNull ActivityPluginBinding binding
    ) {
        activity = binding.getActivity();
        binding.addActivityResultListener(this);
        if (vpnStatusSink != null) registerReceiver();
    }

    @Override
    public void onDetachedFromActivity() {
        unregisterReceiver();
        activity = null;
        pendingResult = null;
        permissionRequestInProgress = false;
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        unregisterReceiver();
        vpnControlMethod.setMethodCallHandler(null);
        vpnStatusEvent.setStreamHandler(null);
        executor.shutdown();
    }
}
