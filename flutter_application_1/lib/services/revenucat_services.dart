import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../helpers/my_dialogs.dart';
import '../helpers/pref.dart';

class RevenueCateServices {
  static Future<void> initSubscription() async {
    PurchasesConfiguration? configuration;
    if (Platform.isAndroid) {
      configuration = PurchasesConfiguration(
          Pref.settingsModel.androidRevenuecatId.toString());
    } else {
      configuration = PurchasesConfiguration(
          Pref.settingsModel.appleRevenuecatId.toString());
    }

    await Purchases.configure(configuration);
  }

  static Future<List<Offering>?> configureSDK() async {
    await Purchases.setLogLevel(LogLevel.debug);

    await initSubscription();

    try {
      Offerings? offerings = await Purchases.getOfferings();
      if (offerings.current == null ||
          offerings.current!.availablePackages.isEmpty) {
        //return ;
        MyDialogs.error(msg: "No offerings available");
      }
      // log(offerings.all.toString());
      List<Offering> offeringsList = offerings.all.values.toList();
      return offeringsList;
    } on PlatformException catch (e) {
      print(e);
    }
  }

  static void getCustomerInfo() async {
    await initSubscription();
    try {
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      print(customerInfo);
      // access latest customerInfo
    } on PlatformException catch (e) {
      print(e);
    }
  }

  void restorePurchases() async {
    try {
      CustomerInfo customerInfo = await Purchases.restorePurchases();
      print("Restore Purchase");
      print(customerInfo);
      MyDialogs.success(msg: 'Restore Purchases Success');
    } catch (e) {
      MyDialogs.error(msg: 'Restore purchases failed');
    }
  }
}
