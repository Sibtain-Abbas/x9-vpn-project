import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ming_cute_icons/ming_cute_icons.dart';
import 'package:open_share_plus/open.dart';
import 'package:vpn_app/helpers/config.dart';
import 'package:vpn_app/helpers/my_dialogs.dart';
import 'package:vpn_app/screens/protected_apps.dart';
import 'package:vpn_app/helpers/constants.dart';
import 'package:vpn_app/screens/subscription_screen.dart';
import 'package:vpn_app/services/vpn_engine.dart';
import 'package:vpn_app/widgets/background_widget.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vpn_app/widgets/button_widget.dart';

import '../controllers/home_controller.dart';
import '../controllers/laungage_controller.dart';
import '../helpers/ad_helper.dart';
import '../helpers/pref.dart';
import '../services/api_services.dart';
import '../widgets/auth_card.dart';
import '../widgets/side_menu.dart';
import 'account_screen.dart';
import 'faq_screen.dart';
import 'feedback_screen.dart';
import 'location_screen.dart';
import 'network_test_screen.dart';
import 'speed_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  _HomeScreenState();
  final _controller = Get.put(HomeController());
  final AdHelper adHelper = Get.put(AdHelper());
  final api = Get.put(APIs());
  final LanguageController languageController = Get.put(LanguageController());
  late BannerAd _bannerAd;
  bool _isBannerLoaded = false;
  @override
  void initState() {
    super.initState();
  
    AdHelper.createRewardedAd(onComplete: () {}, onFailed: () {});
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId:
          "ca-app-pub-3940256099942544/6300978111", // test id from your AdHelper
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isBannerLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  static String getFileSizeString({required int bytes, int decimals = 0}) {
    const suffixes = [" Byts", " Kb/s", " Mb/s", " Gb/s", " Tb/s"];
    if (bytes == 0) return '0${suffixes[0]}';
    var i = (log(bytes) / log(1024)).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + suffixes[i];
  }

  static Future<bool> checkInternetConnection() async {
    var connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult.contains(ConnectivityResult.mobile)) {
      return true;
    } else if (connectivityResult.contains(ConnectivityResult.wifi)) {
      return true;
    } else if (connectivityResult.contains(ConnectivityResult.ethernet)) {
      return true;
    } else if (connectivityResult.contains(ConnectivityResult.vpn)) {
      return true;
    }
    MyDialogs.error(msg: 'No Internet Connection');
    return false;
  }

  @override
  void dispose() {
    _bannerAd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      bottomNavigationBar: _isBannerLoaded
          ? SizedBox(
              height: _bannerAd.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd),
            )
          : null,
      key: scaffoldKey,
      appBar: AppBar(
        backgroundColor: background,
        automaticallyImplyLeading: false,
        leadingWidth: 80,
        leading: GestureDetector(
          onTap: () {
            scaffoldKey.currentState!.openDrawer();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(MingCuteIcons.mgc_menu_line),
          ),
        ),
        title: Image.asset("assets/images/logo.png", height: 50),
        centerTitle: true,
        actions: [
          ValueListenableBuilder(
            valueListenable: Hive.box('data').listenable(keys: ['isPremium']),
            builder: (context, Box box, _) {
              return Pref.isPremium == false
                  ? GestureDetector(
                      onTap: () {
                        Get.to(const FeedbackScreen());
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        padding: const EdgeInsets.all(5),
                        height: 40,
                        width: 40,

                        child: const Icon(MingCuteIcons.mgc_diamond_2_line),
                      ),
                    )
                  : Container();
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Color(0xff333133).withOpacity(0.80),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: ListView(
            children: [
              SizedBox(height: Get.height * 0.04),
              //   const AuthCard(),
              // side_menu(
              //   title: languageController.translate('my_account'),
              //   onTap: () {
              //     Get.to(const AccountScreen());
              //   },
              //   icon: MingCuteIcons.mgc_user_3_line,
              // ),
              side_menu(
                title: languageController.translate('connection_report'),
                onTap: () {
                  Get.to(() => const NetworkTestScreen());
                },
                icon: MingCuteIcons.mgc_earth_line,
              ),
              if (Platform.isAndroid)
                side_menu(
                  title: languageController.translate('split_tunnel'),
                  onTap: () {
                    Get.back();
                    Get.to(() => const ProtectedApps());
                  },
                  icon: MingCuteIcons.mgc_shield_line,
                ),
              side_menu(
                title: "speed_test".tr,
                onTap: () {
                  Get.back();
                  Get.to(() => const SpeedTestScreen());
                },
                icon: MingCuteIcons.mgc_dashboard_line,
              ),
              side_menu(
                title:
                    "${languageController.translate('language')} ${languageController.languageMap[languageController.locale.languageCode]!}",
                onTap: () {
                  showDialog(
                    context: Get.context!,
                    builder: (context) {
                      return AlertDialog(
                        title: Text(languageController.translate('language')),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('English'),
                              onTap: () {
                                languageController.changeLocale('en');
                                Get.back();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                icon: MingCuteIcons.mgc_translate_2_line,
              ),
              side_menu(
                title: languageController.translate('faqs'),
                onTap: () {
                  Get.to(() => const FAQScreen());
                },
                icon: MingCuteIcons.mgc_information_line,
              ),
              // side_menu(
              //   title: languageController.translate('feed_back'),
              //   onTap: () {
              //     Get.to(() => const FeedbackScreen());
              //   },
              //   icon: Icons.diamond,
              // ),
              side_menu(
                title: languageController.translate('terms_&_policy'),
                onTap: () {
                  Open.browser(
                    url:
                        "https://sites.google.com/view/x9-vpn-privacy-policy/home",
                  );
                },
                icon: MingCuteIcons.mgc_question_line,
              ),
              side_menu(
                title: languageController.translate('share'),
                onTap: () {
                  SharePlus.instance.share(
                    ShareParams(
                      text:
                          "Join our Telegram channel: https://t.me/x9vpnChannel",
                      subject: Pref.settingsModel.name,
                    ),
                  );
                },
                icon: MingCuteIcons.mgc_share_2_line,
              ),
              side_menu(
                title: languageController.translate('contact_support'),
                onTap: () {
                  _showContactOptions(context);
                },
                icon: MingCuteIcons.mgc_message_3_line,
              ),
              SizedBox(height: Get.height * 0.04),
              // ValueListenableBuilder(
              //   valueListenable: Hive.box(
              //     'data',
              //   ).listenable(keys: ['isPremium']),
              //   builder: (context, Box box, _) {
              //     return Pref.isPremium == false
              //         ? button(
              //             lable: languageController.translate(
              //               'upgrade_to_premium',
              //             ),
              //             textColor: Colors.white,
              //             onTap: () {
              //               Get.to(const SubscriptionScreen());
              //             },
              //           )
              //         : Container();
              //   },
              // ),
              SizedBox(height: Get.height * 0.04),
            ],
          ),
        ),
      ),
      body: _buildMapsWidget(),
    );
  }

  void _showContactOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Wrap(
          children: [
            if (Pref.settingsModel.whatsapp!.isNotEmpty)
              ListTile(
                leading: const Icon(MingCuteIcons.mgc_whatsapp_line),
                title: const Text('Whatsapp'),
                onTap: () {
                  Navigator.pop(context);
                  Open.browser(url: Pref.settingsModel.whatsapp.toString());
                },
              ),
            if (Pref.settingsModel.telegram!.isNotEmpty)
              ListTile(
                leading: const Icon(MingCuteIcons.mgc_telegram_line),
                title: const Text('Telegram'),
                onTap: () {
                  Navigator.pop(context);
                  Open.browser(url: Pref.settingsModel.telegram.toString());
                },
              ),
            if (Pref.settingsModel.email!.isNotEmpty)
              ListTile(
                leading: const Icon(MingCuteIcons.mgc_mail_line),
                title: const Text('Mail'),
                onTap: () {
                  Navigator.pop(context);
                  Open.mail(
                    toAddress: 'shantkhankk@gmail.com',
                    subject: "${Pref.settingsModel.name} Support",
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildMapsWidget() {
    return Stack(
      children: [
        //  Image.asset("assets/images/logo.png"),
        // Obx(
        //   () => background_animation(
        //     assets: _controller.vpnState.value == VpnEngine.vpnConnected
        //         ? "assets/lottie/connected.json"
        //         : "assets/lottie/map.json",
        //   ),
        // ),
        GetBuilder<HomeController>(
          builder: (controller) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Get.to(() => const LocationScreen()),
                  child: Container(
                    decoration: BoxDecoration(
                      color: controller.getButtonColor.withOpacity(.1),
                      border: Border.all(
                        color: controller.getButtonColor.withOpacity(.3),
                      ),
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: Get.width * .04,
                      vertical: Get.height * 0.01,
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 0,
                    ),
                    child: Row(
                      children: [
                        if (controller.vpn.value.countryLong.isNotEmpty)
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: CountryFlag.fromCountryCode(
                              controller.vpn.value.countryShort.toLowerCase(),
                            ),
                          ),

                        if (controller.vpn.value.countryLong.isEmpty)
                          const Icon(
                            Icons.vpn_lock_outlined,
                            size: 30,
                            color: Colors.white,
                          ),

                        const SizedBox(width: 10),

                        Text(
                          controller.vpn.value.countryLong.isEmpty
                              ? languageController.translate('select_location')
                              : controller.vpn.value.countryLong,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        //for covering available spacing
                        const Spacer(),

                        //icon
                        const Icon(
                          Icons.arrow_forward_outlined,
                          color: Colors.white,
                          size: 25,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: Get.height * 0.10),

                SizedBox(height: Get.height * 0.03),
                Column(
                  children: [
                    Semantics(
                      button: true,
                      child: GestureDetector(
                        onTap: () async {
                          bool isInternet = await checkInternetConnection();
                          if (isInternet) {
                            controller.connectToVpn(vpnModel: Pref.vpn);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xff212121),
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _controller.getButtonColor.withOpacity(.3),
                            ),
                            child: Container(
                              width: Get.height * .14,
                              height: Get.height * .14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _controller.getButtonColor,
                              ),
                              child: Center(
                                child: Text(
                                  "X",
                                  style: TextStyle(
                                    fontSize: 100,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: () async {
                        bool isInternet = await checkInternetConnection();
                        if (isInternet) {
                          controller.connectToVpn(vpnModel: Pref.vpn);
                        }
                      },
                      child: Obx(() {
                        final isConnected =
                            controller.vpnState.value == VpnEngine.vpnConnected;

                        return Text(
                          isConnected ? "Connected" : "Tap To Continue",
                          style: TextStyle(
                            color: isConnected ? Colors.green : Colors.grey,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff3A3A4D).withOpacity(0.5),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: [
                              const Icon(
                                MingCuteIcons.mgc_arrow_down_line,
                                size: 20,
                                color: textSecondry,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                languageController.translate('download'),
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  color: textSecondry,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              getFileSizeString(
                                bytes: int.parse(
                                  controller.v2rayStatus.value.downloadSpeed
                                      .toString(),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade50,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff3A3A4D).withOpacity(0.5),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: [
                              const Icon(
                                MingCuteIcons.mgc_arrow_up_line,
                                size: 20,
                                color: textSecondry,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${languageController.translate('upload')}  ',
                                style: const TextStyle(
                                  fontSize: 14.0,
                                  color: textSecondry,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              getFileSizeString(
                                bytes: int.parse(
                                  controller.v2rayStatus.value.uploadSpeed
                                      .toString(),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade50,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Spacer(),

                SizedBox(height: Get.height * 0.03),

                SizedBox(height: Get.height * 0.03),
              ],
            );
          },
        ),
      ],
    );
  }
}
