import 'package:dio/dio.dart';

import '../../../../core/failures.dart';
import '../../../../shared/network/api_errors.dart';
import '../../domain/repositories/ai_repository.dart';
import '../ai_key_store.dart';

class GeminiAiRepositoryImpl implements AiRepository {
  GeminiAiRepositoryImpl(this._keyStore, {Dio? dio, String? model})
    : _model = model ?? kDefaultGeminiModel,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: const {'Content-Type': 'application/json'},
            ),
          );

  final AiKeyStore _keyStore;
  final Dio _dio;
  final String _model;

  @override
  Future<({String? answer, Failure? failure})> ask({
    required String systemPrompt,
    required String userPrompt,
  }) async {
    final apiKey = await _keyStore.readApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return (
        answer: null,
        failure: const AuthFailure(
          'API key AI belum diatur. Atur di menu pengaturan atau file .env.',
        ),
      );
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/models/$_model:generateContent',
        options: Options(headers: {'x-goog-api-key': apiKey}),
        data: {
          'system_instruction': {
            'parts': [
              {'text': systemPrompt},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': userPrompt},
              ],
            },
          ],
          'generationConfig': {'temperature': 0.4, 'maxOutputTokens': 256},
        },
      );

      final text = _extractText(response.data);
      if (text == null || text.isEmpty) {
        return (
          answer: null,
          failure: const NetworkFailure('AI mengembalikan respons kosong.'),
        );
      }
      return (answer: text, failure: null);
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 400 || code == 401 || code == 403) {
        return (
          answer: null,
          failure: const AuthFailure(
            'API key AI tidak valid atau ditolak. Periksa pengaturan API key.',
          ),
        );
      }
      if (code == 429) {
        return (
          answer: null,
          failure: const NetworkFailure(
            'Batas permintaan API tercapai. Coba lagi beberapa saat.',
          ),
        );
      }
      return (answer: null, failure: failureFromDio(e));
    } on Exception {
      return (
        answer: null,
        failure: const NetworkFailure('Gagal memproses respons layanan AI.'),
      );
    }
  }

  String? _extractText(Map<String, dynamic>? data) {
    final candidates = data?['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return null;
    final first = candidates.first as Map<String, dynamic>?;
    final content = first?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) return null;
    final buffer = StringBuffer();
    for (final part in parts) {
      final text = (part as Map<String, dynamic>?)?['text'] as String?;
      if (text != null) buffer.write(text);
    }
    return buffer.toString().trim();
  }

  @override
  Stream<String> streamText(String fullText) async* {
    final words = fullText.split(' ');
    final buffer = StringBuffer();
    for (var i = 0; i < words.length; i++) {
      if (i > 0) buffer.write(' ');
      buffer.write(words[i]);
      yield buffer.toString();
      await Future<void>.delayed(const Duration(milliseconds: 22));
    }
  }

  @override
  Future<bool> hasApiKey() async => (await _keyStore.readApiKey()) != null;

  @override
  Future<void> saveApiKey(String key) => _keyStore.saveApiKey(key);

  @override
  Future<void> clearApiKey() => _keyStore.clearApiKey();
}
