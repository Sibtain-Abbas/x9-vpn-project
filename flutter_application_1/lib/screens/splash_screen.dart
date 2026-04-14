import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:vpn_app/screens/home_screen.dart';
import 'package:vpn_app/widgets/background_widget.dart';

import '../helpers/my_dialogs.dart';
import '../helpers/pref.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth(); // Check authentication status on start
  }

  // Check user authentication and navigate accordingly
  void _checkAuth() async {
    // Wait for Pref initialization, if needed
    await Future.delayed(const Duration(milliseconds: 1500));

    // Check if the user has seen the intro screen
    // if (Pref.isIntro == false) {
    //   Get.off(IntroducationScreen());
    //   return;
    // }
    // if (Pref.isLoggedIn == false) {
    //   final random = Random();
    //   final code = List<int>.generate(10, (_) => random.nextInt(10));
    //   final data = code.map((digit) => digit.toString()).join();
    //   AuthController().registerCode(code: data);
    //   return;
    // }
    // Check if the user has seen the intro screen
    if (Pref.isIntro == false) {
      MyDialogs().showConsentDialog(context);
      return;
    }

    // User is authenticated, navigate to Home Screen
    Get.off(const HomeScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          //app logo
          Center(
            child: Image.asset('assets/images/logo.png', width: Get.width / 2),
          ),
        ],
      ),
    );
  }
}
