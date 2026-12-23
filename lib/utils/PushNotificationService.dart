// import 'dart:io';
//
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:http/http.dart' as http;
// import 'package:path_provider/path_provider.dart';
// import 'package:pristine_andaman_driver/DrawerPages/Home/offline_page.dart';
// import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
// import 'package:pristine_andaman_driver/utils/common.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'constant.dart';
//
// FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();
// FirebaseMessaging messaging = FirebaseMessaging.instance;
//
// Future<void> backgroundMessage(RemoteMessage message) async {
//   /* var data = message.notification!;
//   var title = data.title.toString();
//   var body = data.body.toString();
//   var test = message.data;
//   print(test['Booking_id']);
//   generateImageNotication(title, body, image, test['Booking_id'], test['Booking_id']);*/
//   /*await Firebase.initializeApp();
//
//   print("Handling a background message: ${message.messageId}");
//
//   // Use this method to automatically convert the push data, in case you gonna use our data standard
//   AwesomeNotifications().createNotificationFromJsonData(message.data);
//   Map<String, dynamic> notificationAdapter = {
//     NOTIFICATION_CHANNEL_KEY: 'high_importance_channel',
//     NOTIFICATION_ID: message.messageId,
//     NOTIFICATION_TITLE: message.notification!.title.toString(),
//     NOTIFICATION_BODY: message.notification!.body.toString() ,
//     NOTIFICATION_LAYOUT:'Default',
//     NOTIFICATION_BUTTONS:[
//       NotificationActionButton(key: "Reject", label: "Reject",buttonType: ActionButtonType.Default),
//       NotificationActionButton(key: "Accept", label: "Accept",buttonType: ActionButtonType.Default)
//     ],
//   };
//   AwesomeNotifications().createNotificationFromJsonData(notificationAdapter);
//   print(message.notification?.title);*/
// }
//
// class PushNotificationService {
//   BuildContext context;
//   ValueChanged onResult;
//   PushNotificationService({required this.context, required this.onResult});
//
//   Future initialise() async {
//     await messaging.requestPermission();
//
//     await FirebaseMessaging.instance
//         .setForegroundNotificationPresentationOptions(
//       alert: true,
//       sound: true,
//       badge: true,
//     );
//
//     await App.init();
//     iOSPermission();
//     messaging.getToken().then((token) async {
//       print('PrintDajhgjhjhkhkvhkhkhkhkhta:_____${fcmToken}______');
//       fcmToken = token;
//       onResult("yes");
//     });
//
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('ic_launcher');
//     final DarwinInitializationSettings initializationSettingsIOS =
//     DarwinInitializationSettings();
//     final DarwinInitializationSettings initializationSettingsMacOS =
//     DarwinInitializationSettings();
//     final InitializationSettings initializationSettings =
//         InitializationSettings(
//             android: initializationSettingsAndroid,
//             iOS: initializationSettingsIOS,
//             macOS: initializationSettingsMacOS);
//     // flutterLocalNotificationsPlugin.initialize(initializationSettings,
//     //     onSelectNotification: (String? payload) async {
//     //   Navigator.pushAndRemoveUntil(
//     //       context,
//     //       MaterialPageRoute(
//     //           builder: (context) => OfflinePage(payload.toString())),
//     //       (route) => false);
//     // });
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       App.localStorage.setBool("notStatus", true);
//       notificationStatus = App.localStorage.getBool("notStatus")!;
//       print("0k" + message.toString());
//       var data = message.notification!;
//       var title = data.title.toString();
//       var body = data.body.toString();
//       var test = message.data;
//       print(test['Booking_id']);
//       bookingId = "";
//
//       if (test['Booking_id'] != null) {
//         bookingId = test['Booking_id'];
//         print('mkmkmkmk111');
//       }
//       if (title.toString().contains("update")) {
//         print('mkmkmkmk222');
//
//         onResult("update");
//       } else if (title.toString().contains("cancelled")) {
//         print('mkmkmkmk333');
//
//         onResult("cancelled");
//       } else {
//         print('mkmkmkmk444');
//
//         onResult(bookingId.toString());
//       }
//
// /*       if(bookingId==""){
//         bookingId = test['Booking_id'];
//         print("oka.........y${bookingId}");
//         onResult(bookingId);
//          Navigator.pushAndRemoveUntil(
//             context,
//             MaterialPageRoute(
//                 builder: (context) => OfflinePage(test['Booking_id'])),
//                 (route) => false);
//       }else{
//         if(bookingId==test['Booking_id']){
//           print("no");
//         }else{
//           bookingId = test['Booking_id'];
//           onResult(bookingId);
//         }
//       }*/
//       print(test);
//       var image = message.data['image'] ?? '';
//       print(image);
//       var type = message.data['type'] ?? '';
//       var id = '';
//       id = message.data['type_id'] ?? '';
//       if (image != null && image != 'null' && image != '') {
//         generateImageNotication(title, body, image, type, bookingId);
//       } else {
//         generateSimpleNotication(
//             title,
//             body,
//             type,
//             bookingId.toString() != "null" && bookingId != ""
//                 ? bookingId
//                 : "123");
//         // createSimpleNotication(title, body, type, id, test);
//       }
//     });
//
//     messaging.getInitialMessage().then((RemoteMessage? message) async {
//       await Future.delayed(Duration.zero);
//     });
//
//     FirebaseMessaging.onBackgroundMessage(backgroundMessage);
//
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       var test = message.data;
//       print('data---->${test}');
//       bookingId = test['Booking_id'];
//       if (test['booking_type'] == 'current') {
//         onResult(bookingId);
//       }
//
//       //onResult(bookingId);
//     });
//   }
//
//   void iOSPermission() async {
//     await messaging.setForegroundNotificationPresentationOptions(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//   }
// }
//
// Future<dynamic> myForgroundMessageHandler(RemoteMessage message) async {
//   return Future<void>.value();
// }
//
// Future<String> _downloadAndSaveImage(String url, String fileName) async {
//   var directory = await getApplicationDocumentsDirectory();
//   var filePath = '${directory.path}/$fileName';
//   var response = await http.get(Uri.parse(url));
//
//   var file = File(filePath);
//   await file.writeAsBytes(response.bodyBytes);
//   return filePath;
// }
//
// Future<void> generateImageNotication(
//     String title, String msg, String image, String type, String id) async {
//   var largeIconPath = await _downloadAndSaveImage(image, 'largeIcon');
//   var bigPicturePath = await _downloadAndSaveImage(image, 'bigPicture');
//   var bigPictureStyleInformation = BigPictureStyleInformation(
//       FilePathAndroidBitmap(bigPicturePath),
//       hideExpandedLargeIcon: true,
//       contentTitle: title,
//       htmlFormatContentTitle: true,
//       summaryText: msg,
//       htmlFormatSummaryText: true);
//   var androidPlatformChannelSpecifics = AndroidNotificationDetails(
//       'high_importance_channel', 'big text channel name',
//       channelDescription: 'big text channel description',
//       sound: RawResourceAndroidNotificationSound('test'),
//       playSound: true,
//       enableVibration: true,
//       largeIcon: FilePathAndroidBitmap(largeIconPath),
//       styleInformation: bigPictureStyleInformation);
//   var platformChannelSpecifics =
//       NotificationDetails(android: androidPlatformChannelSpecifics);
//   await flutterLocalNotificationsPlugin
//       .show(0, title, msg, platformChannelSpecifics, payload: id);
// }
//
// Future<void> generateSimpleNotication(
//     String title, String msg, String type, String id) async {
//   print("yehuyibaat");
//   var androidPlatformChannelSpecifics = AndroidNotificationDetails(
//       'default_notification_channel', 'High Importance Notifications',
//       channelDescription: 'your channel description',
//       importance: Importance.max,
//       priority: Priority.max,
//       playSound: true,
//       enableVibration: true,
//       enableLights: true,
//       color: const Color.fromARGB(255, 255, 0, 0),
//       ledColor: const Color.fromARGB(255, 255, 0, 0),
//       ledOnMs: 1000,
//       ledOffMs: 500,
//       styleInformation: BigTextStyleInformation("", htmlFormatBigText: true),
//       sound: RawResourceAndroidNotificationSound('test'),
//       ticker: 'ticker');
//
//   var iosDetail = DarwinNotificationDetails();
//   print(title);
//   print(msg);
//
//   var platformChannelSpecifics = NotificationDetails(
//       android: androidPlatformChannelSpecifics, iOS: iosDetail);
//   await flutterLocalNotificationsPlugin
//       .show(0, title, msg, platformChannelSpecifics, payload: id);
// }
//
// Future<void> createSimpleNotication(
//     String title, String msg, String type, String id, var data1) async {
//   print(data1);
// /*  List<NotificationActionButton> buttons = [];
//   if(data1!=null){
//     for(var v =0;v<data1.length;v++){
//       Map data = jsonDecode(data1[0]);
//       buttons.add(NotificationActionButton(key: data['key'], label: data['label'],buttonType: ActionButtonType.Default));
//     }
//   }*/
// }
//
// ApiBaseHelper apiBaseHelper = new ApiBaseHelper();
// registerToken() async {
//   Map data = {
//     "user_id": curUserId,
//     "device_id": fcmToken,
//   };
//   print('PrintData:_____${data}______');
//   Map response = await apiBaseHelper.postAPICall(
//       Uri.parse(baseUrl + "update_Fcm_token_driver"), data);
//   if (response['status']) {
//   } else {}
// }
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pristine_andaman_driver/DrawerPages/Home/offline_page.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constant.dart';

FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
FirebaseMessaging messaging = FirebaseMessaging.instance;

Future<void> backgroundMessage(RemoteMessage message) async {
  print("Background message received: ${message.messageId}");
}

class PushNotificationService {
  BuildContext context;
  ValueChanged onResult;
  PushNotificationService({required this.context, required this.onResult});

  Future initialise() async {
    await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,
    );

    await App.init();
    iOSPermission();

    messaging.getToken().then((token) async {
      print('FCM Token: $token');
      fcmToken = token;
      onResult("yes");
    });

    // Android Initialization Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS Initialization Settings
    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin with onDidReceiveNotificationResponse
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        final String? payload = response.payload;
        if (payload != null) {
          print('Notification clicked with payload: $payload');
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => OfflinePage(payload),
            ),
            (route) => false,
          );
        }
      },
    );

    // Create notification channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'default_notification_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      sound: RawResourceAndroidNotificationSound('test'),
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      App.localStorage.setBool("notStatus", true);
      notificationStatus = App.localStorage.getBool("notStatus")!;

      print("Foreground notification received: ${message.toString()}");

      var data = message.notification;
      var title = data?.title ?? 'New Notification';
      var body = data?.body ?? '';
      var test = message.data;

      print('Notification data: $test');

      bookingId = "";

      if (test['Booking_id'] != null) {
        bookingId = test['Booking_id'];
      }

      if (title.toString().contains("update")) {
        onResult("update");
      } else if (title.toString().contains("cancelled")) {
        onResult("cancelled");
      } else {
        onResult(bookingId.toString());
      }

      var image = message.data['image'] ?? '';
      var type = message.data['type'] ?? '';

      if (image != null && image != 'null' && image != '') {
        generateImageNotication(title, body, image, type, bookingId);
      } else {
        generateSimpleNotication(
          title,
          body,
          type,
          bookingId.toString() != "null" && bookingId != "" ? bookingId : "123",
        );
      }
    });

    // Handle initial message when app is opened from terminated/killed state
    messaging.getInitialMessage().then((RemoteMessage? message) async {
      if (message != null) {
        // Small delay to ensure the widget tree is fully built before calling onResult
        await Future.delayed(const Duration(milliseconds: 500));
        var test = message.data;
        var title = message.notification?.title ?? '';
        bookingId = test['Booking_id'] ?? '';
        print('App opened from terminated state. Booking_id: $bookingId, title: $title');
        if (title.toString().contains("update")) {
          onResult("update");
        } else if (title.toString().contains("cancelled")) {
          onResult("cancelled");
        } else if (bookingId.isNotEmpty) {
          onResult(bookingId);
        }
      }
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(backgroundMessage);

    // Handle notification tap when app is in background (not killed)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      var test = message.data;
      var title = message.notification?.title ?? '';
      print('App opened from background. data: $test, title: $title');
      bookingId = test['Booking_id'] ?? '';
      if (title.toString().contains("update")) {
        onResult("update");
      } else if (title.toString().contains("cancelled")) {
        onResult("cancelled");
      } else if (bookingId.isNotEmpty) {
        onResult(bookingId);
      }
    });
  }

  void iOSPermission() async {
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}

