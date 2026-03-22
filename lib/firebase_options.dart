import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB3YOn62xGosmirJ1-2d77wGN6mfNHewqA',
    appId: '1:646850241893:web:43c38fb7990b44fa9bed8c',
    messagingSenderId: '646850241893',
    projectId: 'tactix-football',
    authDomain: 'tactix-football.firebaseapp.com',
    storageBucket: 'tactix-football.firebasestorage.app',
    measurementId: 'G-T677M0KMHG',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB3YOn62xGosmirJ1-2d77wGN6mfNHewqA',
    appId: '1:646850241893:web:43c38fb7990b44fa9bed8c',
    messagingSenderId: '646850241893',
    projectId: 'tactix-football',
    storageBucket: 'tactix-football.firebasestorage.app',
  );
}
