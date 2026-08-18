import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../firebase_options.dart';

/// Background message handler must be a top-level function
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (_) {}
  // handle background message (log for now)
  print('FCM background message: ${message.messageId}');
}

class MessagingService {
  static Future<void> init() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permission on iOS/macOS
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // Background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('FCM foreground message: ${message.messageId}');
    });
  }

  /// Retrieve FCM token and store it under the user's node in Realtime Database
  static Future<void> saveTokenForUid(String uid) async {
    if (uid.isEmpty) return;
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      DatabaseReference userRef =
          FirebaseDatabase.instance.ref().child('users').child(uid);

      await userRef.update({'fcmToken': token});
      print('Saved FCM token for $uid');
    } catch (e) {
      print('Error saving FCM token: $e');
    }
  }
}