Future<dynamic> myForgroundMessageHandler(RemoteMessage message) async {
  return Future<void>.value();
}

Future<String> _downloadAndSaveImage(String url, String fileName) async {
  var directory = await getApplicationDocumentsDirectory();
  var filePath = '${directory.path}/$fileName';
  var response = await http.get(Uri.parse(url));

  var file = File(filePath);
  await file.writeAsBytes(response.bodyBytes);
  return filePath;
}

Future<void> generateImageNotication(
    String title, String msg, String image, String type, String id) async {
  try {
    var largeIconPath = await _downloadAndSaveImage(image, 'largeIcon');
    var bigPicturePath = await _downloadAndSaveImage(image, 'bigPicture');

    var bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath),
      hideExpandedLargeIcon: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
      summaryText: msg,
      htmlFormatSummaryText: true,
    );

    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'default_notification_channel',
      'High Importance Notifications',
      channelDescription: 'This channel is used for important notifications.',
      sound: RawResourceAndroidNotificationSound('test'),
      playSound: true,
      enableVibration: true,
      importance: Importance.max,
      priority: Priority.max,
      largeIcon: FilePathAndroidBitmap(largeIconPath),
      styleInformation: bigPictureStyleInformation,
    );

    var platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      msg,
      platformChannelSpecifics,
      payload: id,
    );
  } catch (e) {
    print('Error showing image notification: $e');
    // Fallback to simple notification if image fails
    generateSimpleNotication(title, msg, type, id);
  }
}

