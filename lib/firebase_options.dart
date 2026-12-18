import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('Firebase is configured for Android only.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyB4YN5SFDH6iQkSA5cRVSrngnQk1KlJH-U",
    appId: "1:638696612867:android:5725e884a5101a61255a36",
    messagingSenderId: "638696612867",
    projectId: "wholemarket-cs310",
    storageBucket: "wholemarket-cs310.firebasestorage.app",
  );
}
