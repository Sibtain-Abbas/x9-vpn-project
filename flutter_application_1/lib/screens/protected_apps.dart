import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:lottie/lottie.dart';

import '../controllers/laungage_controller.dart';
import '../helpers/pref.dart';

class ProtectedApps extends StatefulWidget {
  const ProtectedApps({Key? key}) : super(key: key);

  @override
  State<ProtectedApps> createState() => _ProtectedAppsState();
}

class _ProtectedAppsState extends State<ProtectedApps> {
  bool _loading = false;

  final LanguageController languageController = Get.put(LanguageController());

  //The selected apps for pass to blackhole vpn

  List<String> _selectedApps = <String>[];
  List<AppInfo> appList = [];

  @override
  void initState() {
    getInstalledApps();

    super.initState();
  }

  Future<void> getInstalledApps() async {
    _loading = true;
    List<AppInfo> installedApps = await InstalledApps.getInstalledApps();

    appList = installedApps.toList();
    getAllowedApps();
  }

  Future<void> getAllowedApps() async {
    List<String> allowedApp = Pref.allowedApps;
    _selectedApps = allowedApp;

    _loading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          languageController.translate('protected_apps'),
          style: Get.theme.textTheme.bodyMedium!
              .copyWith(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        leadingWidth: 80,
        centerTitle: true,
        backgroundColor: Get.theme.scaffoldBackgroundColor,
      ),
      bottomNavigationBar: Container(
        alignment: Alignment.topCenter,
        height: Get.height * 0.10,
        child: GestureDetector(
          onTap: () async {
            Pref.allowedApps = _selectedApps;

            Get.back();
          },
          child: Container(
            alignment: Alignment.center,
            width: Get.width,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            height: Get.height * 0.07,
            decoration: const BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.all(Radius.circular(10))),
            child: Text(
              languageController.translate('save'),
              textAlign: TextAlign.center,
              style: Get.theme.textTheme.bodyMedium!.copyWith(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          if (_loading == true) _loadingWidget(),
          ListView.builder(
            itemCount: appList.length,
            itemBuilder: (context, index) {
              final appName = appList[index];

              if (_loading == true) {
                return _loadingWidget();
              }

              return SwitchListTile(
                title: Text(appName.name.toString()),
                activeColor: Colors.blue,
                value: !_selectedApps.contains(appName.packageName),
                onChanged: (bool value) {
                  if (value) {
                    setState(() {
                      _selectedApps.remove(appName.packageName.toString());
                    });
                  } else {
                    setState(() {
                      _selectedApps.add(appName.packageName.toString());
                    });
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }

  _loadingWidget() => SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //lottie animation
            LottieBuilder.asset('assets/lottie/loading.json',
                width: Get.width * .7),

            //text
            Text(
              languageController.translate('loading_apps'),
              style: Get.theme.textTheme.bodyMedium!.copyWith(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            )
          ],
        ),
      );
}
