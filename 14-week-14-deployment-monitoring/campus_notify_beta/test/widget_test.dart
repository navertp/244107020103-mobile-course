import 'package:campus_notify_beta/core/telemetry_service.dart';
import 'package:campus_notify_beta/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CampusNotifyBetaApp Widget Tests', () {
    testWidgets('menampilkan status kandidat rilis dan checklist awal', (
      tester,
    ) async {
      final telemetry = InMemoryTelemetryService();

      await tester.pumpWidget(CampusNotifyBetaApp(telemetry: telemetry));
      await tester.pumpAndSettle();

      expect(find.text('Campus Notify Beta'), findsOneWidget);
      expect(find.byKey(const Key('mode-chip')), findsOneWidget);
      expect(find.text('Versi build: 1.1.0+21'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('empty-telemetry-text')),
        200,
      );
      expect(find.byKey(const Key('empty-telemetry-text')), findsOneWidget);
    });

    testWidgets(
      'mengirim event beta_feedback_sent dan mencatat non-fatal error',
      (tester) async {
        final telemetry = InMemoryTelemetryService();

        await tester.pumpWidget(CampusNotifyBetaApp(telemetry: telemetry));
        await tester.pumpAndSettle();

        final sendFeedbackButton = find.byKey(
          const Key('send-feedback-button'),
        );
        await tester.scrollUntilVisible(sendFeedbackButton, 200);
        await tester.tap(sendFeedbackButton);
        await tester.pumpAndSettle();

        expect(telemetry.records, hasLength(1));

        final nonFatalButton = find.byKey(const Key('trigger-nonfatal-button'));
        await tester.scrollUntilVisible(nonFatalButton, 200);
        await tester.tap(nonFatalButton);
        await tester.pumpAndSettle();

        expect(telemetry.records, hasLength(2));

        await tester.scrollUntilVisible(
          find.text('[Crashlytics] non_fatal_error'),
          200,
        );
        expect(find.text('[Crashlytics] non_fatal_error'), findsOneWidget);
        expect(find.text('[Analytics] beta_feedback_sent'), findsOneWidget);

        await tester.drag(find.byType(ListView), const Offset(0, 500));
        await tester.pumpAndSettle();
        expect(find.text('Checklist beta: 3/3 selesai'), findsOneWidget);
      },
    );
  });
}
