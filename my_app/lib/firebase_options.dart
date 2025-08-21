import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // สำหรับเว็บ (Web)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAGKCDmFT31bZoJ2I2tN4otx4utZ3J_YKc',
    authDomain: 'tunejoy-music-c4939.firebaseapp.com',
    projectId: 'tunejoy-music-c4939',
    storageBucket: 'tunejoy-music-c4939.appspot.com',
    messagingSenderId: '657285105632',
    appId: '1:657285105632:web:49823e20860666fa258d85',
    measurementId: null,  // ถ้าไม่ได้ใช้ Analytics ตั้งเป็น null
  );

  // สำหรับ Android
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAGKCDmFT31bZoJ2I2tN4otx4utZ3J_YKc',
    appId: '1:657285105632:android:49823e20860666fa258d85',
    messagingSenderId: '657285105632',
    projectId: 'tunejoy-music-c4939',
    storageBucket: 'tunejoy-music-c4939.appspot.com',
  );

  // สำหรับ iOS
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAGKCDmFT31bZoJ2I2tN4otx4utZ3J_YKc',
    appId: '1:657285105632:ios:49823e20860666fa258d85',
    messagingSenderId: '657285105632',
    projectId: 'tunejoy-music-c4939',
    storageBucket: 'tunejoy-music-c4939.appspot.com',
    iosClientId: 'YOUR_REAL_IOS_CLIENT_ID_HERE.apps.googleusercontent.com',  // ใส่ Client ID จริงจาก Firebase Console
    iosBundleId: 'com.yourcompany.yourapp',  // ใส่ Bundle ID ของแอพ iOS จริง
  );

  // สำหรับ macOS
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAGKCDmFT31bZoJ2I2tN4otx4utZ3J_YKc',
    appId: '1:657285105632:macos:49823e20860666fa258d85',
    messagingSenderId: '657285105632',
    projectId: 'tunejoy-music-c4939',
    storageBucket: 'tunejoy-music-c4939.appspot.com',
    iosClientId: 'YOUR_REAL_MACOS_CLIENT_ID_HERE.apps.googleusercontent.com',  // ใส่ Client ID จริง
    iosBundleId: 'com.yourcompany.yourapp.mac',  // ใส่ Bundle ID macOS จริง
  );
}
