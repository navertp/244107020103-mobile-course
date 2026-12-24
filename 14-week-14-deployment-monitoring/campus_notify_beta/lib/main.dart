import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'core/telemetry_service.dart';
import 'presentation/beta_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }

  runApp(
    CampusNotifyBetaApp(
      telemetry: FirebaseTelemetryService(firebaseEnabled: firebaseReady),
    ),
  );
}

class CampusNotifyBetaApp extends StatelessWidget {
  const CampusNotifyBetaApp({super.key, required this.telemetry});

  final TelemetryService telemetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Notify Beta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      home: BetaHomePage(telemetry: telemetry),
    );
  }
}
