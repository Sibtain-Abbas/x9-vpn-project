import 'dart:async';
import 'dart:io';

import 'package:disable_battery_optimization/disable_battery_optimization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/home_screen.dart';
import '../screens/subscription_screen.dart';
import '../widgets/button_widget.dart';
import 'config.dart';
import 'constants.dart';

class MyDialogs {
  static success({required String msg}) {
    Get.snackbar(
      'Success',
      msg,
      colorText: textPrimery,
      backgroundColor: Colors.green.withOpacity(.9),
    );
  }

  static error({required String msg}) {
    Get.snackbar(
      'Error',
      msg,
      colorText: background,
      backgroundColor: Colors.redAccent.withOpacity(.9),
    );
  }

  static info({required String msg}) {
    Get.snackbar('Info', msg, colorText: textPrimery);
  }

  static showProgress() {
    Get.dialog(const Center(child: CircularProgressIndicator(strokeWidth: 2)));
  }

  subscriptionDailog({required BuildContext context}) async {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 800),
      transitionBuilder: (ctx, a1, a2, child) {
        var animation = Tween(begin: -200.0, end: 0.0).animate(a1);

        return Transform.translate(
          offset: Offset(0.0, animation.value),
          child: _filterWidget(context),
        );
      },
      pageBuilder: (BuildContext context, a1, a2) {
        return Container();
      },
    );
  }

  Widget _filterWidget(BuildContext context) {
    var theme = context.theme;

    return Hero(
      tag: 'filter',
      child: StatefulBuilder(
        builder: (BuildContext context, setstate) {
          return AlertDialog(
            backgroundColor: theme.scaffoldBackgroundColor,
            insetPadding: EdgeInsets.zero,
            actionsPadding: const EdgeInsets.only(right: 14),
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ListBody(
                  children: <Widget>[
                    SizedBox(height: Get.height * 0.01),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.shopping_cart,
                              color: Get.theme.colorScheme.onPrimary,
                            ),
                            SizedBox(width: Get.width * 0.03),
                            Text(
                              'subscription'.tr,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Get.theme.colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            Get.back();
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    SizedBox(height: Get.height * 0.01),
                    const Divider(),
                    Text(
                      'upgrade_to_premium'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Get.theme.colorScheme.onPrimary,
                      ),
                    ),
                    SizedBox(height: Get.height * 0.01),
                    Text(
                      'access_all_server_worldwide'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Get.theme.colorScheme.onPrimary,
                      ),
                    ),
                    SizedBox(height: Get.height * 0.02),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(10),
                          ),
                          color: CupertinoColors.activeBlue.withOpacity(.1),
                        ),
                        child: const Icon(Icons.block),
                      ),
                      title: Text('no_ads'.tr),
                      subtitle: Text('enjoy_ads'.tr),
                    ),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(10),
                          ),
                          color: CupertinoColors.activeBlue.withOpacity(.1),
                        ),
                        child: const Icon(Icons.rocket_launch),
                      ),
                      title: Text('fast'.tr),
                      subtitle: Text('increase_connection_speed'.tr),
                    ),
                    SizedBox(height: Get.height * 0.02),
                    InkWell(
                      onTap: () {
                        Get.to(() => SubscriptionScreen());
                      },
                      child: Container(
                        alignment: Alignment.center,
                        height: Get.height * 0.05,
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                        ),
                        child: Text(
                          'buy_now'.tr,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static void showLinearLoadingDialog(String title) {
    Get.dialog(
      AlertDialog(
        title: Center(
          child: Text(
            "Please Wait",
            style: TextStyle(fontWeight: FontWeight.bold), // Bold title
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Please wait for the $title process. If you leave the application, the process cannot be completed.",
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            _LinearLoadingIndicator(duration: 30), // Smooth 30-sec progress
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      barrierDismissible: false, // Prevent closing while loading
    );
  }

  static void hideLoadingDialog() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  static hideProgress() {
    if (Get.isDialogOpen == true) {
      Get.back(); // Close the dialog
    }
  }

  Future<void> showConsentDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Icon
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue.shade100,
                    child: Icon(Icons.vpn_lock, size: 30, color: Colors.blue),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  Text(
                    "We value your privacy",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  Text(
                    "${Config.appName} may collect limited data such as:",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 10),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.schedule, color: Colors.black),
                    title: Text(
                      "Connection duration and selected server location",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.bug_report, color: Colors.black),
                    title: Text(
                      "App crash logs and error reports",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Text(
                    "We do not log your browsing activity or personal identity. This data is used only to maintain and improve the service.",
                    style: TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "By tapping 'Agree', you consent to the above data being collected and processed.",
                    style: TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Divider(),

                  button(
                    lable: "Agree",
                    buttonColor: primery,
                    borderColor: primery,
                    textColor: Colors.white,
                    onTap: () async {
                      Navigator.pop(context); // Close consent dialog safely

                      // Wait for UI to settle before showing next dialog
                      Future.delayed(
                        const Duration(milliseconds: 300),
                        () async {
                          await _handleBatteryOptimization(Get.context!);
                          Get.off(const HomeScreen());
                        },
                      );
                    },
                  ),
                  button(
                    lable: "Disagree",
                    textColor: Colors.white,
                    onTap: () {
                      // Optionally exit app or show limited UI
                      Get.back(); // Or SystemNavigator.pop()
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ Fixed battery optimization handler
  Future<void> _handleBatteryOptimization(BuildContext context) async {
    if (!Platform.isAndroid) return;

    final isIgnoring =
        await DisableBatteryOptimization.isBatteryOptimizationDisabled;

    if (isIgnoring != true) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Disable Battery Optimization"),
          content: const Text(
            "For the best VPN performance, please disable battery optimization.\n\n"
            "This ensures the VPN stays connected in the background without interruptions.",
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Get.back(),
            ),
            TextButton(
              child: const Text("Open Settings"),
              onPressed: () async {
                Get.back(); // Close dialog first safely
                await DisableBatteryOptimization.showDisableBatteryOptimizationSettings();
              },
            ),
          ],
        ),
      );
    }
  }
}

// Widget for linear progress bar
class _LinearLoadingIndicator extends StatefulWidget {
  final int duration;
  const _LinearLoadingIndicator({required this.duration});

  @override
  _LinearLoadingIndicatorState createState() => _LinearLoadingIndicatorState();
}

class _LinearLoadingIndicatorState extends State<_LinearLoadingIndicator> {
  double progress = 0.0;
  late Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(Duration(milliseconds: 300), (timer) {
      setState(() {
        progress +=
            (1 / (widget.duration * 3.33)); // Smooth progress for 30 sec
        if (progress >= 1.0) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: LinearProgressIndicator(value: progress, color: Colors.green),
    );
  }
}
