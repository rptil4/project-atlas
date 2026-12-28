import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase configuration for the Shiru Web app.
/// Web API keys identify the Firebase project; they are not service-account secrets.
class ShiruFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD0PTpnwvg-8TqN6V5oI3LDkmG1QL5j3dwc',
    appId: '1:220201218847:web:83e6b8bd7cf55fa7cb362a',
    messagingSenderId: '220201218847',
    projectId: 'budgetpro-fed17',
    authDomain: 'budgetpro-fed17.firebaseapp.com',
    storageBucket: 'budgetpro-fed17.firebasestorage.app',
    measurementId: 'G-V6SVP3V50T',
  );

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError(
      'Use the native Firebase configuration for Android and iOS.',
    );
  }
}
