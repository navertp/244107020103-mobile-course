import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_lab/main.dart';

void main() {
  testWidgets('TestingLabApp merender halaman Daftar Tugas', (tester) async {
    await tester.pumpWidget(const TestingLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Daftar Tugas'), findsOneWidget);
    expect(find.byKey(const Key('task-title-field')), findsOneWidget);
    expect(find.byKey(const Key('save-task-button')), findsOneWidget);
  });
}
