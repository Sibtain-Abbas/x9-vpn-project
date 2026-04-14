package com.github.blueboytm.flutter_v2ray.v2ray.services;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.Service;
import android.content.Intent;
import android.net.LocalSocket;
import android.net.LocalSocketAddress;
import android.net.VpnService;
import android.os.Build;
import android.os.ParcelFileDescriptor;
import android.util.Log;

import androidx.core.app.NotificationCompat;

import com.github.blueboytm.flutter_v2ray.R;
import com.github.blueboytm.flutter_v2ray.v2ray.core.V2rayCoreManager;
import com.github.blueboytm.flutter_v2ray.v2ray.interfaces.V2rayServicesListener;
import com.github.blueboytm.flutter_v2ray.v2ray.utils.AppConfigs;
import com.github.blueboytm.flutter_v2ray.v2ray.utils.V2rayConfig;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileDescriptor;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Arrays;

public class V2rayVPNService extends VpnService implements V2rayServicesListener {

    private static final String TAG = "V2RAY_VPN";
    private static final String CHANNEL_ID = "V2RAY_VPN_CHANNEL";
    private static final int NOTIFICATION_ID = 10001;

    private ParcelFileDescriptor mInterface;
    private Process tun2socksProcess;
    private V2rayConfig v2rayConfig;

    @Override
    public void onCreate() {
        super.onCreate();
        createNotificationChannel();
        V2rayCoreManager.getInstance().setUpListener(this);
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        startForeground(NOTIFICATION_ID, buildNotification());

        if (intent == null) return START_NOT_STICKY;

        AppConfigs.V2RAY_SERVICE_COMMANDS command =
                (AppConfigs.V2RAY_SERVICE_COMMANDS) intent.getSerializableExtra("COMMAND");

        if (command == AppConfigs.V2RAY_SERVICE_COMMANDS.START_SERVICE) {

            v2rayConfig = (V2rayConfig) intent.getSerializableExtra("V2RAY_CONFIG");
            stopAllProcess();

            if (!V2rayCoreManager.getInstance().startCore(v2rayConfig)) {
                Log.e(TAG, "V2Ray core failed to start");
                stopSelf();
                return START_NOT_STICKY;
            }

            setupVpn();

        } else if (command == AppConfigs.V2RAY_SERVICE_COMMANDS.STOP_SERVICE) {
            stopAllProcess();
        }

        return START_STICKY;
    }

    private void createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            NotificationChannel channel = new NotificationChannel(
                    CHANNEL_ID,
                    "V2Ray VPN",
                    NotificationManager.IMPORTANCE_LOW
            );
            NotificationManager manager = getSystemService(NotificationManager.class);
            if (manager != null) manager.createNotificationChannel(channel);
        }
    }

    private Notification buildNotification() {
        return new NotificationCompat.Builder(this, CHANNEL_ID)
                .setContentTitle("V2Ray VPN Connected")
                .setContentText("Routing traffic through V2Ray")
                .setSmallIcon(R.drawable.ic_vpn_notification)
                .setCategory(NotificationCompat.CATEGORY_SERVICE)
                .setOngoing(true)
                .build();
    }

    private void setupVpn() {
        Intent prepareIntent = prepare(this);
        if (prepareIntent != null) return;

        try {
            Builder builder = new Builder();
            builder.setSession(v2rayConfig.REMARK);
            builder.setMtu(1500);

            builder.addAddress("26.26.26.1", 30);
            builder.addRoute("0.0.0.0", 0);
            builder.addRoute("::", 0);

            boolean dnsAdded = false;
            try {
                JSONObject json = new JSONObject(v2rayConfig.V2RAY_FULL_JSON_CONFIG);
                JSONObject dns = json.getJSONObject("dns");
                JSONArray servers = dns.getJSONArray("servers");
                for (int i = 0; i < servers.length(); i++) {
                    builder.addDnsServer(servers.getString(i));
                    dnsAdded = true;
                }
            } catch (Exception ignored) {}

            if (!dnsAdded) {
                builder.addDnsServer("8.8.8.8");
                builder.addDnsServer("1.1.1.1");
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                builder.setMetered(false);
            }

            mInterface = builder.establish();
            if (mInterface == null) {
                Log.e(TAG, "VPN interface establishment failed");
                stopAllProcess();
                return;
            }

            Log.i(TAG, "VPN interface established");
            startTun2Socks();

        } catch (Exception e) {
            Log.e(TAG, "VPN setup error", e);
            stopAllProcess();
        }
    }

    private void startTun2Socks() {
        File sockFile = new File(getFilesDir(), "tun2socks.sock");
        if (sockFile.exists()) sockFile.delete();

        String tunPath = getApplicationInfo().nativeLibraryDir + "/libtun2socks.so";
        File tunFile = new File(tunPath);

        Log.i(TAG, "tun2socks binary path: " + tunPath);
        Log.i(TAG, "Binary exists: " + tunFile.exists());

        if (!tunFile.exists()) {
            Log.e(TAG, "tun2socks binary not found!");
            stopAllProcess();
            return;
        }

        ArrayList<String> cmd = new ArrayList<>(Arrays.asList(
                tunPath,
                "--netif-ipaddr", "26.26.26.2",
                "--netif-netmask", "255.255.255.252",
                "--socks-server-addr", "127.0.0.1:" + v2rayConfig.LOCAL_SOCKS5_PORT,
                "--tunmtu", "1500",
                "--sock-path", sockFile.getAbsolutePath(),
                "--enable-udprelay",
                "--loglevel", "debug"
        ));

        try {
            tun2socksProcess = new ProcessBuilder(cmd)
                    .directory(getFilesDir())
                    .redirectErrorStream(true)
                    .start();

            Log.i(TAG, "tun2socks started successfully");
            sendTunFd(sockFile.getAbsolutePath());

        } catch (Exception e) {
            Log.e(TAG, "tun2socks start failed", e);
            stopAllProcess();
        }
    }

    private void sendTunFd(String path) {
        FileDescriptor fd = mInterface.getFileDescriptor();

        new Thread(() -> {
            for (int i = 0; i < 15; i++) {
                try {
                    Thread.sleep(200);

                    LocalSocket socket = new LocalSocket();
                    socket.connect(new LocalSocketAddress(path,
                            LocalSocketAddress.Namespace.FILESYSTEM));

                    socket.setFileDescriptorsForSend(new FileDescriptor[]{fd});
                    OutputStream os = socket.getOutputStream();
                    os.write(32);
                    os.flush();
                    socket.close();

                    Log.i(TAG, "TUN FD sent to tun2socks");
                    return;

                } catch (Exception e) {
                    Log.w(TAG, "Retry sending TUN FD... " + i);
                }
            }

            Log.e(TAG, "Failed to send TUN FD to tun2socks");
        }).start();
    }

    private void stopAllProcess() {
        stopForeground(true);

        try { if (tun2socksProcess != null) tun2socksProcess.destroy(); } catch (Exception ignored) {}
        try { if (mInterface != null) mInterface.close(); } catch (Exception ignored) {}

        V2rayCoreManager.getInstance().stopCore();
        stopSelf();
    }

    @Override public void onDestroy() { stopAllProcess(); super.onDestroy(); }
    @Override public void onRevoke() { stopAllProcess(); }
    @Override public boolean onProtect(int socket) { return protect(socket); }
    @Override public Service getService() { return this; }
    @Override public void startService() { setupVpn(); }
    @Override public void stopService() { stopAllProcess(); }
}
