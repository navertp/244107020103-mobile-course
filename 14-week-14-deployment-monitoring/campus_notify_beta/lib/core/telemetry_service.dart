import 'dart:developer' as developer;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'log_sanitizer.dart';

class TelemetryRecord {
  const TelemetryRecord({
    required this.channel,
    required this.name,
    required this.summary,
    required this.timestamp,
  });

  final String channel;
  final String name;
  final String summary;
  final DateTime timestamp;
}

abstract interface class TelemetryService {
  bool get firebaseEnabled;

  Future<TelemetryRecord> logBetaFeedbackSent({
    required String screenName,
    required String category,
  });

  Future<TelemetryRecord> logChecklistToggled({
    required String itemKey,
    required bool completed,
  });

  Future<TelemetryRecord> recordNonFatalError({
    required Object error,
    required StackTrace stackTrace,
    required String reason,
  });
}

class FirebaseTelemetryService implements TelemetryService {
  FirebaseTelemetryService({
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
    this.firebaseEnabled = true,
  }) : _analyticsOverride = analytics,
       _crashlyticsOverride = crashlytics;

  final FirebaseAnalytics? _analyticsOverride;
  final FirebaseCrashlytics? _crashlyticsOverride;

  @override
  final bool firebaseEnabled;

  @override
  Future<TelemetryRecord> logBetaFeedbackSent({
    required String screenName,
    required String category,
  }) async {
    final safeParams = LogSanitizer.sanitizeAnalyticsParams(<String, Object>{
      'screen_name': screenName,
      'category': category,
    });
    if (firebaseEnabled) {
      await (_analyticsOverride ?? FirebaseAnalytics.instance).logEvent(
        name: 'beta_feedback_sent',
        parameters: safeParams,
      );
    }
    final summary =
        'screen_name=${safeParams['screen_name']}, category=${safeParams['category']}';
    developer.log(
      'Analytics event beta_feedback_sent ($summary)',
      name: 'CampusNotifyBeta.Telemetry',
    );
    return TelemetryRecord(
      channel: 'Analytics',
      name: 'beta_feedback_sent',
      summary: summary,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<TelemetryRecord> logChecklistToggled({
    required String itemKey,
    required bool completed,
  }) async {
    final safeParams = LogSanitizer.sanitizeAnalyticsParams(<String, Object>{
      'item_key': itemKey,
      'completed': completed ? 1 : 0,
    });
    if (firebaseEnabled) {
      await (_analyticsOverride ?? FirebaseAnalytics.instance).logEvent(
        name: 'beta_checklist_toggled',
        parameters: safeParams,
      );
    }
    final summary = 'item_key=$itemKey, completed=$completed';
    developer.log(
      'Analytics event beta_checklist_toggled ($summary)',
      name: 'CampusNotifyBeta.Telemetry',
    );
    return TelemetryRecord(
      channel: 'Analytics',
      name: 'beta_checklist_toggled',
      summary: summary,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<TelemetryRecord> recordNonFatalError({
    required Object error,
    required StackTrace stackTrace,
    required String reason,
  }) async {
    final safeReason = LogSanitizer.sanitizeText(reason);
    final safeError = LogSanitizer.sanitizeText(error.toString());
    if (firebaseEnabled) {
      final crashlytics = _crashlyticsOverride ?? FirebaseCrashlytics.instance;
      await crashlytics.log('Non-fatal verification: $safeReason');
      await crashlytics.recordError(
        Exception(safeError),
        stackTrace,
        reason: safeReason,
        fatal: false,
      );
    }
    developer.log(
      'Crashlytics non-fatal recorded: $safeReason ($safeError)',
      name: 'CampusNotifyBeta.Telemetry',
    );
    return TelemetryRecord(
      channel: 'Crashlytics',
      name: 'non_fatal_error',
      summary: '$safeReason: $safeError',
      timestamp: DateTime.now(),
    );
  }
}

class InMemoryTelemetryService implements TelemetryService {
  InMemoryTelemetryService({this.firebaseEnabled = false});

  @override
  final bool firebaseEnabled;

  final List<TelemetryRecord> records = <TelemetryRecord>[];

  @override
  Future<TelemetryRecord> logBetaFeedbackSent({
    required String screenName,
    required String category,
  }) async {
    final safeParams = LogSanitizer.sanitizeAnalyticsParams(<String, Object>{
      'screen_name': screenName,
      'category': category,
    });
    final record = TelemetryRecord(
      channel: 'Analytics',
      name: 'beta_feedback_sent',
      summary:
          'screen_name=${safeParams['screen_name']}, category=${safeParams['category']}',
      timestamp: DateTime.now(),
    );
    records.add(record);
    return record;
  }

  @override
  Future<TelemetryRecord> logChecklistToggled({
    required String itemKey,
    required bool completed,
  }) async {
    final record = TelemetryRecord(
      channel: 'Analytics',
      name: 'beta_checklist_toggled',
      summary: 'item_key=$itemKey, completed=$completed',
      timestamp: DateTime.now(),
    );
    records.add(record);
    return record;
  }

  @override
  Future<TelemetryRecord> recordNonFatalError({
    required Object error,
    required StackTrace stackTrace,
    required String reason,
  }) async {
    final safeReason = LogSanitizer.sanitizeText(reason);
    final safeError = LogSanitizer.sanitizeText(error.toString());
    final record = TelemetryRecord(
      channel: 'Crashlytics',
      name: 'non_fatal_error',
      summary: '$safeReason: $safeError',
      timestamp: DateTime.now(),
    );
    records.add(record);
    return record;
  }
}
