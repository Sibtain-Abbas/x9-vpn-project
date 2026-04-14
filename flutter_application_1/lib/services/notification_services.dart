import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class NotifyHelper {
  // FirebaseMessaging messaging = FirebaseMessaging.instance;

  // FirebaseServices services = FirebaseServices();
  initializeNotification() async {
    // FirebaseMessaging.instance.subscribeToTopic("v2ray_vpn");
    AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
    AwesomeNotifications().initialize(
        'resource://drawable/ic_launcher',
        [
          NotificationChannel(
            channelGroupKey: 'basic_tests',
            channelKey: 'firebase',
            channelName: 'Basic notifications',
            channelDescription: 'Notification channel for basic tests',
            defaultColor: Color.fromARGB(255, 35, 19, 10),
            ledColor: Colors.white,
            defaultRingtoneType: DefaultRingtoneType.Notification,
            importance: NotificationImportance.Max,
          ),
          NotificationChannel(
            channelKey: 'vpn_channel',
            channelName: 'VPN Notifications',
            channelDescription: 'VPN Background Alerts',
            importance: NotificationImportance.High,
            defaultColor: Colors.blue,
            ledColor: Colors.white,
            enableVibration: true,
          )
        ],
        debug: true);
    // NotificationSettings settings = await messaging.requestPermission(
    //   alert: true,
    //   announcement: true,
    //   badge: true,
    //   carPlay: false,
    //   criticalAlert: false,
    //   provisional: false,
    //   sound: true,
    // );

    // if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    //   print('User granted permission');
    // } else if (settings.authorizationStatus ==
    //     AuthorizationStatus.provisional) {
    //   print('User granted provisional permission');
    // } else {
    //   print('User declined or has not accepted permission');
    // }
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: (ReceivedAction receivedAction) {
        return onActionReceivedMethod(receivedAction);
      },
      onNotificationDisplayedMethod:
          (ReceivedNotification receivedNotification) {
        return onNotificationDisplayedMethod(receivedNotification);
      },
      onDismissActionReceivedMethod: (ReceivedAction receivedAction) {
        return onDismissActionReceivedMethod(receivedAction);
      },
    );

    //_streamNotification();
  }

  // void _streamNotification() {
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     RemoteNotification? notification = message.notification;

  //     AwesomeNotifications().createNotification(
  //       content: NotificationContent(
  //         id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
  //         channelKey: 'firebase',
  //         icon: 'resource://drawable/ic_launcher',
  //         title: notification?.title ?? 'Default Title',
  //         body: notification?.body ?? 'Default Body',
  //         locked: true,
  //         displayOnBackground: true,
  //         wakeUpScreen: true,
  //         displayOnForeground: true,
  //       ),
  //     );
  //   });
  // }

  Future<void> onNotificationDisplayedMethod(
      ReceivedNotification notification) async {}

  Future<void> onActionReceivedMethod(ReceivedAction notification) async {
    // if (notification.channelKey == 'firebase') {
    //   Get.to(const NotificationScreen());
    // }
  }

  Future<void> onDismissActionReceivedMethod(
      ReceivedAction receivedAction) async {
    // Your code goes here
  }
}
