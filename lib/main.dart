// // lib/main.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// import 'app_router.dart';
// import 'core/theme/theme_provider.dart';
// import 'core/theme.dart';
// import 'core/services/alert_api.dart';
//
//
// // PAGES
// import 'features/auth/login_page.dart';
// import 'features/auth/register_page.dart';
// import 'features/welcome/welcome_page.dart';
// import 'features/test_image/test_image_page.dart';
// import 'features/analyzing/analyzing_page.dart';
// import 'features/result/result_page.dart';
// import 'features/learn/learn_more_page.dart';
// import 'features/maps/donation_map_page.dart';
// import 'features/settings/settings_page.dart';
// import 'features/citizens/citizens_list_page.dart';
//
// /// ✅ Local notifications (Android channel)
// final FlutterLocalNotificationsPlugin _localNotifications =
// FlutterLocalNotificationsPlugin();
//
// const AndroidNotificationChannel _channel = AndroidNotificationChannel(
//   'blood_alerts', // id
//   'Blood Alerts', // name
//   description: 'Urgent blood request notifications',
//   importance: Importance.high,
// );
//
// Future<void> _initLocalNotifications() async {
//   const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
//   const initSettings = InitializationSettings(android: androidInit);
//
//   await _localNotifications.initialize(initSettings);
//
//   // ✅ Create notification channel on Android (required for Android 8+)
//   await _localNotifications
//       .resolvePlatformSpecificImplementation<
//       AndroidFlutterLocalNotificationsPlugin>()
//       ?.createNotificationChannel(_channel);
//
//   debugPrint('✅ Notification channel created: ${_channel.id}');
// }
//
// /// ✅ FCM init: request permission + print token
// Future<void> _initFCM() async {
//   final messaging = FirebaseMessaging.instance;
//
//   // ✅ 1) Android 13+ runtime permission (this is what makes notifications SHOW)
//   final notifStatus = await Permission.notification.request();
//   debugPrint('🔔 Notification permission: $notifStatus');
//
//   // ✅ 2) FCM permission (mostly iOS / general)
//   await messaging.requestPermission(
//     alert: true,
//     badge: true,
//     sound: true,
//   );
//
//   // ✅ 3) Get token for this device
//   final token = await messaging.getToken();
//   debugPrint('✅ FCM Token: $token');
//
//   // ✅ 4) Token can change
//   messaging.onTokenRefresh.listen((newToken) {
//     debugPrint('🔁 FCM Token refreshed: $newToken');
//   });
// }
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // ✅ Firebase init
//   await Firebase.initializeApp();
//
//   AlertApi.setIsEmulator(true);
//
//   //AlertApi.setIsEmulator(false); // bhuta eza bde aamal send alert mn real phone
//
//   //AlertApi.setIsEmulator(true);
//
//
//
//
//
//   // ✅ Create Android notification channel
//   await _initLocalNotifications();
//
//   // ✅ Init FCM + permissions
//   await _initFCM();
//
//   runApp(
//     ChangeNotifierProvider(
//       create: (_) => ThemeProvider(),
//       child: const HemaTypeApp(),
//     ),
//   );
// }
//
// class HemaTypeApp extends StatelessWidget {
//   const HemaTypeApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<ThemeProvider>(
//       builder: (context, themeProvider, _) {
//         return MaterialApp(
//           title: 'HemaType',
//           debugShowCheckedModeBanner: false,
//           themeMode: themeProvider.themeMode,
//           theme: lightTheme,
//           darkTheme: darkTheme,
//           initialRoute: AppRoutes.login,
//           routes: {
//             AppRoutes.login: (context) => const LoginPage(),
//             AppRoutes.register: (context) => const RegisterPage(),
//             AppRoutes.welcome: (context) => const WelcomePage(),
//             AppRoutes.testImage: (context) => const TestImagePage(),
//             AppRoutes.analyzing: (context) => const AnalyzingPage(),
//             AppRoutes.result: (context) => const ResultPage(),
//             AppRoutes.learnMore: (context) => const LearnMorePage(),
//             AppRoutes.donationMap: (context) => const DonationMapPage(),
//             AppRoutes.settings: (context) => const SettingsPage(),
//             AppRoutes.citizensList: (context) => const CitizensListPage(),
//           },
//         );
//       },
//     );
//   }
// }
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_router.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme.dart';
import 'core/services/local_notif_service.dart';


// PAGES
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
import 'features/welcome/welcome_page.dart';
import 'features/test_image/test_image_page.dart';
import 'features/analyzing/analyzing_page.dart';
import 'features/result/result_page.dart';
import 'features/learn/learn_more_page.dart';
import 'features/maps/donation_map_page.dart';
import 'features/settings/settings_page.dart';
import 'features/citizens/citizens_list_page.dart';

final FlutterLocalNotificationsPlugin _localNotifs =
FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'blood_alerts',
  'Blood Alerts',
  description: 'Urgent blood request notifications',
  importance: Importance.max,
);

Future<void> _initLocalNotifications() async {
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);

  await _localNotifs.initialize(initSettings);

  // Create channel (Android)
  final androidPlugin =
  _localNotifs.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();
  await androidPlugin?.createNotificationChannel(_channel);

  debugPrint('✅ Notification channel created: blood_alerts');
}

Future<void> _showForegroundNotification(RemoteMessage message) async {
  final title = message.notification?.title ?? 'Urgent Blood Request 🚨';
  final body = message.notification?.body ?? 'Please donate if you can.';

  const androidDetails = AndroidNotificationDetails(
    'blood_alerts',
    'Blood Alerts',
    channelDescription: 'Urgent blood request notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const details = NotificationDetails(android: androidDetails);

  await _localNotifs.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    body,
    details,
  );
}

Future<void> _initFCM() async {
  final messaging = FirebaseMessaging.instance;

  // Android 13+ permission
  final notifStatus = await Permission.notification.request();
  debugPrint('🔔 Notification permission: $notifStatus');

  // token
  final token = await messaging.getToken();
  debugPrint('✅ FCM Token: $token');

  messaging.onTokenRefresh.listen((newToken) {
    debugPrint('🔁 FCM Token refreshed: $newToken');
  });

  // ✅ IMPORTANT: show notification when app is OPEN
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    debugPrint('📩 Foreground message received!');
    await _showForegroundNotification(message);
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint("📩 Foreground message: ${message.notification?.title}");

    // If you already created local notifications channel, show it:
    // (I assume you have a function showLocalNotification(title, body))
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    // ✅ This is the key: show notification while app is OPEN
    await LocalNotifService.showFromFCM(message);
  });


}



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await LocalNotifService.init();


  await _initLocalNotifications();
  await _initFCM();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const HemaTypeApp(),
    ),
  );
}

class HemaTypeApp extends StatelessWidget {
  const HemaTypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'HemaType',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: lightTheme,
          darkTheme: darkTheme,
          initialRoute: AppRoutes.login,
          routes: {
            AppRoutes.login: (context) => const LoginPage(),
            AppRoutes.register: (context) => const RegisterPage(),
            AppRoutes.welcome: (context) => const WelcomePage(),
            AppRoutes.testImage: (context) => const TestImagePage(),
            AppRoutes.analyzing: (context) => const AnalyzingPage(),
            AppRoutes.result: (context) => const ResultPage(),
            AppRoutes.learnMore: (context) => const LearnMorePage(),
            AppRoutes.donationMap: (context) => const DonationMapPage(),
            AppRoutes.settings: (context) => const SettingsPage(),
            AppRoutes.citizensList: (context) => const CitizensListPage(),
          },
        );
      },
    );
  }
}
