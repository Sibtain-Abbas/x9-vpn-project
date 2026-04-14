import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vpn_app/helpers/constants.dart';
import 'package:vpn_app/helpers/my_dialogs.dart';
import 'package:vpn_app/services/api_services.dart';
import '../helpers/ad_helper.dart';
import '../helpers/pref.dart';
import '../models/vpn.dart';
import '../services/vpn_engine.dart';

class HomeController extends GetxController {
  final Rx<Vpn> vpn = Pref.vpn.obs;
  final vpnState = VpnEngine.vpnDisconnected.obs;
  bool proxyOnly = false;
  var v2rayStatus = ValueNotifier<V2RayStatus>(V2RayStatus());

  Timer? _connectionTimer;
  final RxInt connectionTime = RxInt(Pref.totalConnectionTime);
  late final FlutterV2ray flutterV2ray = FlutterV2ray(
    onStatusChanged: (data) {
      v2rayStatus.value = data;

      vpnState.value = data.state.toLowerCase();

      update();
    },
  );

  Future<void> requestNotificationPermission() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  initV2ray() {
    flutterV2ray.requestPermission();
    flutterV2ray.initializeV2Ray();
  }

  void startConnectionTimer() {
    _connectionTimer?.cancel(); // Cancel any existing timer
    _connectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      connectionTime.value++; // Update observable time
      Pref.totalConnectionTime = connectionTime.value; // Save updated time
      Pref.totalDataUsage =
          v2rayStatus.value.download +
          v2rayStatus.value.upload; // Update data usage
    });
  }

  String formatDuration(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;

    return "${hours.toString().padLeft(2, '0')}:"
        "${minutes.toString().padLeft(2, '0')}:"
        "${seconds.toString().padLeft(2, '0')}";
  }

  void disConnect() {
    // Cancel the timer immediately on disconnection
    print("Disconnecting VPN and canceling the timer.");
    _connectionTimer?.cancel(); // Stop timer when VPN disconnects
    Pref.totalConnectionTime = connectionTime.value; // Save final time
    APIs().storeDataUage();
    APIs().updateUserStatus(active: false);

    // Stop the VPN connection (this should stop the VPN engine)
    flutterV2ray.stopV2Ray();

    Pref.isVpnConnected = false; // Update the connection status
    vpnState.value = VpnEngine.vpnDisconnected; // Update VPN state

    // You can add any other cleanup logic for VPN disconnection here
    // Stop Background Service
    // FlutterBackgroundService().invoke('stopService');
  }

  void connectToVpn({required Vpn vpnModel}) async {
    await requestNotificationPermission();

    if (vpnModel.serverAddress!.isEmpty) {
      MyDialogs.error(msg: 'Please select server location');
      return;
    }
    const protocols = ['vless://', 'vmess://', 'ss://', 'trojan://'];

    bool isValid = protocols.any(
      (protocol) => vpnModel.serverAddress!.contains(protocol),
    );

    if (!isValid) {
      if (Get.context!.mounted) {
        MyDialogs.error(msg: 'Invalid Server Address');
      }
      return;
    }

    if (vpnState.value == VpnEngine.vpnDisconnected) {
      if (Pref.isPremium == false) {
        AdHelper().showRewardedVideoAd(
          onComplete: () {
            print('onComplete');
            Pref.isVpnConnected = true;
            connect(
              serverAddress: vpnModel.serverAddress!,
              remark: vpnModel.countryLong,
            );
          },
          onFailed: () {
            print('onFailed');
            Pref.isVpnConnected = true;
            connect(
              serverAddress: vpnModel.serverAddress!,
              remark: vpnModel.countryLong,
            );
          },
        );
      } else {
        Pref.isVpnConnected = true;
        connect(
          serverAddress: vpnModel.serverAddress!,
          remark: vpnModel.countryLong,
        );
      }
    } else if (vpnState.value == VpnEngine.vpnConnected) {
      if (Pref.isPremium == false) {
        AdHelper().showRewardedVideoAd(
          onComplete: () {
            print('onComplete');
            disConnect();
          },
          onFailed: () {
            print('onFailed');
            disConnect();
          },
        );
      } else {
        disConnect();
      }
    }
  }

  void connect({required String serverAddress, required String remark}) async {
    V2RayURL parser = FlutterV2ray.parseFromURL(serverAddress);

    if (await flutterV2ray.requestPermission()) {
      flutterV2ray.startV2Ray(
        remark: remark,
        blockedApps: Pref.allowedApps,
        config: parser.getFullConfiguration(),
      );
      startConnectionTimer();
      APIs().updateUserStatus(active: true);
    } else {
      if (Get.context!.mounted) {
        ScaffoldMessenger.of(
          Get.context!,
        ).showSnackBar(const SnackBar(content: Text('Permission Denied')));
      }
    }
  }

  // vpn buttons color
  Color get getButtonColor {
    switch (vpnState.value) {
      case VpnEngine.vpnDisconnected:
        return blue;

      case VpnEngine.vpnConnected:
        return primery;

      default:
        return orange;
    }
  }

  // vpn button text
  String get getButtonText {
    switch (vpnState.value) {
      case VpnEngine.vpnDisconnected:
        return 'Start';

      case VpnEngine.vpnConnected:
        return 'Disconnect';

      default:
        return 'Connecting...';
    }
  }

  // vpn buttons color
  Color get getTextColor {
    switch (vpnState.value) {
      case VpnEngine.vpnDisconnected:
        return Colors.red;

      case VpnEngine.vpnConnected:
        return Colors.green;

      default:
        return Colors.orangeAccent;
    }
  }

  @override
  void onInit() {
    initV2ray();
    super.onInit();
  }
}
