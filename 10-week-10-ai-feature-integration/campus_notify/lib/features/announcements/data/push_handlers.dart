import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/format.dart';

const _kChannelId = 'pengumuman';
const _kChannelName = 'Pengumuman Kampus';
const _kPendingRouteKey = 'pending_route';
const _storage = FlutterSecureStorage(aOptions: AndroidOptions());

final _local = FlutterLocalNotificationsPlugin();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final route = routeFromMessage(message.data);
  if (route != kDefaultRoute) {
    await _storage.write(key: _kPendingRouteKey, value: route);
  }
  debugPrint('[FCM-BG] pesan diterima, topic=${message.from}');
}

void registerBackgroundHandler() {
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
}

Future<void> initLocalNotifications({
  required void Function(String route) onNotificationTap,
}) async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosSettings = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  await _local.initialize(
    settings: const InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    ),
    onDidReceiveNotificationResponse: (response) {
      final route = response.payload;
      if (route != null) onNotificationTap(route);
    },
    onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationTap,
  );

  await _local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(
        const AndroidNotificationChannel(
          _kChannelId,
          _kChannelName,
          description: 'Notifikasi pengumuman dari kampus',
          importance: Importance.high,
          playSound: true,
        ),
      );
}

@pragma('vm:entry-point')
void _onBackgroundNotificationTap(NotificationResponse response) {
  final route = response.payload;
  if (route != null) unawaited(_savePendingRoute(route));
}

Future<void> _savePendingRoute(String route) =>
    _storage.write(key: _kPendingRouteKey, value: route);

Future<String?> _takePendingRoute() async {
  final route = await _storage.read(key: _kPendingRouteKey);
  if (route != null) await _storage.delete(key: _kPendingRouteKey);
  return route;
}

void listenForeground(void Function(String route) go) {
  FirebaseMessaging.onMessage.listen((message) async {
    final route = routeFromMessage(message.data);

    const androidDetails = AndroidNotificationDetails(
      _kChannelId,
      _kChannelName,
      channelDescription: 'Notifikasi pengumuman dari kampus',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _local.show(
      id: message.hashCode,
      title: message.notification?.title ?? 'Pengumuman',
      body: message.notification?.body ?? '',
      notificationDetails: const NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      payload: route,
    );
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    go(routeFromMessage(message.data));
  });
}

Future<void> handleTerminated(void Function(String route) go) async {
  final initial = await FirebaseMessaging.instance.getInitialMessage();
  if (initial != null) {
    go(routeFromMessage(initial.data));
    return;
  }

  final storedRoute = await _takePendingRoute();
  if (storedRoute != null) go(storedRoute);
}
