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
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyBCPBOnZ1brBCHp8pEHctzvezObzzbpts8',
    appId: '1:121306700486:web:65cc77a1cce8ac9ef715c7',
    messagingSenderId: '121306700486',
    projectId: 'iotcalista',
    authDomain: 'iotcalista.firebaseapp.com',
    databaseURL:
        'https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'iotcalista.firebasestorage.app',
    measurementId: 'G-DLDNP70K20',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD94pQDinZwkeF0PQE-ldCOVUwedZiLWLI',
    appId: '1:121306700486:android:5d642377c90bf73ff715c7',
    messagingSenderId: '121306700486',
    projectId: 'iotcalista',
    databaseURL:
        'https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'iotcalista.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDR9zXrn0JyZI1hCkKas-5szyGIIxnjkDc',
    appId: '1:121306700486:ios:d4436f2101124775f715c7',
    messagingSenderId: '121306700486',
    projectId: 'iotcalista',
    databaseURL:
        'https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'iotcalista.firebasestorage.app',
    androidClientId:
        '121306700486-ddpd17e889unkjpfrhpt9ahhj4kvudjb.apps.googleusercontent.com',
    iosClientId:
        '121306700486-7p6hb32ab821i1vval22tb1o9i9dtd15.apps.googleusercontent.com',
    iosBundleId: 'com.example.iotcalista',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDR9zXrn0JyZI1hCkKas-5szyGIIxnjkDc',
    appId: '1:121306700486:ios:d4436f2101124775f715c7',
    messagingSenderId: '121306700486',
    projectId: 'iotcalista',
    databaseURL:
        'https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'iotcalista.firebasestorage.app',
    androidClientId:
        '121306700486-ddpd17e889unkjpfrhpt9ahhj4kvudjb.apps.googleusercontent.com',
    iosClientId:
        '121306700486-7p6hb32ab821i1vval22tb1o9i9dtd15.apps.googleusercontent.com',
    iosBundleId: 'com.example.iotcalista',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBCPBOnZ1brBCHp8pEHctzvezObzzbpts8',
    appId: '1:121306700486:web:94e3b0a24df21ccaf715c7',
    messagingSenderId: '121306700486',
    projectId: 'iotcalista',
    authDomain: 'iotcalista.firebaseapp.com',
    databaseURL:
        'https://iotcalista-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'iotcalista.firebasestorage.app',
    measurementId: 'G-2WK2N46L33',
  );
}
