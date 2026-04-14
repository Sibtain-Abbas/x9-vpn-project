package com.example.vpn_app

import android.net.TrafficStats
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "vpn_stats"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getTrafficStats" -> {
                    try {
                        val uid = android.os.Process.myUid()
                        val rx = TrafficStats.getUidRxBytes(uid)
                        val tx = TrafficStats.getUidTxBytes(uid)

                        result.success(
                            mapOf(
                                "rx" to rx,
                                "tx" to tx
                            )
                        )
                    } catch (e: Exception) {
                        result.error("STATS_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
