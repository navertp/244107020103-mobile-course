import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../domain/repositories/push_gateway.dart';

const _kTopicKampus = 'pengumuman-kampus';

class FirebasePushGateway implements PushGateway {
  const FirebasePushGateway();

  @override
  Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      carPlay: false,
      criticalAlert: false,
      announcement: false,
    );

    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() {
    // ignore: deprecated_member_use
    return FirebaseMessaging.instance.getToken();
  }

  @override
  Stream<String> get onTokenRefresh {
    // ignore: deprecated_member_use
    return FirebaseMessaging.instance.onTokenRefresh;
  }

  @override
  Future<void> subscribeToAnnouncements() async {
    await FirebaseMessaging.instance.subscribeToTopic(_kTopicKampus);
    debugPrint('[FCM] subscribed: $_kTopicKampus');
  }
}
