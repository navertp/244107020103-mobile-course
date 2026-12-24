import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:campus_notify/features/ai_assistant/domain/usecases/ask_assistant.dart';
import 'package:campus_notify/features/ai_assistant/presentation/pages/ai_chat_page.dart';
import 'package:campus_notify/features/ai_assistant/presentation/providers/ai_chat_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAiRepository implements AiRepository {
  _FakeAiRepository({this.reply = 'Respons AI mock.', this.failure});

  final String reply;
  final Failure? failure;
  int askCalls = 0;
  String? lastUserPrompt;
  String? savedKey;

  @override
  Future<({String? answer, Failure? failure})> ask({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    askCalls++;
    lastUserPrompt = userPrompt;
    if (failure != null) return (answer: null, failure: failure);
    return (answer: reply, failure: null);
  }

  @override
  Stream<String> streamText(String fullText) => Stream.value(fullText);

  @override
  Future<bool> hasApiKey() async => savedKey != null;

  @override
  Future<void> saveApiKey(String key) async => savedKey = key;

  @override
  Future<void> clearApiKey() async => savedKey = null;
}

void main() {
  group('sanitizeSensitiveData (privasi)', () {
    test('menyensor NIK 16 digit, nomor HP, dan email sebelum dikirim', () {
      const raw =
          'NIK saya 3573011234567890, HP 081234567890, email budi@kampus.ac.id';
      final sanitized = sanitizeSensitiveData(raw);
      expect(sanitized, contains('[NIK_DISENSOR]'));
      expect(sanitized, contains('[TELEPON_DISENSOR]'));
      expect(sanitized, contains('[EMAIL_DISENSOR]'));
      expect(sanitized, isNot(contains('3573011234567890')));
      expect(sanitized, isNot(contains('081234567890')));
      expect(sanitized, isNot(contains('budi@kampus.ac.id')));
    });
  });

  group('AskAssistant use case', () {
    test('menolak pertanyaan kosong tanpa memanggil API', () async {
      final repo = _FakeAiRepository();
      final ask = AskAssistant(repo);

      final result = await ask('   ');
      expect(result.failure, isA<LocalFailure>());
      expect(repo.askCalls, 0);
    });

    test('menolak pertanyaan melebihi 500 karakter', () async {
      final repo = _FakeAiRepository();
      final ask = AskAssistant(repo);

      final result = await ask('a' * 501);
      expect(result.failure, isA<LocalFailure>());
      expect(repo.askCalls, 0);
    });

    test(
      'sukses memanggil AI, menyensor PII, dan meng-cache respons',
      () async {
        final repo = _FakeAiRepository(
          reply: 'Silakan cek jadwal kuliah di portal SIAKAD.',
        );
        final ask = AskAssistant(repo);

        final first = await ask('Jadwal kuliah untuk 081234567890?');
        expect(first.failure, isNull);
        expect(first.fromCache, isFalse);
        expect(first.isFallback, isFalse);
        expect(repo.askCalls, 1);
        expect(repo.lastUserPrompt, isNot(contains('081234567890')));
        expect(ask.remainingQuota, kDefaultDailyLimit - 1);

        final second = await ask('Jadwal kuliah untuk 081234567890?');
        expect(second.fromCache, isTrue);
        expect(second.answer, first.answer);
        expect(repo.askCalls, 1);
      },
    );

    test('batas harian tercapai beralih ke fallback lokal', () async {
      final repo = _FakeAiRepository(reply: 'Jawaban AI.');
      final ask = AskAssistant(repo, dailyLimit: 1);

      await ask('Pertanyaan pertama');
      final second = await ask('Pertanyaan kedua tentang jadwal');

      expect(second.isFallback, isTrue);
      expect(second.failure, isA<LocalFailure>());
      expect(second.answer, contains('Mode offline'));
      expect(repo.askCalls, 1);
    });

    test('gagal API mengembalikan fallback lokal ramah pengguna', () async {
      final repo = _FakeAiRepository(
        failure: const NetworkFailure('Tidak ada koneksi internet.'),
      );
      final ask = AskAssistant(repo);

      final result = await ask('Info beasiswa kampus');
      expect(result.isFallback, isTrue);
      expect(result.failure, isA<NetworkFailure>());
      expect(result.answer, contains('beasiswa'));
    });

    test(
      'forceOffline langsung memakai fallback tanpa memanggil API',
      () async {
        final repo = _FakeAiRepository();
        final ask = AskAssistant(repo);

        final result = await ask('Cara mengisi KRS', forceOffline: true);
        expect(result.isFallback, isTrue);
        expect(result.failure, isNull);
        expect(result.answer, contains('KRS'));
        expect(repo.askCalls, 0);
      },
    );
  });

  group('AiChatPage widget test', () {
    testWidgets('mengirim pertanyaan menampilkan respons AI dan sensor PII', (
      tester,
    ) async {
      final repo = _FakeAiRepository(
        reply: 'Gunakan jadwal blok waktu agar kuliah lebih teratur.',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [aiRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: AiChatPage()),
        ),
      );

      expect(find.text('Asisten AI Kampus'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('ai_chat_input')),
        'Tips jadwal kuliah saya 081234567890',
      );
      await tester.tap(find.byKey(const Key('ai_chat_send')));
      await tester.pumpAndSettle();

      expect(
        find.text('Tips jadwal kuliah saya [TELEPON_DISENSOR]'),
        findsOneWidget,
      );
      expect(
        find.text('Gunakan jadwal blok waktu agar kuliah lebih teratur.'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan badge fallback offline saat API gagal', (
      tester,
    ) async {
      final repo = _FakeAiRepository(
        failure: const NetworkFailure('Layanan AI sedang sibuk.'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [aiRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: AiChatPage()),
        ),
      );

      await tester.tap(find.text('Cara mengisi KRS di kampus'));
      await tester.pumpAndSettle();

      expect(find.text('Fallback offline'), findsOneWidget);
      expect(find.text('Layanan AI sedang sibuk.'), findsOneWidget);
    });
  });
}
