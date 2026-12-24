import 'package:campus_notify_beta/core/telemetry_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InMemoryTelemetryService', () {
    test('mencatat event beta_feedback_sent tanpa PII', () async {
      final service = InMemoryTelemetryService();

      final record = await service.logBetaFeedbackSent(
        screenName: 'home',
        category: 'performa',
      );

      expect(record.channel, 'Analytics');
      expect(record.name, 'beta_feedback_sent');
      expect(record.summary, 'screen_name=home, category=performa');
      expect(service.records, hasLength(1));
    });

    test('menyamarkan data sensitif saat mencatat non-fatal error', () async {
      final service = InMemoryTelemetryService();

      final record = await service.recordNonFatalError(
        error: Exception('Timeout untuk user tester@polinema.ac.id'),
        stackTrace: StackTrace.current,
        reason: 'token=rahasia123',
      );

      expect(record.channel, 'Crashlytics');
      expect(record.summary, isNot(contains('tester@polinema.ac.id')));
      expect(record.summary, isNot(contains('rahasia123')));
      expect(record.summary, contains('[REDACTED_EMAIL]'));
      expect(record.summary, contains('[REDACTED_SECRET]'));
    });
  });
}
