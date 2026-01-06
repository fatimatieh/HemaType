import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../session.dart';

class FcmTokenService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Alias method (so your login page can call saveTokenToFirestore())
  /// It does the same thing as syncTokenToUserDoc().
  static Future<void> saveTokenToFirestore() async {
    await syncTokenToUserDoc();
  }

  /// Call this after login (once Session.hospitalId + Session.role are set)
  static Future<void> syncTokenToUserDoc() async {
    // Safety: only sync if logged in
    final userId = Session.hospitalId; // doc id in `users`
    if (userId == null || userId.isEmpty) return;

    // Request permission (important for iOS + Android 13+)
    await _messaging.requestPermission();

    // Get FCM token
    final token = await _messaging.getToken();
    if (token == null || token.isEmpty) return;

    // Save into Firestore
    await _db.collection('users').doc(userId).set({
      'fcmToken': token,
      'fcmUpdatedAt': FieldValue.serverTimestamp(),
      'platform': Platform.isAndroid ? 'android' : 'ios',
    }, SetOptions(merge: true));
  }

  /// Listens for token refresh and updates Firestore automatically
  static void listenForTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final userId = Session.hospitalId;
      if (userId == null || userId.isEmpty) return;
      if (newToken.isEmpty) return;

      await _db.collection('users').doc(userId).set({
        'fcmToken': newToken,
        'fcmUpdatedAt': FieldValue.serverTimestamp(),
        'platform': Platform.isAndroid ? 'android' : 'ios',
      }, SetOptions(merge: true));
    });
  }

  /// Saves THIS device's token into the matching citizen document (found by phone).
  /// Used when a citizen opens the app and registers their phone number.
  static Future<void> saveTokenToCitizenByPhone(String phone) async {
    final cleanedPhone = phone.trim();
    if (cleanedPhone.isEmpty) return;

    // Request permission (important for iOS + Android 13+)
    await _messaging.requestPermission();

    final token = await _messaging.getToken();
    if (token == null || token.isEmpty) return;

    // Find citizen by phone
    final q = await _db
        .collection('citizens')
        .where('phone', isEqualTo: cleanedPhone)
        .limit(1)
        .get();

    if (q.docs.isEmpty) {
      // No citizen matches this phone
      return;
    }

    final citizenDoc = q.docs.first.reference;

    // Save token into citizen doc
    await citizenDoc.set({
      'fcmToken': token,
      'fcmUpdatedAt': FieldValue.serverTimestamp(),
      'fcmPlatform': Platform.isAndroid ? 'android' : 'ios',
    }, SetOptions(merge: true));
  }

}
