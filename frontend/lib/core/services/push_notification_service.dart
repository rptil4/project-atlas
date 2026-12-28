import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<ScaffoldMessengerState> shiruScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> shiruFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp();
}

class PushNotificationService {
  PushNotificationService._();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        if (kIsWeb) {
          await Firebase.initializeApp(options: ShiruFirebaseOptions.web);
        } else {
          await Firebase.initializeApp();
        }
      }
      FirebaseMessaging.onBackgroundMessage(
        shiruFirebaseMessagingBackgroundHandler,
      );
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification == null) return;
        shiruScaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(
              notification.body == null || notification.body!.isEmpty
                  ? notification.title ?? 'Shiru has a little update for you.'
                  : '${notification.title ?? 'A note from Shiru'}: ${notification.body}',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
      _initialized = true;
    } catch (error, stackTrace) {
      debugPrint('Shiru Firebase initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<bool> enable() async {
    if (!_initialized) return false;

    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return false;
    }

    final token = await messaging.getToken();
    if (token == null || token.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_device_token', token);

    messaging.onTokenRefresh.listen((refreshedToken) async {
      final refreshedPrefs = await SharedPreferences.getInstance();
      await refreshedPrefs.setString('fcm_device_token', refreshedToken);
    });

    return true;
  }

  static Future<void> disable() async {
    if (_initialized) {
      await FirebaseMessaging.instance.deleteToken();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fcm_device_token');
  }
}
