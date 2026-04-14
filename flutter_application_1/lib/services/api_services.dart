import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:vpn_app/helpers/ad_helper.dart';
import 'package:vpn_app/helpers/config.dart';
import 'package:vpn_app/helpers/my_dialogs.dart';
import 'package:vpn_app/helpers/pref.dart';
import 'package:vpn_app/models/faq_model.dart';
import 'package:vpn_app/models/ip_details.dart';
import 'package:vpn_app/models/settings_model.dart';
import 'package:vpn_app/models/user_model.dart';
import 'package:vpn_app/models/vpn.dart';
import '../controllers/home_controller.dart';

class APIs extends GetxController {
  RxBool loading = false.obs;
  String token = Pref.token;
  List<Vpn> vpnList = [];
  List<FAQModel> faqList = [];
  HomeController homeController = Get.put(HomeController());

  static Future<void> getIPDetails({required Rx<IPDetails> ipData}) async {
    try {
      final res = await http.get(Uri.parse('http://ip-api.com/json/'));
      final data = jsonDecode(res.body);
      log(data.toString());
      ipData.value = IPDetails.fromJson(data);
    } catch (e) {
      MyDialogs.error(msg: e.toString());
      log('\ngetIPDetailsE: $e');
    }
  }

  static Future<String> getPublicIpAddress() async {
    try {
      final response = await http.get(Uri.parse('http://ip-api.com/json/'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final String ipAddress = data['query'];
        return ipAddress;
      } else {
        return '';
      }
    } catch (_) {
      return '';
    }
  }

  Future<String> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor.toString();
    } else if (Platform.isWindows) {
      WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
      return windowsInfo.deviceId;
    } else if (Platform.isMacOS) {
      MacOsDeviceInfo macInfo = await deviceInfo.macOsInfo;
      return macInfo.systemGUID.toString();
    } else if (Platform.isLinux) {
      LinuxDeviceInfo linuxInfo = await deviceInfo.linuxInfo;
      return linuxInfo.machineId.toString();
    } else {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    }
  }

  Future<String> getDeviceName() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.model.toString();
    } else if (Platform.isWindows) {
      WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
      return windowsInfo.userName;
    } else if (Platform.isMacOS) {
      MacOsDeviceInfo macInfo = await deviceInfo.macOsInfo;
      return macInfo.computerName.toString();
    } else if (Platform.isLinux) {
      LinuxDeviceInfo linuxInfo = await deviceInfo.linuxInfo;
      return linuxInfo.name.toString();
    } else {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.model;
    }
  }

  Future<void> defaultServer() async {
    print("aaya");
    if (homeController.vpn.value.id.isEmpty || Pref.vpn.id.isEmpty) {
      print("nhi aaya");
      try {
        loading.value = true;
        update();

        final response = await http.get(
          Uri.parse('${Config.apiUrl}/server/free'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as List<dynamic>;
          final filteredData = data
              .where(
                (vpn) =>
                    vpn['server_type'] == 'Vless' ||
                    vpn['server_type'] == 'Vmess' ||
                    vpn['server_type'] == 'Trojan' ||
                    vpn['server_type'] == 'Shadowsocks',
              )
              .toList();
          if (filteredData.isNotEmpty) {
            Vpn model = Vpn.fromJson(filteredData[0] as Map<String, dynamic>);
            Pref.vpn = model;
            homeController.vpn.value = model;
            loading.value = false;
            update();
          } else {
            print('No servers found in response.');
            loading.value = false;
            update();
          }
        } else {
          print('Request failed with status: ${response.statusCode}');
        }
      } catch (e) {
        print('Error fetching default server: $e');
      } finally {
        loading.value = false;
        update();
      }
    }
  }

  Future<void> loadData() async {
    try {
      loading.value = true;
      update();

      http.Response response = await http.get(
        Uri.parse('${Config.apiUrl}/setting-data'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        print(data);

        if (data.isNotEmpty) {
          SettingsModel model = SettingsModel.fromJson(data);
          Pref.settingsModel = model;
          loading.value = false;
          if (Pref.isIntro == false) {
            Pref.availableTime = model.freeTime!;

            Pref.isIntro = true;
            update();
          }
          update();
        } else {
          Get.snackbar('Error', 'No data found in response.');
          print('No data found in response.');
          loading.value = false;
          update();
        }
      } else {
        print('Request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching default server: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> loadServers() async {
    try {
      loading.value = true;
      update();

      http.Response response = await http.get(
        Uri.parse('${Config.apiUrl}/server/all'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        print(data);
        final filteredData = data
            .where(
              (vpn) =>
                  vpn['server_type'] == 'Vless' ||
                  vpn['server_type'] == 'Vmess' ||
                  vpn['server_type'] == 'Trojan' ||
                  vpn['server_type'] == 'Shadowsocks',
            )
            .toList();

        vpnList = filteredData.map((vpn) => Vpn.fromJson(vpn)).toList();

        loading.value = false;
        update();
      } else {
        loading.value = false;
        vpnList = [];
        update();
        print('Request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      loading.value = false;
      vpnList = [];
      update();
      print('Error loading servers: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> subscriptionSuccess({
    required String userId,
    required String productId,
    required String paymentId,
    required String plan,
    required String mathord,
    required String duration,
    required String price,
    required String priceType,
  }) async {
    loading.value = true;
    update();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(Config.apiUrl + 'user-subscriptionn'),
    );
    // Add Bearer token to the headers
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type':
          'application/json', // Optional: adjust based on your backend
    });
    request.fields.addAll({
      'user_id': userId,
      'order_id': productId,
      'payment_id': paymentId,
      'plan_id': paymentId,
      'title': plan,
      'duration': duration,
      'price': price,
      'discount_price': price,
      'payment_method': mathord,
      'active': '1',
      'price_type': priceType,
      'payment_status': "success",
    });

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
      var body = await response.stream.bytesToString();

      final data = jsonDecode(body) as Map<String, dynamic>;
      print(data);
      if (data['type'] == "success") {
        Pref.isPremium = true;
        MyDialogs.success(msg: 'You are subscribed user now...');
        checkSubscription();
        loading.value = false;
        update();
      }
    } else {
      print(response.reasonPhrase);
      print('Request failed with status: ${response.statusCode}');
      loading.value = false;
      MyDialogs.error(msg: 'Subscription failed');
      update();
    }
    Get.back();
  }

  Future<void> storeDataUage() async {
    if (Pref.isLoggedIn == false) {
      return;
    }

    try {
      loading.value = true;
      update();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(Config.apiUrl + 'save-data'),
      );

      // Add Bearer token to the headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type':
            'application/json', // Optional: adjust based on your backend
      });
      request.fields.addAll({
        'user_id': Pref.userModel.id.toString(),
        'data_use': Pref.totalDataUsage.toString(),
        'time_duration': Pref.totalConnectionTime.toString(),
      });

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var body = await response.stream.bytesToString();

        final data = jsonDecode(body) as Map<String, dynamic>;
        print(data);
        if (data['type'] == "success") {
          loading.value = false;
          update();
        }
      } else {
        print(response.reasonPhrase);
        print('Request failed with status: ${response.statusCode}');
        loading.value = false;
        update();
      }
    } catch (e) {
      print('Error save data to server: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> submitFeedback({
    required String title,
    required String description,
  }) async {
    loading.value = true;
    update();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(Config.apiUrl + 'add-feed-back'),
    );
    request.fields.addAll({
      'user_id': Pref.userModel.id.toString(),
      'title': title,
      'description': description,
    });

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      var body = await response.stream.bytesToString();

      final data = jsonDecode(body) as Map<String, dynamic>;
      print(data);
      if (data['type'] == "success") {
        Get.back();
        loading.value = false;
        update();
        MyDialogs.success(msg: 'Feedback submitted successfully');
      }
    } else {
      print(response.reasonPhrase);
      print('Request failed with status: ${response.statusCode}');
      loading.value = false;
      Get.back();
      update();
      MyDialogs.error(msg: 'Feedback submission failed');
    }
  }

  Future<void> loadFAQ() async {
    try {
      loading.value = true;
      update();

      http.Response response = await http.get(
        Uri.parse(Config.apiUrl + 'get-faq'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        print(data);

        faqList.assignAll(
          data.map((faq) => FAQModel.fromJson(faq)).toList(),
        ); // Correctly update RxList

        loading.value = false;
        update();
      } else {
        faqList.clear();
        update();
        print('Request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      faqList.clear();
      update();
      print('Error loading FAQ: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> checkSubscription() async {
    if (Pref.isLoggedIn == false) {
      return;
    }
    print('user id: ${Pref.userModel.id}');
    try {
      loading.value = true;
      update();

      http.Response response = await http.get(
        Uri.parse(Config.apiUrl + 'users/${Pref.userModel.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        print(data);

        if (data["status"] == 0) {
          Pref.userModel = UserModel.fromJson(data);
          Pref.isPremium = Pref.userModel.isSubscribed!;
          Pref.totalDataUsage = data['data_use'] ?? Pref.totalDataUsage;
          Pref.totalConnectionTime =
              data['time_duration'] ?? Pref.totalConnectionTime;
          update();
        }

        loading.value = false;
        update();
      } else {
        print('Request failed with status: ${response.statusCode}');
        loading.value = false;
        Pref.isPremium = false;
        update();
      }
    } catch (e) {
      print('Error fetching default server: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  Future<void> updateUserStatus({required bool active}) async {
    if (Pref.isLoggedIn == false) {
      return;
    }

    try {
      loading.value = true;
      update();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(Config.apiUrl + 'user-active'),
      );
      // Add Bearer token to the headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Content-Type':
            'application/json', // Optional: adjust based on your backend
      });
      request.fields.addAll({
        'user_id': Pref.userModel.id.toString(),
        'active': active ? '1' : '0',
      });

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var body = await response.stream.bytesToString();

        final data = jsonDecode(body) as Map<String, dynamic>;
        print(data);
        if (data['type'] == "success") {
          loading.value = false;
          update();
        }
      } else {
        print(response.reasonPhrase);
        print('Request failed with status: ${response.statusCode}');
        loading.value = false;
        update();
      }
    } catch (e) {
      print('Error save data to server: $e');
    } finally {
      loading.value = false;
      update();
    }
  }

  // Future<void> deviceStatus() async {
  //   String deviceId = await APIs().getDeviceId();
  //   String deviceName = await APIs().getDeviceName();
  //   if (Pref.isLoggedIn == true) {
  //     return;
  //   }
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${Config.apiUrl}device-subscription'),
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode({
  //         'data_use': Pref.totalDataUsage,
  //         'time_duration': Pref.totalConnectionTime,
  //         'device_id': deviceId,
  //         'device_name': deviceName
  //       }),
  //     );
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       print(data);
  //       // Store user data and token
  //       Pref.isFreePremium = data['isSubscribed'] as bool;
  //       if (data['isSubscribed'] == false && Pref.isLoggedIn == false) {
  //         MyDialogs()
  //             .signupDailog(context: Get.context!, controller: Get.find());
  //       }
  //       update();
  //     } else {
  //       print('Request failed with status: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Request failed with status: ${e.toString()}');
  //   }
  // }

  @override
  void onInit() {
    loadData();
    defaultServer();
    checkSubscription();
    // deviceStatus();
    super.onInit();
  }
}