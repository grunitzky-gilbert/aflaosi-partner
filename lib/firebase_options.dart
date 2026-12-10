import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;

      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyA2TwbXwKTvAX95_argKWCMxu-jGdj3NZ0",
    authDomain: "aflaosi.firebaseapp.com",
    projectId: "aflaosi",
    storageBucket: "aflaosi.firebasestorage.app",
    messagingSenderId: "455809497036",
    appId: "1:455809497036:web:0207d7dcf16d35fd678f69",
    measurementId: "G-CPR0VCL9JY",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyCfL47BN9OBsvVv799Vkzwc7FOCBluJrOQ",
    appId: "1:455809497036:android:4f8816025fe42764678f69",
    messagingSenderId: "152820993761",
    projectId: "aflaosi",
    databaseURL: "aflaosi-default-rtdb.europe-west1.firebasedatabase.app",
    storageBucket: "aflaosi.appspot.com",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyCfL47BN9OBsvVv799Vkzwc7FOCBluJrOQ",
    appId: "1:455809497036:android:4f8816025fe42764678f69",
    messagingSenderId: "152820993761",
    projectId: "aflaosi",
    databaseURL: "aflaosi-default-rtdb.europe-west1.firebasedatabase.app",
    androidClientId:
        '406099696497-17qn06u8a0dc717u8ul7s49ampk13lul.apps.googleusercontent.com',
    iosClientId:
        '406099696497-584r3j0bb2to4prgnjj2nfn1or1pqqbg.apps.googleusercontent.com',
    iosBundleId: 'io.flutter.plugins.firebase.analytics.example',
  );
}
