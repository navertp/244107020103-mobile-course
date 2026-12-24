enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.isStreaming = false,
    this.isFallback = false,
    this.fromCache = false,
  });

  final String id;
  final ChatRole role;
  final String text;
  final DateTime timestamp;
  final bool isStreaming;
  final bool isFallback;
  final bool fromCache;

  ChatMessage copyWith({
    String? text,
    bool? isStreaming,
    bool? isFallback,
    bool? fromCache,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      text: text ?? this.text,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      isFallback: isFallback ?? this.isFallback,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}
