// Firebase settings for the Darna Android app (Firebase project
// `darna-app-1209`), in the format `flutterfire configure` generates. The
// values match `android/app/google-services.json`.
//
// These identify the Firebase project; they are not passwords.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are only configured for Android '
          '(notifications are an Android feature in Darna).',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAWrTJsy7dtJIE1ul6dbIdMD2Y4UcVJQ1A',
    appId: '1:694364341375:android:4205b66fbdcddc7e63ab4a',
    messagingSenderId: '694364341375',
    projectId: 'darna-app-1209',
    storageBucket: 'darna-app-1209.firebasestorage.app',
  );
}
