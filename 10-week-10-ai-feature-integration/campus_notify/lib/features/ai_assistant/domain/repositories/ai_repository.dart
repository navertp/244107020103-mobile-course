import '../../../../core/failures.dart';

abstract class AiRepository {
  Future<({String? answer, Failure? failure})> ask({
    required String systemPrompt,
    required String userPrompt,
  });

  Stream<String> streamText(String fullText);

  Future<bool> hasApiKey();

  Future<void> saveApiKey(String key);

  Future<void> clearApiKey();
}
