import 'package:get/get.dart';
import 'package:ming_cute_icons/ming_cute_icons.dart';
import 'package:open_share_plus/open.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter/material.dart';
import 'package:vpn_app/Widgets/button_widget.dart';

import '../controllers/laungage_controller.dart';
import '../helpers/constants.dart';
import '../helpers/my_dialogs.dart';
import '../helpers/pref.dart';
import '../services/api_services.dart';
import '../services/revenucat_services.dart';
import 'signin_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Package? _selectedPackage;
  List<Offering>? offering;
  final LanguageController languageController = Get.put(LanguageController());
  @override
  void initState() {
    initOffering();
    super.initState();
  }

  Future<void> initOffering() async {
    offering = await RevenueCateServices.configureSDK();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        iconTheme: Theme.of(context).iconTheme,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: secondry,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    MingCuteIcons.mgc_diamond_2_line,
                    color: primery,
                    size: 40,
                  ),
                ),
              ],
            ),
            SizedBox(height: Get.height * 0.02),
            Text(
              "upgrade_to_premium".tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Get.height * 0.02),
            Container(
              decoration: BoxDecoration(
                color: secondry,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        color: secondry,
                      ),
                      child: const Icon(Icons.block),
                    ),
                    title: Text(languageController.translate('no_ads')),
                    subtitle: Text(languageController.translate('enjoy_ads')),
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        color: secondry,
                      ),
                      child: const Icon(Icons.rocket_launch),
                    ),
                    title: Text(languageController.translate('fast')),
                    subtitle: Text(
                      languageController.translate('increase_connection_speed'),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        color: secondry,
                      ),
                      child: const Icon(MingCuteIcons.mgc_earth_2_line),
                    ),
                    title: Text(languageController.translate('all_servers')),
                    subtitle: Text(
                      languageController.translate(
                        'access_all_server_worldwide',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: Get.height * 0.05),
            if (Pref.isPremium == true) ...[
              Text(
                languageController.translate('subscription_active'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(height: 20),
              Text(
                "${languageController.translate('expiry_date')}\n" +
                    Pref.userModel.expireDate.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Divider(height: 20),
            ],
            if (offering == null)
              Text(
                languageController.translate('subscription_des'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            if (Pref.isPremium == false && offering != null)
              Column(
                children: [
                  ListView.builder(
                    itemCount: offering!.length,
                    shrinkWrap: true,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) {
                      var offeringList = offering![index].availablePackages;

                      return ListView.builder(
                        itemCount: offeringList.length,
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemBuilder: (BuildContext context, int index) {
                          var myProductList = offeringList[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            decoration: BoxDecoration(
                              color: _selectedPackage != myProductList
                                  ? secondry
                                  : primery,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(5),
                              ),
                            ),
                            child: ListTile(
                              horizontalTitleGap: 5,
                              leading: _selectedPackage != myProductList
                                  ? Icon(
                                      Icons.circle_outlined,
                                      color: Color(0xff4A4A61),
                                    )
                                  : Icon(
                                      Icons.circle_outlined,
                                      color: Colors.white,
                                    ),
                              onTap: () {
                                setState(() {
                                  _selectedPackage = myProductList;
                                  print(
                                    _selectedPackage!
                                        .presentedOfferingContext
                                        .offeringIdentifier,
                                  );
                                });
                              },
                              title: Text(
                                myProductList
                                    .presentedOfferingContext
                                    .offeringIdentifier,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: _buildPackageDescription(myProductList),
                              trailing: Text(
                                myProductList.storeProduct.priceString,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  button(
                    lable:
                        "continue".tr +
                        " ${_selectedPackage != null ? _selectedPackage!.storeProduct.priceString : ''}",
                    buttonColor: _selectedPackage != null ? primery : secondry,
                    borderColor: _selectedPackage != null ? primery : secondry,
                    onTap: () async {
                      if (Pref.isLoggedIn == true) {
                        if (_selectedPackage != null) {
                          try {
                            PurchaseResult purchaseResult =
                                await Purchases.purchasePackage(
                                  _selectedPackage!,
                                );

                            APIs().subscriptionSuccess(
                              userId: Pref.userModel.id.toString(),
                              productId:
                                  _selectedPackage!.storeProduct.identifier,
                              paymentId:
                                  purchaseResult.customerInfo.originalAppUserId,
                              plan: _selectedPackage!
                                  .storeProduct
                                  .defaultOption!
                                  .billingPeriod!
                                  .unit
                                  .name,
                              duration: _buildPackageDuration(
                                _selectedPackage!,
                              ),
                              mathord: "Revenuecat",
                              priceType: _selectedPackage!
                                  .storeProduct
                                  .defaultOption!
                                  .billingPeriod!
                                  .unit
                                  .name,
                              price: _selectedPackage!.storeProduct.priceString,
                            );
                          } catch (e) {
                            print(e);
                          }

                          setState(() {});
                        } else {
                          MyDialogs.error(
                            msg: 'Please select plan to continue',
                          );
                        }
                      } else {
                        Get.to(const SignInScreen());
                      }
                    },
                  ),
                  SizedBox(height: Get.height * 0.02),
                  InkWell(
                    onTap: () {
                      RevenueCateServices().restorePurchases();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          MingCuteIcons.mgc_refresh_2_line,
                          color: Colors.blue,
                          size: 20,
                        ),
                        SizedBox(width: Get.width * 0.01),
                        Text(
                          languageController.translate('restore_purchase'),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Get.height * 0.03),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      InkWell(
                        onTap: () {
                          Open.browser(
                            url: Pref.settingsModel.privacyPolicy.toString(),
                          );
                        },
                        child: Text(
                          languageController.translate('privacy_policy'),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Open.browser(
                            url: Pref.settingsModel.termsCondition.toString(),
                          );
                        },
                        child: Text(
                          languageController.translate('terms_of_use'),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            SizedBox(height: Get.height * 0.05),
          ],
        ),
      ),
    );
  }

  _buildPackageDescription(Package package) {
    String packageType = '';
    if (package.packageType == PackageType.custom) packageType = 'Per Month';
    if (package.packageType == PackageType.weekly) packageType = 'Weekly';
    if (package.packageType == PackageType.monthly) packageType = 'Monthly';
    if (package.packageType == PackageType.threeMonth) packageType = '3 Months';
    if (package.packageType == PackageType.sixMonth) packageType = '6 Months';
    if (package.packageType == PackageType.annual) packageType = 'Annual';

    String packageName = packageType + ' ';

    return Text(
      packageName,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    );
  }

  _buildPackageTitle(Package package) {
    String packageType = '';
    if (package.packageType == PackageType.custom)
      packageType =
          '${package.storeProduct.defaultOption!.billingPeriod!.unit.name}';
    if (package.packageType == PackageType.weekly) packageType = 'Weekly';
    if (package.packageType == PackageType.monthly) packageType = 'Monthly';
    if (package.packageType == PackageType.threeMonth) packageType = '3 Months';
    if (package.packageType == PackageType.sixMonth) packageType = '6 Months';
    if (package.packageType == PackageType.annual) packageType = 'Annual';

    String title = packageType;

    return title;
  }

  String _buildPackageDuration(Package package) {
    int duration = 0;
    if (package.storeProduct.defaultOption!.billingPeriod!.unit.name ==
        PeriodUnit.day.name) {
      duration = package.storeProduct.defaultOption!.billingPeriod!.value;
    }
    if (package.storeProduct.defaultOption!.billingPeriod!.unit.name ==
        PeriodUnit.month.name) {
      duration = package.storeProduct.defaultOption!.billingPeriod!.value * 30;
    }
    if (package.storeProduct.defaultOption!.billingPeriod!.unit.name ==
        PeriodUnit.week.name) {
      duration = package.storeProduct.defaultOption!.billingPeriod!.value * 7;
    }
    if (package.storeProduct.defaultOption!.billingPeriod!.unit.name ==
        PeriodUnit.year.name) {
      duration = package.storeProduct.defaultOption!.billingPeriod!.value * 365;
    }

    return duration.toString();
  }
}
