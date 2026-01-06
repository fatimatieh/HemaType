import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LocalNotifService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'blood_alerts',
    'Blood Alerts',
    description: 'Urgent blood donation alerts',
    importance: Importance.high,
  );

  static Future<void> init() async {
    // Android init
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS init (safe even if you don't build iOS)
    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);

    // Create channel on Android
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidImpl?.createNotificationChannel(_channel);

    debugPrint('✅ Local notifications initialized + channel created');
  }

  static Future<void> showFromFCM(RemoteMessage message) async {
    final title = message.notification?.title ?? 'Urgent Blood Request 🚨';
    final body = message.notification?.body ?? 'New alert received';

    // If you ever send "data only", you can read:
    // final data = message.data;

    const androidDetails = AndroidNotificationDetails(
      'blood_alerts',
      'Blood Alerts',
      channelDescription: 'Urgent blood donation alerts',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }
}
