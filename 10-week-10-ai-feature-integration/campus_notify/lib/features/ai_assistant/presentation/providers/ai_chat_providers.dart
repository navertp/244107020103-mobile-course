import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ai_key_store.dart';
import '../../data/repositories/gemini_ai_repository_impl.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/ask_assistant.dart';

final aiKeyStoreProvider = Provider<AiKeyStore>((ref) => const AiKeyStore());

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return GeminiAiRepositoryImpl(ref.watch(aiKeyStoreProvider));
});

final askAssistantProvider = Provider<AskAssistant>((ref) {
  return AskAssistant(ref.watch(aiRepositoryProvider));
});

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.isSending = false,
    this.forceOffline = false,
    this.remainingQuota = kDefaultDailyLimit,
    this.lastNotice,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final bool forceOffline;
  final int remainingQuota;
  final String? lastNotice;

  AiChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    bool? forceOffline,
    int? remainingQuota,
    String? lastNotice,
    bool clearNotice = false,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      forceOffline: forceOffline ?? this.forceOffline,
      remainingQuota: remainingQuota ?? this.remainingQuota,
      lastNotice: clearNotice ? null : (lastNotice ?? this.lastNotice),
    );
  }
}

class AiChatNotifier extends Notifier<AiChatState> {
  int _counter = 0;

  @override
  AiChatState build() {
    final ask = ref.watch(askAssistantProvider);
    return AiChatState(remainingQuota: ask.remainingQuota);
  }

  void setForceOffline(bool value) {
    state = state.copyWith(forceOffline: value, clearNotice: true);
  }

  Future<void> send(String rawQuestion) async {
    if (state.isSending) return;
    final trimmed = rawQuestion.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(lastNotice: 'Pertanyaan tidak boleh kosong.');
      return;
    }

    final userMsg = ChatMessage(
      id: 'u-${++_counter}',
      role: ChatRole.user,
      text: sanitizeSensitiveData(trimmed),
      timestamp: DateTime.now(),
    );
    final assistantId = 'a-${++_counter}';
    final placeholder = ChatMessage(
      id: assistantId,
      role: ChatRole.assistant,
      text: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg, placeholder],
      isSending: true,
      clearNotice: true,
    );

    final useCase = ref.read(askAssistantProvider);
    final repo = ref.read(aiRepositoryProvider);
    final result = await useCase(trimmed, forceOffline: state.forceOffline);

    final answerText =
        result.answer ??
        result.failure?.message ??
        'Layanan AI sedang tidak tersedia.';

    await for (final partial in repo.streamText(answerText)) {
      _updateMessage(
        assistantId,
        (m) => m.copyWith(
          text: partial,
          isStreaming: true,
          isFallback: result.isFallback,
          fromCache: result.fromCache,
        ),
      );
    }

    _updateMessage(
      assistantId,
      (m) => m.copyWith(
        text: answerText,
        isStreaming: false,
        isFallback: result.isFallback,
        fromCache: result.fromCache,
      ),
    );

    state = state.copyWith(
      isSending: false,
      remainingQuota: useCase.remainingQuota,
      lastNotice: result.failure?.message,
    );
  }

  void _updateMessage(
    String id,
    ChatMessage Function(ChatMessage current) transform,
  ) {
    final updated = [
      for (final msg in state.messages)
        if (msg.id == id) transform(msg) else msg,
    ];
    state = state.copyWith(messages: updated);
  }

  Future<void> saveApiKey(String key) async {
    await ref.read(aiRepositoryProvider).saveApiKey(key);
    state = state.copyWith(lastNotice: 'API key disimpan di secure storage.');
  }

  Future<void> clearApiKey() async {
    await ref.read(aiRepositoryProvider).clearApiKey();
    state = state.copyWith(lastNotice: 'API key dihapus dari secure storage.');
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);