Future<void> generateSimpleNotication(
    String title, String msg, String type, String id) async {
  print("Showing simple notification: $title - $msg");

  var androidPlatformChannelSpecifics = AndroidNotificationDetails(
    'default_notification_channel',
    'High Importance Notifications',
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.max,
    priority: Priority.max,
    playSound: true,
    enableVibration: true,
    enableLights: true,
    color: const Color.fromARGB(255, 255, 0, 0),
    ledColor: const Color.fromARGB(255, 255, 0, 0),
    ledOnMs: 1000,
    ledOffMs: 500,
    styleInformation: BigTextStyleInformation(msg, htmlFormatBigText: true),
    sound: RawResourceAndroidNotificationSound('test'),
    ticker: title,
  );

  var iosDetail = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  var platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
    iOS: iosDetail,
  );

  await flutterLocalNotificationsPlugin.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    msg,
    platformChannelSpecifics,
    payload: id,
  );
}

ApiBaseHelper apiBaseHelper = new ApiBaseHelper();

registerToken() async {
  Map data = {
    "user_id": curUserId,
    "device_id": fcmToken,
  };
  print('Registering token: $data');
  Map response = await apiBaseHelper.postAPICall(
    Uri.parse(baseUrl + "update_Fcm_token_driver"),
    data,
  );
  if (response['status']) {
    print('Token registered successfully');
  } else {
    print('Token registration failed');
  }
}
