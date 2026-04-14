import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vpn_app/helpers/config.dart';
import 'controllers/laungage_controller.dart';
import 'helpers/ad_helper.dart';
import 'helpers/constants.dart';
import 'helpers/pref.dart';
import 'screens/splash_screen.dart';
import 'services/notification_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and Ads in parallel
  await Future.wait([
    Pref.initializeHive(),
    AdHelper.initAds(),
  ]);

  // Ensure notification service is initialized early
  NotifyHelper().initializeNotification();

  // Set orientation to portrait only
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: Config.appName,
      home: const SplashScreen(),
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        scaffoldBackgroundColor: background,
        useMaterial3: false,
        brightness: Brightness.dark,
        fontFamily: 'Montserrat',
        appBarTheme: const AppBarTheme(elevation: 0),
      ),
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: Locale(Pref.lan),
      fallbackLocale: Locale(Pref.lan),
    );
  }
}